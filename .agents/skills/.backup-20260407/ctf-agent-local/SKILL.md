---
name: ctf-agent
description: Use when solving CTF challenges that need structured triage, artifact inspection, exploitation planning, flag extraction, or concise writeup drafting. Best for local attachments such as ELF binaries, source code, archives, PCAPs, Dockerfiles, and web challenge files.
---

# CTF Agent

## Overview

Use this skill for CTF work that benefits from a repeatable workflow instead of ad hoc trial and error.
Prioritize fast classification, verifiable checks, compact notes, and the shortest path to a working result.

## When To Use

Use this skill when the user asks to:

- analyze a CTF attachment or challenge directory
- classify a challenge before deeper work
- build a pwn, reverse, crypto, web, forensics, or misc triage plan
- extract high-signal facts before exploitation
- turn rough solving notes into a concise writeup

Do not use this skill for broad offensive security work against real targets unless the user clearly frames the task as a legal CTF or lab exercise.

## Workflow

1. Classify the challenge first: web, pwn, reverse, crypto, forensics, or misc.
2. Inventory all provided artifacts before making assumptions.
3. Extract the minimum facts needed to choose the next check.
4. Prefer deterministic local checks over guesswork.
5. Keep notes in this order: observation, hypothesis, verification, outcome.
6. Stop widening the search once a promising path is confirmed.
7. End with either the flag, or the current blocker plus the top next checks.

## Initial Triage

Start with the attachment set, not with exploitation.

- Record filenames, sizes, and obvious types.
- Identify whether the challenge includes source, binaries, packets, containers, archives, or remote endpoints.
- If a directory is provided, look for `Dockerfile`, `docker-compose.yml`, `libc.so.6`, `ld-linux`, challenge scripts, templates, and deployment configs.
- If the user gave a single file, determine whether it is an executable, archive, image, packet capture, document, or encoded blob.

If shell access is appropriate, use `scripts/triage.sh` for a quick local inventory and then refine manually.

## Track-Specific Guidance

### Web

- Identify framework, routes, auth flow, client-side assets, and user-controlled inputs.
- Check hidden parameters, upload points, template rendering, SSRF, IDOR, traversal, deserialization, SQLi, and XSS.
- Separate client bugs from server-reachable bugs.
- If Docker or source is available, trace request handling before fuzzing widely.

### Pwn

- Run `file`, `checksec`, and `strings` first.
- Confirm architecture, mitigations, symbols, linked libc, and whether a provided loader must be used.
- Distinguish stack BOF, format string, heap misuse, race, integer bug, or logic flaw before building an exploit.
- Do not start with gadget hunting until control or leakage is plausible.

### Reverse

- Confirm format and packing status first.
- Extract strings, symbols, imports, and argument patterns before opening a heavier tool.
- Rename functions only after behavior is supported by evidence.
- Prefer small confirmed insights over speculative large-scale decompilation narratives.

### Crypto

- Identify the primitive before attempting attacks.
- Record key sizes, block mode, nonce reuse, oracle behavior, padding, and data leakage.
- Bound the search space before brute force.
- Check whether the task is actually encoding, not cryptography.

### Forensics

- Preserve the original artifact and work on copies when edits are involved.
- Build a timeline: source, container, metadata, modified files, and suspicious pivots.
- Start with low-cost metadata and structure checks before deep carving.
- Look for hidden data in archives, images, documents, and packet captures.

### Misc

- Reduce the problem to a more specific category if possible.
- Look for scripting mistakes, encodings, unintended file formats, or challenge infrastructure clues.

## Output Format

Return results in this order when useful:

1. Challenge type
2. Key observations
3. Working hypothesis
4. Verification steps
5. Result or blocker
6. Next actions

When producing a writeup, keep it compact and reproducible. Include only the commands and reasoning needed to explain the solve path.

## Resources

### scripts/

- `scripts/triage.sh`: quick local inventory for common challenge artifacts

### references/

- `references/checklists.md`: short checklists for each common CTF category
