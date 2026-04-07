# Tool Policy

Use stable, local-first tooling.

## Preferred Tools

- Classification and file inspection: `file`, `find`, `strings`, `rg`
- Web triage: local source review, route inspection, focused HTTP reproduction
- Web link first pass: `bash scripts/web-link-recon.sh <run-dir> <base-url>`
- Pwn triage: `file`, `checksec`, `strings`, `gdb`, `pwntools`
- Optional bulk setup: `bash scripts/install_ctf_tools.sh all`
- Category-specific setup: use the prerequisites listed in each imported `ctf-*` skill

## Guardrails

- Prefer local artifact inspection before active testing.
- For web link challenges, treat browser sessions and shared-cookie HTTP tools as helper signals, not source of truth.
- Re-confirm any decisive auth or privilege conclusion with a stateless request, a fresh cookie jar, or a single reproducible `curl` chain.
- Avoid unnecessary brute force.
- Keep commands reproducible and relevant to the current challenge only.
