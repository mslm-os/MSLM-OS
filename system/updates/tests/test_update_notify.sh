#!/usr/bin/env bash
# Offline tests with fake checkupdates and notify-send. Needs bash and python3. Does not test a real desktop notification.
set -u; H=$(cd "$(dirname "$0")/.." && pwd); fail=0; T=$(mktemp -d)
ok(){ echo "PASS $1"; }; bad(){ echo "FAIL $1"; fail=1; }
mkdir -p "$T/bin" "$T/cache"
fake(){ printf '#!/bin/sh\n%s\n' "$2" > "$T/bin/$1"; chmod +x "$T/bin/$1"; }
fake notify-send 'echo "$@" >> '"$T"'/notes.txt'
run(){ env -u LC_ALL -u LC_MESSAGES -u LANGUAGE PATH="$T/bin:/usr/bin:/bin" MSLM_CACHE_DIR="$T/cache" LANG=${1:-ar_EG.UTF-8} python3 "$H/mslm-update-notify"; }
nn(){ [ -f "$T/notes.txt" ] && wc -l < "$T/notes.txt" || echo 0; }
fake checkupdates 'exit 2'; run; [ "$(nn)" = 0 ] && ok "no updates: no notice" || bad "no updates"
fake checkupdates 'printf "linux 6.1-1 -> 6.1-2\nfirefox 1-1 -> 1-2\nvlc 3-1 -> 3-2\n"'; run
[ "$(nn)" = 1 ] && grep -q 'تحديثات متاحة' "$T/notes.txt" && grep -q '3 تحديثات جاهزة' "$T/notes.txt" && ok "3 updates: one Arabic notice with the count" || bad "3 updates"
run; [ "$(nn)" = 1 ] && ok "same updates again: no second notice" || bad "repeat notice"
fake checkupdates 'printf "linux 6.1-2 -> 6.1-3\n"'; run; [ "$(nn)" = 2 ] && ok "a different set: new notice" || bad "new set"
rm -f "$T/cache/update-notified.json"; run en_US.UTF-8; tail -1 "$T/notes.txt" | grep -q 'Updates available' && ok "English text when LANG is not Arabic" || bad "english"
rm -f "$T/cache/update-notified.json"; n0=$(nn); fake checkupdates 'echo "error: failed to synchronize" >&2; exit 1'; run; [ "$(nn)" = "$n0" ] && ok "offline or broken checkupdates: silent" || bad "offline"
rm -f "$T/bin/checkupdates"; PATH="$T/bin:/bin" MSLM_CACHE_DIR="$T/cache" python3 "$H/mslm-update-notify" && ok "checkupdates missing: exits quietly" || bad "missing checkupdates"
# plurals
pl(){ rm -f "$T/cache/update-notified.json"; : > "$T/notes.txt"; fake checkupdates "$2"; run "$1"; cat "$T/notes.txt"; }
pl ar_EG.UTF-8 'echo "a 1-1 -> 1-2"' | grep -q 'تحديث واحد جاهز' && ok "Arabic 1" || bad "ar 1"
pl ar_EG.UTF-8 'printf "a 1-1 -> 1-2\nb 1-1 -> 1-2\n"' | grep -q 'تحديثان جاهزان' && ok "Arabic 2" || bad "ar 2"
pl ar_EG.UTF-8 'for i in 1 2 3 4 5 6 7 8 9 10 11 12; do echo "p$i 1-1 -> 1-2"; done' | grep -q '12 تحديثاً جاهزاً' && ok "Arabic 12" || bad "ar 12"
pl en_US.UTF-8 'echo "a 1-1 -> 1-2"' | grep -q '1 update is ready' && ok "English 1" || bad "en 1"
pl en_US.UTF-8 'printf "a 1-1 -> 1-2\nb 1-1 -> 1-2\n"' | grep -q '2 updates are ready' && ok "English 2" || bad "en 2"
# language order: LC_ALL wins over LANG
rm -f "$T/cache/update-notified.json"; : > "$T/notes.txt"; fake checkupdates 'echo "a 1-1 -> 1-2"'
env LC_ALL=en_US.UTF-8 PATH="$T/bin:/usr/bin:/bin" MSLM_CACHE_DIR="$T/cache" LANG=ar_EG.UTF-8 python3 "$H/mslm-update-notify"; grep -q 'Updates available' "$T/notes.txt" && ok "LC_ALL beats LANG" || bad "LC_ALL"
rm -f "$T/cache/update-notified.json"; : > "$T/notes.txt"
env -u LC_ALL -u LC_MESSAGES -u LANG LANGUAGE=ar PATH="$T/bin:/usr/bin:/bin" MSLM_CACHE_DIR="$T/cache" python3 "$H/mslm-update-notify"; grep -q 'تحديث واحد' "$T/notes.txt" && ok "LANGUAGE=ar works" || bad "LANGUAGE"
# session bus is set from XDG_RUNTIME_DIR when missing
mkdir -p "$T/run"; touch "$T/run/bus"; rm -f "$T/cache/update-notified.json"
fake notify-send 'echo "BUS=$DBUS_SESSION_BUS_ADDRESS" >> '"$T"'/bus.txt'
env -u DBUS_SESSION_BUS_ADDRESS XDG_RUNTIME_DIR="$T/run" PATH="$T/bin:/usr/bin:/bin" MSLM_CACHE_DIR="$T/cache" LANG=en_US python3 "$H/mslm-update-notify"; grep -q "BUS=unix:path=$T/run/bus" "$T/bus.txt" && ok "session bus set from XDG_RUNTIME_DIR" || bad "bus"
grep -q 'Open Updates in Settings\|افتح التحديثات' "$H/mslm-update-notify" "$H/strings.json" && bad "old Settings sentence still there" || ok "no pointer to a Settings page that does not exist yet"
# it must never install, never use sudo or pacman
grep -v '^#' "$H/mslm-update-notify" | grep -v '^ *"""' | grep -E 'sudo|pkexec|pacman +-S|pacman +-U|flatpak +(install|update)' >/dev/null && bad "script must not install anything" || ok "script has no sudo, pacman -S or flatpak install"
python3 -c "import json;d=json.load(open('$H/strings.json'));assert all(set(v)=={'ar','en'} for k,v in d.items() if not k.startswith('_'))" && ok "strings.json: every text has ar and en" || bad "strings"
grep -q 'ExecStart=/usr/bin/mslm-update-notify' "$H/mslm-update-notify.service" && grep -q 'OnUnitActiveSec=6h' "$H/mslm-update-notify.timer" && ok "service and timer files" || bad "units"
rm -rf "$T"; exit $fail
