---
name: ctf-agent
description: Solves CTF challenges by performing first-pass triage, identifying the dominant category, and routing execution to the right specialized ctf-* skill in this repository. Use when the user gives you a challenge bundle, a remote service, a suspicious file, or only a vague challenge description and you must determine where to start. Do not use it when the category is already clear and a specialized skill can be invoked directly; this is the dispatcher and recon entrypoint, not the deepest reference for category-specific techniques.
license: MIT
compatibility: Requires a filesystem-based coding agent with bash and Python 3. Uses repository-local scripts, templates, and ctf-* skills for routing and reproducible solving.
allowed-tools: Bash Read Write Edit Glob Grep Task WebFetch WebSearch Skill
metadata:
  user-invocable: "true"
  argument-hint: "[category] [challenge-file-or-url]"
---

# CTF Agent Dispatcher

Use this skill when the challenge category is unknown or mixed and you need a disciplined first pass before going deep.

## Repository-Aware Setup

This repository provides:

- `.agents/skills/ctf-*` for category-specific technique references
- `scripts/init-run.sh` for creating a reproducible run directory
- `scripts/classify-challenge.sh` for quick local categorization
- `templates/solve-notes.md` for structured note taking
- `templates/web-writeup.md` and `templates/pwn-writeup.md` for final output
- `scripts/install_ctf_tools.sh` for optional bulk environment setup

## Environment Setup

Pre-install common tooling when preparing for a competition:

```bash
bash scripts/install_ctf_tools.sh all
```

Narrower install modes:

```bash
bash scripts/install_ctf_tools.sh python
bash scripts/install_ctf_tools.sh apt
bash scripts/install_ctf_tools.sh brew
bash scripts/install_ctf_tools.sh gems
bash scripts/install_ctf_tools.sh go
bash scripts/install_ctf_tools.sh manual
```

If you only need one category, use the prerequisites listed in that category skill instead of full setup.

## Workflow

### Step 1: Create Or Identify The Working Run

If the challenge lives under `challenges/`, create a run directory first:

```bash
bash scripts/init-run.sh <challenge-name>
```

Use the generated `runs/YYYYMMDD-<challenge-name>/notes.md` as the primary scratchpad.

### Step 2: Recon

Start with the cheapest facts:

1. List files and obvious types.
2. Run `file` on provided artifacts.
3. Read the challenge text, filenames, Docker files, comments, and startup scripts.
4. If a remote service exists, fetch one normal response before fuzzing.
5. If a binary exists, inspect strings and protections before exploit design.

### Step 3: Categorize

Use `bash scripts/classify-challenge.sh <path>` as the first guess, then verify manually.

Strong routing hints:

- Web source, templates, HTTP endpoints, auth flows -> `ctf-web`
- ELF, libc, loader, interactive crashable service -> `ctf-pwn`
- Packed binaries, wasm, pyc, VM, firmware, code understanding first -> `ctf-reverse`
- RSA, AES, lattice, PRNG, modular arithmetic -> `ctf-crypto`
- PCAP, memory dump, disk image, stego, logs, metadata -> `ctf-forensics`
- Social media, maps, public records, DNS trails -> `ctf-osint`
- Obfuscated script, beacon, packed sample, PE/.NET implant -> `ctf-malware`
- Jails, encodings, RF, esolangs, sandbox, weird constraints -> `ctf-misc`
- Model attacks, prompt injection, adversarial ML -> `ctf-ai-ml`

### Step 4: Invoke The Narrowest Skill

Once the category is clear, switch to the category skill directly.

- `/ctf-web`
- `/ctf-pwn`
- `/ctf-reverse`
- `/ctf-crypto`
- `/ctf-forensics`
- `/ctf-osint`
- `/ctf-malware`
- `/ctf-misc`
- `/ctf-ai-ml`

Use `ctf-agent` only for the first pass or when the challenge genuinely spans multiple categories.

### Step 5: Pivot When Stuck

If the current path stalls:

1. Re-check the category assumption.
2. Identify whether the blocker is actually another domain.
3. Invoke the second skill only after you can explain the handoff.

Common cross-category pivots:

- Web -> Crypto for JWTs, MACs, or custom signatures
- Web -> Reverse for WASM, thick JS bundles, or native helpers
- Reverse -> Pwn when understanding is complete and exploitation begins
- Forensics -> Crypto when extracted blobs are encrypted
- Misc -> Crypto or Reverse when the challenge hides a more concrete primitive

### Step 6: Produce The Final Artifact

After the solve path is stable:

- keep the shortest reproducible path in `runs/.../notes.md`
- use `templates/web-writeup.md` or `templates/pwn-writeup.md` when applicable
- invoke `ctf-writeup` if you want a standardized final writeup

## Flag Handling

- Treat all flag-looking strings as candidates until validated.
- Prefer the candidate tied to the intended solve path, not random noise.
- Record the source file, request, or output that produced the final flag.

## Quick Reference

```bash
# initialize a run
bash scripts/init-run.sh baby-web

# classify a challenge
bash scripts/classify-challenge.sh challenges/baby-web

# common recon
file *
strings binary | grep -i flag
xxd binary | head -20
curl -v http://host:port/
nc host port
```
