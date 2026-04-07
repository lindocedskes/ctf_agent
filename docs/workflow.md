# Workflow

1. Choose intake mode:
   - link challenge: `web` or `pwn`, with URL or host:port
   - attachment challenge: local files or directories under `challenges/`
2. Create a run directory with `bash scripts/init-run.sh <challenge-name>`.
3. Fill metadata in `runs/.../notes.md`.
4. If the user already knows the category, start directly with that category skill.
5. Use `bash scripts/classify-challenge.sh <path>` only as a helper when category is uncertain.
6. Record all important observations in `runs/.../notes.md`.
7. Pivot to a second category skill only when the blocker clearly belongs to that category.
8. When the path is stable, convert notes into a compact writeup or use `ctf-writeup`.
