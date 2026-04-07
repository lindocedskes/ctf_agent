# Tool Policy

Use stable, local-first tooling.

## Preferred Tools

- Classification and file inspection: `file`, `find`, `strings`, `rg`
- Web triage: local source review, route inspection, focused HTTP reproduction
- Pwn triage: `file`, `checksec`, `strings`, `gdb`, `pwntools`
- Optional bulk setup: `bash scripts/install_ctf_tools.sh all`
- Category-specific setup: use the prerequisites listed in each imported `ctf-*` skill

## Guardrails

- Prefer local artifact inspection before active testing.
- Avoid unnecessary brute force.
- Keep commands reproducible and relevant to the current challenge only.
