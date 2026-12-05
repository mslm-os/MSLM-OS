#!/bin/sh
# Builds the MSLM sound theme into $DESTDIR/usr/share/sounds/mslm/ (Ogg Vorbis, freedesktop layout).
# Needs python3 and ffmpeg (or oggenc). Example:  DESTDIR=/tmp/pkg sh sounds/build.sh
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
OUT="${DESTDIR:-}/usr/share/sounds/mslm"
TMP=$(mktemp -d)
python3 "$HERE/generate.py" "$TMP" >/dev/null
mkdir -p "$OUT/stereo"
for f in "$TMP"/*.wav; do
  n=$(basename "$f" .wav)
  ffmpeg -v error -y -i "$f" -c:a libvorbis -q:a 4 "$OUT/stereo/$n.oga"
done
cp "$HERE/index.theme" "$OUT/index.theme"
rm -rf "$TMP"
echo "installed $(ls "$OUT/stereo" | wc -l) sounds in $OUT"
echo "startup sound: $OUT/stereo/desktop-startup.oga"
