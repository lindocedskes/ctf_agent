# Challenge Intake

## Required

- Challenge name:
- Category:
- Entry mode:
- Target:

## Entry Mode Rules

- `link`: use for `web` or `pwn` challenges where the main entry is a URL or `host:port`
- `attachment`: use for local files or directories placed under `challenges/`

## Common Fields

- URL or host:
- Source path:
- Challenge description:
- Provided hint:
- Flag format:

## Examples

### Web Link Challenge

- Challenge name: baby-web
- Category: ctf-web
- Entry mode: link
- Target: http://target.example.com
- URL or host: http://target.example.com
- Challenge description: notes app with login and admin bot
- Provided hint: report feature may be important
- Flag format: flag{...}

### Pwn Link Challenge

- Challenge name: baby-pwn-remote
- Category: ctf-pwn
- Entry mode: link
- Target: nc host.example.com 31337
- URL or host: host.example.com:31337
- Challenge description: menu-based service, likely stack overflow
- Provided hint: remote uses provided libc
- Flag format: flag{...}

### Attachment Challenge

- Challenge name: baby-pwn
- Category: ctf-pwn
- Entry mode: attachment
- Target: challenges/baby-pwn
- Source path: challenges/baby-pwn
- Challenge description: local ELF with bundled libc and loader
- Provided hint: no hint
- Flag format: flag{...}
