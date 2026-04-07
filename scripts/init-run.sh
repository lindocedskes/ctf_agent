#!/usr/bin/env bash
set -euo pipefail

name="${1:-}"

if [[ -z "$name" ]]; then
  echo "usage: bash scripts/init-run.sh <challenge-name>" >&2
  exit 1
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
stamp="$(date +%Y%m%d)"
run_dir="$root/runs/${stamp}-${name}"

mkdir -p \
  "$run_dir" \
  "$run_dir/artifacts" \
  "$run_dir/http" \
  "$run_dir/loot" \
  "$run_dir/screenshots"

if [[ ! -f "$run_dir/notes.md" ]]; then
  cp "$root/templates/solve-notes.md" "$run_dir/notes.md"
fi

echo "$run_dir"
