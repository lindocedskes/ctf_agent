---
name: ctf-pwn
description: Use when solving CTF binary exploitation challenges that need ELF triage, mitigation review, leak planning, primitive identification, exploit strategy selection, or concise writeup drafting. Best for local binaries, bundled libc or loader files, source snippets, and pwn challenge directories.
---

# CTF Pwn

## Overview

Use this skill for CTF pwn tasks that need disciplined triage before exploit development.
Prioritize architecture and mitigation facts, control and leak primitives, and the shortest path to a reliable exploit.

## When To Use

Use this skill when the user asks to:

- analyze an ELF or pwn challenge directory
- identify likely memory corruption or logic exploitation paths
- pair a binary with bundled `libc` or loader files
- choose between ret2win, ret2libc, format string, heap, or ROP approaches
- turn exploit notes into a concise writeup

Do not use this skill for real-world unauthorized exploitation tasks. Keep the work scoped to legal CTF or lab settings.

## Workflow

1. Inventory the binary and any bundled runtime files.
2. Confirm architecture, protections, symbols, and likely input surface.
3. Identify whether the first realistic primitive is control, leak, arbitrary read, or arbitrary write.
4. Match the primitive to the simplest viable strategy.
5. Delay gadget hunting and full exploit coding until the primitive is defensible.
6. Keep notes as observation, hypothesis, verification, and result.

## Initial Triage

- Run `file` and `checksec`.
- Look for bundled `libc.so.6`, loader, source, patch scripts, or Docker files.
- Extract strings and imported functions.
- Identify how input is read and how output is produced.
- Identify likely targets such as `puts@got`, `__free_hook`, `win`, `system`, or similar markers.

If shell access is appropriate, run `bash scripts/pwn-triage.sh <binary-or-dir>` for a fast local inventory.

## Primitive-First Guidance

### Ret2win Or Simple Control

- Check for obvious `win` or backdoor functions first.
- Confirm exact overwrite reach and saved return pointer control before building payloads.

### Leak-First Paths

- If NX and ASLR matter, identify the cheapest leak primitive.
- Prefer known symbol leaks over complex chains.
- Align leak targets with the bundled or remote libc assumption.

### Format Strings

- Separate read capability from write capability.
- Verify stack position and target addresses before attempting `%n`.
- Use the format bug for leaks if a full write path is not yet stable.

### Heap

- Classify the allocator pattern and bug type first: double free, UAF, tcache poisoning, overflow, off-by-one.
- Record allocation sizes and object lifetimes before theorizing on hooks or fake chunks.
- Avoid generic heap recipes unless the binary behavior actually supports them.

### Syscall Or Sandbox Cases

- Confirm seccomp, static linking, or custom syscall wrappers.
- Check whether open-read-write or sigreturn oriented paths are simpler than libc-based strategies.

## Output Format

Return results in this order when useful:

1. Binary facts
2. Mitigations
3. Input and output primitives
4. Likely exploitation path
5. Verification steps
6. Result or blocker
7. Next actions

## Resources

### scripts/

- `scripts/pwn-triage.sh`: quick ELF and runtime inventory for pwn challenges

### references/

- `references/pwn-checklist.md`: concise checklist for exploit triage and planning
