# Solve Notes

## Metadata

- Challenge: web_test
- Date: 2026-04-07
- Category: ctf-web
- Entry mode: link
- Target: simple web login app
- Source path:
- URL or host: http://9fc9883a-fadc-4064-ba8f-5591cbc76dfa.node5.buuoj.cn:81/
- Provided hint:
- Flag format: flag{...}

## Initial Facts

- Files provided: none
- Runtime hints: Flask-style session cookie, homepage comment `you are not admin`
- Expected goal: obtain admin view and read the flag

## Observations

- `/` shows guest navigation and the HTML comment `<!-- you are not admin -->`.
- `/login` is accessible without CSRF form fields and sets a Flask-style `session` cookie.
- A clean `POST /login` with `username=admin&password=123` returns `302` to `/index`.
- Visiting `/index` with the returned `session` cookie shows `Hello admin` and the flag.

## Hypotheses

- The challenge is intentionally weak-auth and accepts the default admin credential directly.
- The homepage comment is only a hint toward the privilege boundary; no deeper bypass is required for a solve.

## Verification

- Command: `curl -s -c /tmp/web_test.cookies -b /tmp/web_test.cookies http://9fc9883a-fadc-4064-ba8f-5591cbc76dfa.node5.buuoj.cn:81/login > /tmp/web_test_login.html && curl -i -s -c /tmp/web_test.cookies -b /tmp/web_test.cookies -X POST -d 'username=admin&password=123' http://9fc9883a-fadc-4064-ba8f-5591cbc76dfa.node5.buuoj.cn:81/login && curl -i -s -b /tmp/web_test.cookies http://9fc9883a-fadc-4064-ba8f-5591cbc76dfa.node5.buuoj.cn:81/index`
- Result: login succeeded, `/index` rendered `Hello admin` and `flag{958ddc23-250f-44d9-b5e0-313ca2b953c5}`.

## Working Exploit Or Solve Path

- Open `/login`.
- Submit `admin / 123`.
- Follow the redirect or request `/index` with the issued `session` cookie.
- Read the flag from the rendered admin page.

## Blockers

- None.

## Next Actions

1. If needed, turn this into the standard web writeup template.
2. Keep the curl transcript or cookie as evidence in the run directory.
3. Move to the next challenge.
