# CTF Agent Project Instructions

This repository is a local-first workspace for legal CTF and lab challenges.

## Scope

- Only operate on local challenge files, local containers, and explicitly provided CTF or lab endpoints.
- Do not generalize project workflows into guidance for unauthorized real-world targeting.
- Favor deterministic local analysis over broad active probing.

## Primary Goal

Turn user-provided challenge inputs into:

1. a correct working run with clear metadata
2. a short, evidence-based solve plan
3. reproducible notes and artifacts
4. a compact final writeup when the solve path is confirmed

## Routing

Use the narrowest relevant local skill first:

- `ctf-agent` for intake, first-pass triage, and routing when category or entry mode is unclear
- `ctf-web` for HTTP apps, APIs, templates, auth flows, and browser-driven bugs
- `ctf-pwn` for ELF binaries, loaders, libc pairing, memory corruption, and exploit chains
- `ctf-reverse` for binary understanding, VM analysis, packed executables, and code comprehension
- `ctf-crypto` for cipher analysis, PRNGs, lattices, modular arithmetic, and protocol math
- `ctf-forensics` for PCAP, memory dumps, disk images, metadata, and steganography
- `ctf-osint` for public-source investigation, geolocation, and DNS or identity trails
- `ctf-malware` for obfuscated scripts, C2 traffic, and malicious sample analysis
- `ctf-misc` for jails, encodings, esolangs, RF, sandboxes, and hybrid constraint puzzles
- `ctf-ai-ml` for adversarial ML, model attacks, and prompt-injection style CTF tasks
- `ctf-writeup` for final standardized writeup generation

## Working Rules

- Prefer explicit user-provided category over auto-classification.
- Treat challenge intake in two modes:
  - link challenge: typically `web` or `pwn`
  - attachment challenge: local files or directories under `challenges/`
- Start with triage before exploitation.
- For web link challenges, confirm key auth or privilege behavior with a stateless, reproducible request before trusting browser state or shared-cookie tools.
- Prefer the simplest plausible auth path first when the app exposes obvious boundaries such as login pages, comments, redirects, or role-specific UI.
- Keep notes as observation, hypothesis, verification, and outcome.
- Prefer reading local source and artifacts before fuzzing or brute force.
- Record blocker states explicitly instead of repeating failed attempts.
- Keep outputs concise and reproducible.
- Keep `runs/.../notes.md` as the canonical working log for each challenge.

## Repository Layout

- `challenges/`: input challenge directories and raw attachments
- `runs/`: per-run working directories, scratch artifacts, and result notes
- `templates/`: reusable notes and writeup skeletons
- `scripts/`: stable wrapper scripts for classification and workspace setup
- `scripts/install_ctf_tools.sh`: optional bulk installer for common CTF tooling
- `prompts/`: reusable prompt text for system or task framing
- `.agents/skills/`: project-local Codex skills

## Standard Run Flow

1. Choose one intake mode:
   - link challenge: provide category plus URL or host:port
   - attachment challenge: place files under `challenges/` and provide category
2. Create a run directory under `runs/` named `YYYYMMDD-<challenge-name>`.
3. Copy `templates/solve-notes.md` into the run directory as `notes.md`.
4. Fill the run metadata with category, target type, source path or URL, and hints.
5. For web link challenges, capture a first-pass set of requests and responses, then save one clean reproduction path for the decisive behavior.
6. If the user already knows the category, start directly with that category skill.
7. Use `ctf-agent` only when category or entry mode is unclear, or when the task spans categories.
8. Keep all key findings in `notes.md`.
9. When the solve path is stable, draft the final writeup from the matching template or use `ctf-writeup`.

## File Conventions

- Keep raw challenge inputs under `challenges/` unchanged where possible.
- Put generated payloads, exploit scripts, extracted artifacts, and ad hoc notes under a run directory in `runs/`.
- Do not mix unrelated challenge work in the same run directory.

## Output Expectations

For analysis responses, prefer:

1. challenge type
2. key observations
3. working hypothesis
4. verification steps
5. result or blocker
6. next actions

For writeups, keep only the path that mattered. Omit dead ends unless they explain a key pivot.
