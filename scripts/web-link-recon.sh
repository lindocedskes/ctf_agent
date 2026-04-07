#!/usr/bin/env bash
set -euo pipefail

run_dir="${1:-}"
base_url="${2:-}"
shift 2 || true

if [[ -z "$run_dir" || -z "$base_url" ]]; then
  echo "usage: bash scripts/web-link-recon.sh <run-dir> <base-url> [path ...]" >&2
  echo "example: bash scripts/web-link-recon.sh runs/20260407-baby-web http://target.example.com" >&2
  exit 1
fi

mkdir -p "$run_dir/http"

if [[ $# -gt 0 ]]; then
  paths=("$@")
else
  paths=("/" "/login" "/register" "/index" "/admin" "/robots.txt")
fi

summary="$run_dir/http/summary.txt"
: > "$summary"

for path in "${paths[@]}"; do
  safe_name="$(printf '%s' "$path" | sed 's#^/##; s#[^A-Za-z0-9._-]#_#g')"
  if [[ -z "$safe_name" ]]; then
    safe_name="root"
  fi

  out="$run_dir/http/${safe_name}.txt"
  url="${base_url%/}${path}"

  {
    echo "# URL"
    echo "$url"
    echo
    curl -i -s "$url"
  } > "$out"

  status="$(awk 'toupper($1) ~ /^HTTP\// {print $2; exit}' "$out")"
  location="$(awk -F': ' 'tolower($1) == "location" {gsub("\r", "", $2); print $2; exit}' "$out")"
  cookie="$(awk -F': ' 'tolower($1) == "set-cookie" {gsub("\r", "", $2); print $2; exit}' "$out")"

  echo "$path status=${status:-unknown} location=${location:-none}" >> "$summary"
  if [[ -n "${cookie:-}" ]]; then
    echo "$path set-cookie=${cookie}" >> "$summary"
  fi
done

echo "$summary"
