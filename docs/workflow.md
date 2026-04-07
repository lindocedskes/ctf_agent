# Workflow

1. Choose intake mode:
   - link challenge: `web` or `pwn`, with URL or host:port
   - attachment challenge: local files or directories under `challenges/`
2. Create a run directory with `bash scripts/init-run.sh <challenge-name>`.
3. Prefer `bash scripts/start-challenge.sh <name> <category> <entry-mode> <target>` so the notes are prefilled with challenge name, date, category, and target.
4. For web link challenges, run a deterministic first pass before deeper exploitation:
   - capture `/`, auth routes, and obvious helper paths into `runs/.../http/`
   - confirm redirects, cookies, and visible trust-boundary hints
   - verify decisive behavior with clean `curl` or a fresh cookie jar
5. Use `bash scripts/web-link-recon.sh <run-dir> <base-url>` for the default web link capture set, or provide explicit paths if needed.
6. If the user already knows the category, start directly with that category skill.
7. Use `bash scripts/classify-challenge.sh <path>` only as a helper when category is uncertain.
8. Record all important observations, winning inputs, and one canonical reproduction command in `runs/.../notes.md`.
9. Pivot to a second category skill only when the blocker clearly belongs to that category.
10. When the path is stable, convert notes into a compact writeup or use `ctf-writeup`.
