#!/usr/bin/env bash
# Build-time only: download ONE Piper voice for the chosen language, check sha256, install it.
# Usage: fetch-piper-voice.sh <lang> [outdir]   lang: en fr es de pt fa   outdir default ./piper
# Writes <outdir>/<lang>/<voice>.onnx and .onnx.json. Fails and writes nothing if a hash differs.
# Install the result to /usr/share/mslm/voice/piper/<lang>/ . Only the chosen language is installed.
set -euo pipefail
L=${1:?lang}; OUT=${2:-piper}; H=$(dirname "$(readlink -f "$0")")
read -r V D S1 S2 < <(python3 -c "
import json,sys
p=json.load(open('$H/voices.json'))['$L']
print(p['voice'],p['dir'],p['onnx_sha256'],p['json_sha256'])")
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
B=https://huggingface.co/rhasspy/piper-voices/resolve/main/$D
curl -fL --retry 3 -o "$T/$V.onnx" "$B/$V.onnx";      echo "$S1  $T/$V.onnx"      | sha256sum -c -
curl -fL --retry 3 -o "$T/$V.onnx.json" "$B/$V.onnx.json"; echo "$S2  $T/$V.onnx.json" | sha256sum -c -
mkdir -p "$OUT/$L"; cp "$T/$V.onnx" "$T/$V.onnx.json" "$OUT/$L/"
# CC BY voices (en, fr) must ship their credit with the voice.
if [ -f "$H/ATTRIBUTION.$L.txt" ]; then cp "$H/ATTRIBUTION.$L.txt" "$OUT/$L/ATTRIBUTION.txt"; fi
echo "done: $OUT/$L (install to /usr/share/mslm/voice/piper/$L/)"
