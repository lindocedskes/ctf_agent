# Evaluation

Use these checks to judge whether the project workflow is helping:

- The challenge is classified correctly.
- The dispatcher routes to the narrowest useful `ctf-*` skill.
- For web link challenges, first-pass captures and the decisive reproduction live under `runs/.../http/` or another explicit artifact path.
- Notes preserve the shortest successful path.
- Notes record the winning input, final flag, and one canonical reproduction command.
- Re-running the saved commands reproduces the same intermediate result.
- The final writeup omits noise and preserves the core exploit or solve path.
- The chosen skill narrowed the search instead of broadening it.
