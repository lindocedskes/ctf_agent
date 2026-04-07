# CTF Pwn Checklist

## Binary Facts

- `file`
- `checksec`
- Dynamic or static?
- Architecture and endianness?
- PIE, NX, Canary, RELRO?

## Runtime Files

- Is `libc.so.6` bundled?
- Is a custom loader bundled?
- Is there source, a patch script, or a Docker container?
- Does the remote likely use the bundled runtime?

## Input Surface

- Which functions read attacker input?
- Fixed-length or variable-length input?
- Menu-based, line-based, binary protocol, or file-driven?
- Where can attacker-controlled data land: stack, heap, global buffer, format string?

## Primitive Identification

- Control of RIP?
- Leak of code, stack, heap, or libc?
- Arbitrary read?
- Arbitrary write?
- UAF or double free?
- Integer truncation or sign issue?

## Strategy Selection

- `win` or backdoor path
- ret2libc
- format string leak then write
- heap poisoning
- ORW or SROP
- logic flaw instead of memory corruption

## Writeup

- Show why the primitive exists
- Show how the primitive becomes code execution or flag access
- Keep offsets, leaks, and payload construction reproducible
