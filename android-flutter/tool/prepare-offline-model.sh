#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
out="android/app/src/main/assets/offline-tr-model.zip"
sha=8c8d07cec1bce31add14967c16891c84152cdf76d391e33c08278119b9ea96e5
check() { printf '%s  %s\n' "$sha" "$1" | sha256sum -c -; }
if [[ -f "$out" ]] && check "$out"; then exit 0; fi
mkdir -p "$(dirname "$out")"
temp=$(mktemp "$(dirname "$out")/offline-tr.XXXXXX")
trap 'rm -f "$temp"' EXIT
curl --fail --silent --show-error --location --retry 3 https://alphacephei.com/vosk/models/vosk-model-small-tr-0.3.zip -o "$temp"
check "$temp"
mv "$temp" "$out"
