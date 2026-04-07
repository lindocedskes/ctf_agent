#!/usr/bin/env bash
set -euo pipefail

target="${1:-.}"

if [[ ! -d "$target" ]]; then
  echo "directory not found: $target" >&2
  exit 1
fi

echo "[*] target: $target"
echo

echo "[*] framework hints"
find "$target" -maxdepth 2 -type f \
  \( -name 'package.json' -o -name 'requirements.txt' -o -name 'pyproject.toml' \
  -o -name 'go.mod' -o -name 'pom.xml' -o -name 'Gemfile' -o -name 'composer.json' \
  -o -name 'Dockerfile' -o -name 'docker-compose.yml' \) | sort
echo

echo "[*] route and handler candidates"
find "$target" -maxdepth 4 -type f \
  \( -name '*.py' -o -name '*.js' -o -name '*.ts' -o -name '*.php' -o -name '*.java' -o -name '*.go' \) | sort
echo

echo "[*] template candidates"
find "$target" -maxdepth 4 -type f \
  \( -name '*.html' -o -name '*.jinja' -o -name '*.j2' -o -name '*.twig' -o -name '*.ejs' -o -name '*.hbs' \) | sort
echo

echo "[*] likely sensitive patterns"
rg -n "render_template_string|send_file|subprocess|os\\.system|exec\\(|eval\\(|requests\\.|urllib|fetch\\(|axios|jwt|session|is_admin|role|redirect\\(" "$target" || true
