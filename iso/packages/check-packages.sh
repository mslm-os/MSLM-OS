#!/usr/bin/env bash
# Check that every package name in the lists still exists in core/extra only (archlinux.org; testing repos are excluded).
# Usage: ./check-packages.sh packages.txt optional-voice.txt ...   Exit 1 if any name is missing.
set -u; bad=0
for f in "$@"; do
  while read -r p || [ -n "$p" ]; do
    [[ -z "$p" || "$p" == \#* ]] && continue
    n=$(curl -s -G "https://archlinux.org/packages/search/json/" --data-urlencode "name=$p" --data-urlencode "repo=Core" --data-urlencode "repo=Extra" | python3 -c "import sys,json;print(len(json.load(sys.stdin)['results']))" 2>/dev/null)
    [ "${n:-0}" -ge 1 ] || { echo "MISSING: $p ($f)"; bad=1; }
    sleep 0.3
  done < "$f"
done
[ $bad -eq 0 ] && echo "all names found"; exit $bad
