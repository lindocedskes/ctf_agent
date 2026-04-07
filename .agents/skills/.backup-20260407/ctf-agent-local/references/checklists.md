# CTF Checklists

Use these checklists to avoid skipping cheap, high-signal checks.

## General

- What files were provided?
- Which files are authoritative: binary, source, container, packet capture, or remote endpoint?
- What is the likely win condition: flag file, shell, decrypted plaintext, recovered key, or hidden artifact?
- What is the cheapest next check that can falsify the current hypothesis?

## Web

- Enumerate routes, static assets, parameters, and cookies.
- Search source for request handlers, template rendering, auth checks, and secrets.
- Check whether user input reaches filesystem, shell, template engine, or database.
- Look for debug endpoints, admin-only routes, and trust on client state.
- If a bot/admin workflow exists, distinguish reflected and stored attack paths.

## Pwn

- `file`
- `checksec`
- `strings -a -n 6`
- `ldd` or inspect bundled `libc` and loader
- Review imports, symbols, and obvious target functions
- Identify input primitive: read, gets, fgets, scanf, recv, menu handlers
- Identify win primitive: leak, overwrite, free misuse, stack pivot, syscall path

## Reverse

- Confirm architecture and packer status
- Extract strings and symbols
- Identify compare paths, magic constants, and obvious transforms
- Mark file, network, crypto, and anti-debug APIs
- Find where success or failure is decided

## Crypto

- Is this actually encoding or serialization?
- What primitive is used?
- Are keys, IVs, nonces, or padding exposed or reused?
- Is there an oracle, format leak, or repeated structure?
- Can algebraic simplification or known-plaintext reduce the problem?

## Forensics

- Run metadata inspection first
- Check container and embedded file structure
- Review timestamps carefully
- Search for hidden archives, appended blobs, and encoded payloads
- If a packet capture exists, identify protocols and reconstruct transferred files

## Writeup

- State the challenge category and objective
- Keep only the observations that moved the solve forward
- Include exact commands or code that matter
- Show the exploit path, not every failed branch
- End with the flag or final recovered value
