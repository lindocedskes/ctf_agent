# CTF Web Checklist

## Inventory

- What framework is in use?
- Where are the route declarations?
- Where are templates, static files, database models, and middleware?
- Is there a `Dockerfile`, seed script, or admin bot?

## Input Sources

- Query parameters
- Form fields
- JSON body
- Headers
- Cookies
- Uploads
- WebSocket messages
- Template or markdown content

## Sensitive Sinks

- Template rendering
- Filesystem reads or writes
- Outbound network requests
- Command execution
- Raw SQL or unsafe query builders
- Object deserialization
- Redirect targets

## Auth And Access Control

- Are role checks enforced in handlers, not just templates?
- Are JWT claims or cookies trusted without verification?
- Are IDs directly user-controlled?
- Is there a hidden admin path, debug path, or internal-only route?

## Bug Class Hints

- SSTI: direct render of user input, custom filters, preview features
- SSRF: URL fetchers, webhook testers, image importers, PDF renderers
- IDOR: numeric object IDs, predictable UUID exposure, missing ownership checks
- Traversal: download endpoints, archive extractors, image handlers
- SQLi: string concatenation, raw query helpers, unsafe interpolation
- XSS: admin review bot, markdown preview, HTML sanitization gaps

## Writeup

- Show the vulnerable path from source to sink
- Keep payloads minimal and reproducible
- Explain why the exploit reaches the flag
