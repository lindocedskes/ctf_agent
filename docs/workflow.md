# Workflow

1. Put the challenge under `challenges/`.
2. Create a run directory with `bash scripts/init-run.sh <challenge-name>`.
3. Classify the target with `bash scripts/classify-challenge.sh <path>`.
4. If the category is unclear, start with `ctf-agent`; otherwise use the matching local skill directly.
5. Record all important observations in `runs/.../notes.md`.
6. Pivot to a second category skill only when the blocker clearly belongs to that category.
7. When the path is stable, convert notes into a compact writeup or use `ctf-writeup`.
