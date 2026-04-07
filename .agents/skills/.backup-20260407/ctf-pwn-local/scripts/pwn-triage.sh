#!/usr/bin/env bash
set -euo pipefail

target="${1:-.}"

if [[ ! -e "$target" ]]; then
  echo "target not found: $target" >&2
  exit 1
fi

echo "[*] target: $target"
echo

if [[ -d "$target" ]]; then
  echo "[*] candidate runtime files"
  find "$target" -maxdepth 3 -type f \
    \( -name '*.so' -o -name 'ld-*' -o -name 'ld-linux*' -o -name 'Dockerfile' \
    -o -name 'docker-compose.yml' -o -name '*.c' -o -name '*.cpp' -o -name '*.py' \) | sort
  echo

  echo "[*] executable-like files"
  find "$target" -maxdepth 2 -type f -print0 | xargs -0r file | rg "ELF|executable|shared object" || true
  echo

  echo "[*] imported libc and sensitive symbols"
  find "$target" -maxdepth 2 -type f -print0 | xargs -0r file | awk -F: '/ELF/ {print $1}' | while read -r f; do
    echo "==> $f"
    strings -a "$f" | rg "system|puts|printf|gets|fgets|read|recv|win|/bin/sh" || true
    echo
  done
else
  echo "[*] file"
  file "$target"
  echo
  echo "[*] strings hits"
  strings -a "$target" | rg "system|puts|printf|gets|fgets|read|recv|win|/bin/sh" || true
fi
