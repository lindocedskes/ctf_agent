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
  echo "[*] top-level entries"
  find "$target" -maxdepth 2 -printf "%y %p\n" | sort
  echo

  echo "[*] candidate challenge files"
  find "$target" -maxdepth 3 -type f \
    \( -name '*.so' -o -name '*.py' -o -name '*.c' -o -name '*.cpp' -o -name '*.js' \
    -o -name '*.php' -o -name '*.html' -o -name '*.pcap' -o -name '*.pcapng' \
    -o -name 'Dockerfile' -o -name 'docker-compose.yml' -o -name 'flag*' \
    -o -name 'ld-*' -o -name 'ld-linux*' -o -name 'libc*' \) | sort
  echo

  echo "[*] file types"
  find "$target" -maxdepth 2 -type f -print0 | xargs -0r file
else
  echo "[*] file type"
  file "$target"
fi
