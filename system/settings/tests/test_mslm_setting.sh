#!/usr/bin/env bash
# Offline checks: validation, no shell injection, dry-run commands, coming-later refusal.
# Does NOT touch KDE or the system (dry-run only, plus a temp HOME for MSLM's own file).
set -u
S="$(dirname "$0")/../mslm-setting"; pass=0; fail=0
t(){ local name=$1 want=$2; shift 2; local out; out=$("$@" 2>&1); local rc=$?
  if [[ "$out" == *"$want"* ]]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $name: want [$want] got [$out] rc=$rc"; fi; }
t list-count "ready" "$S" list
t unknown "unknown setting" "$S" get nope
t int-range "must be between" "$S" --dry-run set sound.volume 150
t int-nan "expected a number" "$S" --dry-run set sound.volume abc
t choice "must be one of" "$S" --dry-run set power.profile turbo
t bool "expected true or false" "$S" --dry-run set appearance.blur maybe
t tz-inject "bad time zone" "$S" --dry-run set system.timezone 'Africa/Cairo; rm -rf ~'
t host-bad "letters, digits" "$S" --dry-run set system.hostname 'a b'
t layout-bad "e.g. us,ar" "$S" --dry-run set language.keyboard_layouts 'us;ar'
t browser-bad ".desktop" "$S" --dry-run set apps.default_browser 'x; ls'
t later "coming later" "$S" set sound.theme x
t dry-vol "+ wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.70" "$S" --dry-run set sound.volume 70
t dry-kde "+ kwriteconfig6 --file kscreenlockerrc --group Daemon --key Timeout --type int 10" "$S" --dry-run set privacy.lock_minutes 10
t dry-layout "--key Use --type bool true" "$S" --dry-run set language.keyboard_layouts us,ar
t dry-air "+ nmcli radio all off" "$S" --dry-run set network.airplane true
t dry-power "+ powerprofilesctl set balanced" "$S" --dry-run set power.profile balanced
H=$(mktemp -d); export HOME=$H
"$S" set prayer.asr hanafi >/dev/null; t own-roundtrip "hanafi" "$S" get prayer.asr
t own-default "egyptian" "$S" get prayer.method
t lat-empty "" "$S" get prayer.lat
"$S" set prayer.lat 30.0444 >/dev/null; "$S" set prayer.lng 31.2357 >/dev/null
t lat-roundtrip "30.0444" "$S" get prayer.lat
t lng-roundtrip "31.2357" "$S" get prayer.lng
t lat-range "must be between" "$S" set prayer.lat 95
t lng-range "must be between" "$S" set prayer.lng -200
t lat-nan "expected a number" "$S" set prayer.lat abc
rm -rf "$H"
echo "passed=$pass failed=$fail"; [ $fail -eq 0 ]
