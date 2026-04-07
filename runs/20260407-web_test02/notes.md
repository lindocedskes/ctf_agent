# Solve Notes

运行后备注：赛题来源 ：https://buuoj.cn/challenges#[DASCTF%202024%E9%87%91%E7%A7%8B%E5%8D%81%E6%9C%88%EF%BD%9C%E7%A7%8B%E6%84%8F%E6%B5%93%EF%BC%8C%E6%88%98%E7%81%AB%E7%87%83%EF%BC%8C%E7%A0%81%E4%B8%8A%E8%A7%81%E7%9C%9F%E7%AB%A0]ollama4shell

## Metadata

- Challenge: web_test02 
- Date: 2026-04-07
- Category: ctf-web
- Entry mode: link
- Target: http://7aa048f0-d72a-4549-97f9-a52c30282f01.node5.buuoj.cn:81
- Source path:
- URL or host: http://7aa048f0-d72a-4549-97f9-a52c30282f01.node5.buuoj.cn:81
- Provided hint: CVE-2024-45436; LD_PRELOAD
- Flag format:

## Initial Facts

- Files provided:
- Runtime hints: Ollama container hint was `docker run -d -p 11434:11434 --name ollama ollama/ollama:0.1.40`
- Expected goal:

## Quick Triage

- Landing page: `Ollama is running`
- Auth surface:
- Important routes: `/api/version`, `/api/tags`, `/api/create`, `/api/show`, `/api/pull`, `/api/push`, `/api/blobs/:digest`
- State carriers:

## Observations

- `/api/version` returned `{"version":"0.1.40"}` and `/api/tags` returned `{"models":[]}` during initial reachability.
- `/api/create` accepts `model` or deprecated `name`, and requires `path` or `modelfile`.
- `path` is a local file read primitive into the Modelfile parser: existing text files return parser errors such as `command must be one of ...`; nonexistent paths return `error reading modelfile: open ... no such file or directory`.
- Source review of Ollama `v0.1.40` confirmed `parseFromFile()` dispatches `application/zip` into `parseFromZipFile()`, which writes each ZIP entry with `os.Create(filepath.Join(tempdir, f.Name))` and is Zip Slip vulnerable.
- Source review of `CreateModel()` confirmed the useful `FROM` form is `FROM @sha256:<digest>`, not `FROM /root/.ollama/models/blobs/...`.
- Public hint `LD_PRELOAD` matches a practical post-write RCE chain: write `/etc/ld.so.preload` and a shared object (for example `/tmp/hook.so`), then trigger a fresh dynamically linked child process such as model pull/load.
- Initial local payload assets were created under this run directory: `hook.c`, `hook_probe.so`, `evil_probe.zip`, and `exploit.py`.
- Direct file-drop payloads via constructor were less reliable than expected, but `stderr` exfil from the preloaded runner is reliable: if the constructor writes `error:<content>` to fd 2 and exits, Ollama returns the content inside the `/api/embeddings` JSON error.
- `mini:latest` already existed on the live instance and remained usable as a deterministic trigger target for the fresh llama runner process.
- Dumping `/proc/self/environ` from the runner showed decoys such as `FLAG=nonono` and `DASFLAG=DASCTF{test12345}`.
- Dumping `/proc/1/environ` exposed the real container environment variable `FLAG=flag{9a7285b0-4463-475d-a8df-28a95664e8d6}`.

## Hypotheses

- Build a malicious ZIP blob containing traversal entries to `/etc/ld.so.preload` and `/tmp/hook.so`.
- Upload that ZIP with `POST /api/blobs/sha256:<digest>`.
- Create a model with `POST /api/create` and Modelfile `FROM @sha256:<digest>` so `CreateModel()` feeds the uploaded blob into `parseFromFile()`, which reaches vulnerable `parseFromZipFile()`.
- After the write lands, trigger a dynamically linked subprocess (`/api/pull` is a likely trigger when no local model exists). The hook should remove `/etc/ld.so.preload` on first execution and run a command that persists the flag into an Ollama-visible surface such as a model `LICENSE`, then retrieve it with `/api/show`.
- A better final exfil path is to avoid filesystem persistence entirely and instead make the constructor read a chosen file and write it directly to `stderr` prefixed with `error:`. Ollama propagates that into the API error body.

## Verification

- Command: `POST /api/version`
- Result: `{"version":"0.1.40"}`
- Evidence path: initial HTTP transcript captured in terminal session
- Command: `POST /api/create` with `path=/etc/passwd`
- Result: parser error `command must be one of "from", "license", "template", "system", "adapter", "parameter", or "message"`
- Evidence path: initial HTTP transcript captured in terminal session
- Command: source review of Ollama `v0.1.40` (`server/routes.go`, `server/model.go`, `server/images.go`)
- Result: confirmed `CreateModelHandler -> CreateModel -> FROM @sha256:<digest> -> parseFromFile -> parseFromZipFile`
- Evidence path: local notes from retrieved upstream source
- Command: `python3 exploit.py <target> --stderr-path /proc/self/environ --trigger-model mini:latest`
- Result: runner environment exfil succeeded; output contained decoys (`FLAG=nonono`, `DASFLAG=DASCTF{test12345}`), proving the `stderr` channel is viable.
- Evidence path: terminal transcript for run directory
- Command: `python3 exploit.py <target> --stderr-path /proc/1/environ --trigger-model mini:latest`
- Result: leaked `FLAG=flag{9a7285b0-4463-475d-a8df-28a95664e8d6}` from the container init process environment.
- Evidence path: terminal transcript for run directory

## Working Exploit Or Solve Path

- Final working chain:
- 1. Build a shared object that unlinks `/etc/ld.so.preload` and `/tmp/hook.so`, then reads a chosen file and writes `error:<content>` to `stderr` before `_exit(1)`.
- 2. Package it into a Zip Slip archive with traversal entries targeting `/etc/ld.so.preload` and `/tmp/hook.so`.
- 3. Upload the archive to `/api/blobs/sha256:<digest>`.
- 4. Trigger vulnerable ZIP parsing with `POST /api/create` and `modelfile` set to `FROM @sha256:<digest>`.
- 5. Trigger a fresh runner with `POST /api/embeddings` for `mini:latest`.
- 6. Read the leaked file content from the JSON `error` field in the HTTP response.

## Artifacts

- HTTP transcript:
- Payloads or creds: `evil_probe.zip`, `hook_probe.so`, `hook.c`, `exploit.py`, updated `exploit.py` with `--stderr-path` mode
- Extracted data: source excerpts for `CreateModelHandler`, `CreateModel`, and `parseFromZipFile`

## Blockers

- No remaining blocker on the current instance.

## Final Result

- Winning input: `python3 exploit.py http://7aa048f0-d72a-4549-97f9-a52c30282f01.node5.buuoj.cn:81 --stderr-path /proc/1/environ --trigger-model mini:latest`
- Flag: `flag{9a7285b0-4463-475d-a8df-28a95664e8d6}`
- Canonical reproduction:
- 1. `cd /home/luo/agent/ctf_agent/runs/20260407-web_test02`
- 2. `python3 exploit.py http://7aa048f0-d72a-4549-97f9-a52c30282f01.node5.buuoj.cn:81 --stderr-path /proc/1/environ --trigger-model mini:latest`
- 3. Read the `FLAG=...` entry from the returned JSON error string.

## Next Actions

1. If needed, turn the final notes into a concise submission writeup with `ctf-writeup`.
