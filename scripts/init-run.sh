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

mkdir -p "$run_dir"
cp "$root/templates/solve-notes.md" "$run_dir/notes.md"

echo "$run_dir"
