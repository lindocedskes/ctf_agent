#!/usr/bin/env bash
set -euo pipefail

target="${1:-.}"

if [[ ! -e "$target" ]]; then
  echo "target not found: $target" >&2
  exit 1
fi

if [[ -d "$target" ]]; then
  file_hits="$(find "$target" -maxdepth 3 -type f -print0 | xargs -0r file 2>/dev/null || true)"
  name_hits="$(find "$target" -maxdepth 3 -type f 2>/dev/null | sed 's#.*/##' || true)"
else
  file_hits="$(file "$target" 2>/dev/null || true)"
  name_hits="$(basename "$target")"
fi

blob="$file_hits"$'\n'"$name_hits"

score_web=0
score_pwn=0
score_reverse=0
score_crypto=0
score_forensics=0
score_osint=0
score_malware=0
score_misc=0
score_ai_ml=0

if grep -Eqi 'Dockerfile|docker-compose|package\.json|requirements\.txt|templates|static|flask|express|django|fastapi|php|html|http|jwt|oauth|saml|graphql' <<<"$blob"; then
  score_web=$((score_web + 3))
fi

if grep -Eqi 'ELF|shared object|libc|ld-linux|\.so|\.c$|\.cpp$|pwntools|checksec|heap|rop|shellcode|format string|buffer overflow' <<<"$blob"; then
  score_pwn=$((score_pwn + 3))
fi

if grep -Eqi '\.apk$|\.wasm$|\.pyc$|firmware|bytecode|obfuscat|packed|vm|crackme|decompil|disassembl|reverse' <<<"$blob"; then
  score_reverse=$((score_reverse + 3))
fi

if grep -Eqi '\.sage$|rsa|aes|cipher|encrypt|decrypt|modulus|prime|ecc|curve|lattice|lwe|prng|gcm|cbc|ctr|hmac' <<<"$blob"; then
  score_crypto=$((score_crypto + 3))
fi

if grep -Eqi '\.pcap$|\.pcapng$|\.evtx$|\.raw$|\.dd$|\.e01$|memory dump|stego|forensic|disk image|metadata|exif|traffic|packet|volatility|wireshark|audio|video' <<<"$blob"; then
  score_forensics=$((score_forensics + 3))
fi

if grep -Eqi 'osint|geolocation|social|whois|dns|archive|username|twitter|telegram|street view|maps' <<<"$blob"; then
  score_osint=$((score_osint + 3))
fi

if grep -Eqi 'malware|beacon|c2|trojan|loader|implant|payload|powershell|pe32|\.dll$|\.exe$|dotnet|shellcode' <<<"$blob"; then
  score_malware=$((score_malware + 2))
fi

if grep -Eqi 'jail|sandbox|escape|encoding|rf|sdr|nim|esolang|piet|brainfuck|wasm game|misc|constraint' <<<"$blob"; then
  score_misc=$((score_misc + 2))
fi

if grep -Eqi 'llm|prompt injection|adversarial|model|neural|weights|embedding|token smuggling|ai-ml' <<<"$blob"; then
  score_ai_ml=$((score_ai_ml + 3))
fi

best_skill="ctf-agent"
best_score=0

for entry in \
  "ctf-web:$score_web" \
  "ctf-pwn:$score_pwn" \
  "ctf-reverse:$score_reverse" \
  "ctf-crypto:$score_crypto" \
  "ctf-forensics:$score_forensics" \
  "ctf-osint:$score_osint" \
  "ctf-malware:$score_malware" \
  "ctf-misc:$score_misc" \
  "ctf-ai-ml:$score_ai_ml"
do
  skill="${entry%%:*}"
  score="${entry##*:}"
  if (( score > best_score )); then
    best_skill="$skill"
    best_score="$score"
  fi
done

echo "$best_skill"
