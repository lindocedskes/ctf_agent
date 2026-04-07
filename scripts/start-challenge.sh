#!/usr/bin/env bash
set -euo pipefail

name="${1:-}"
category="${2:-}"
entry_mode="${3:-}"
target="${4:-}"

if [[ -z "$name" || -z "$category" || -z "$entry_mode" || -z "$target" ]]; then
  echo "usage: bash scripts/start-challenge.sh <name> <category> <entry-mode> <target>" >&2
  echo "example: bash scripts/start-challenge.sh baby-web ctf-web link http://target.example.com" >&2
  echo "example: bash scripts/start-challenge.sh baby-pwn ctf-pwn attachment challenges/baby-pwn" >&2
  exit 1
fi

if [[ "$entry_mode" != "link" && "$entry_mode" != "attachment" ]]; then
  echo "entry-mode must be 'link' or 'attachment'" >&2
  exit 1
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
run_dir="$(bash "$root/scripts/init-run.sh" "$name")"
notes="$run_dir/notes.md"
today="$(date +%F)"

python3 - "$notes" "$name" "$today" "$category" "$entry_mode" "$target" <<'PY'
from pathlib import Path
import sys

notes_path = Path(sys.argv[1])
challenge = sys.argv[2]
today = sys.argv[3]
category = sys.argv[4]
entry_mode = sys.argv[5]
target = sys.argv[6]

text = notes_path.read_text()
text = text.replace("- Challenge:", f"- Challenge: {challenge}", 1)
text = text.replace("- Date:", f"- Date: {today}", 1)
text = text.replace("- Category:", f"- Category: {category}", 1)
text = text.replace("- Entry mode:", f"- Entry mode: {entry_mode}", 1)
text = text.replace("- Target:", f"- Target: {target}", 1)

if entry_mode == "attachment":
    text = text.replace("- Source path:", f"- Source path: {target}", 1)
else:
    text = text.replace("- URL or host:", f"- URL or host: {target}", 1)

notes_path.write_text(text)
PY

echo "$run_dir"
