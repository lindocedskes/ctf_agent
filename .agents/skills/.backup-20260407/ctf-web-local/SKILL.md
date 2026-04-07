---
name: ctf-web
description: Use when solving CTF web challenges that need route discovery, request-flow analysis, source review, parameter discovery, exploit hypothesis building, or concise writeup drafting. Best for challenge files such as web source code, Dockerfiles, templates, static assets, API handlers, and local web challenge directories.
---

# CTF Web

## Overview

Use this skill for CTF web challenges that benefit from a structured workflow instead of broad, unfocused fuzzing.
Prioritize code-path understanding, trusted request reproduction, and a short path from input surface to exploitability.

## When To Use

Use this skill when the user asks to:

- analyze a web challenge source tree or deployment bundle
- identify likely vulnerable routes, handlers, or parameters
- build an exploit hypothesis for a local web challenge
- review auth, sessions, templates, file handling, or API behavior
- turn solving steps into a compact writeup

Do not use this skill for general real-world target scanning. Keep the work scoped to legal CTF or lab environments.

## Workflow

1. Inventory the application layout before touching payloads.
2. Identify framework, entrypoints, routes, middleware, templates, and storage.
3. Trace user-controlled input to sensitive sinks.
4. Reproduce the request path locally with the smallest valid request.
5. Escalate only after the bug class is supported by evidence.
6. Keep notes as observation, hypothesis, verification, and result.

## Initial Triage

- Identify the stack: Flask, Express, FastAPI, PHP, Spring, Django, or static plus backend.
- Find startup files, routing modules, templates, and database configuration.
- Look for `Dockerfile`, `docker-compose.yml`, seed data, environment files, and admin bots.
- Enumerate obvious user-controlled sources: query, JSON body, forms, headers, cookies, uploads, markdown, template input.
- Enumerate high-risk sinks: filesystem, template rendering, command execution, outbound fetch, SQL or ORM raw queries, deserialization.

If shell access is appropriate, run `bash scripts/web-triage.sh <challenge-dir>` for a fast inventory.

## High-Value Checks

### Route And Input Discovery

- Identify declared routes before directory brute force.
- Search handlers for hidden parameters and debug-only branches.
- Separate client-side state from server-side trust decisions.

### Auth And State

- Review login, registration, password reset, invitation, and admin-only flows.
- Check whether cookies, JWT claims, or hidden fields are trusted without server verification.
- Look for role checks in templates but not handlers.

### Common Bug Classes

- SSTI, path traversal, file inclusion, unsafe uploads
- SSRF, open redirect, IDOR, auth bypass
- SQLi or unsafe query construction
- XSS only when it can actually lead to flag access or admin action
- Deserialization or unsafe parser usage

### Source-Guided Exploitation

- Prefer reading the exact vulnerable code path over guessing payloads.
- If source and container both exist, align code behavior with runtime config.
- When a bot is involved, define the exact attacker-controlled surface and the exact privileged action.

## Output Format

Return results in this order when useful:

1. Stack and entrypoints
2. Input surfaces
3. High-risk sinks
4. Working exploit hypothesis
5. Verification steps
6. Result or blocker
7. Next actions

## Resources

### scripts/

- `scripts/web-triage.sh`: quick route and file inventory for local web challenge directories

### references/

- `references/web-checklist.md`: concise review checklist for common CTF web bug classes
