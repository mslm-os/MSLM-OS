#!/usr/bin/env bash
# Offline tests. Needs python3 and node (node only for the comparison with prayer.js, set PRAYER_JS).
# Usage: PRAYER_JS=/path/to/prayer.js bash tests/test_adhan.sh
set -u; H=$(cd "$(dirname "$0")/.." && pwd); A="python3 $H/mslm-adhan.py"; fail=0; T=$(mktemp -d)
ok(){ echo "PASS $1"; }; bad(){ echo "FAIL $1"; fail=1; }
# 1. Same times as prayer.js (minute rounding), several places, methods, dates, time zones.
if [ -n "${PRAYER_JS:-}" ] && command -v node >/dev/null; then
 while read -r tz lat lng method asr date; do
  want=$(TZ=$tz node -e "
   const P=require('$PRAYER_JS');const [y,m,d]='$date'.split('-').map(Number);
   const off=-new Date(y,m-1,d,12).getTimezoneOffset()/60;
   const t=P.compute({y,m,d},$lat,$lng,off,{method:'$method'==='egyptian'?'egypt':'$method',hanafi:'$asr'==='hanafi'});
   for(const k of ['fajr','sunrise','dhuhr','asr','maghrib','isha'])console.log(k,P.fmt(t[k],false))")
  got=$(TZ=$tz $A times --lat $lat --lng $lng --method $method --asr $asr --date $date --config /nonexistent)
  [ "$want" = "$got" ] && ok "times $tz $date $method $asr" || { bad "times $tz $date $method $asr"; diff <(echo "$want") <(echo "$got"); }
 done <<'L'
Africa/Cairo 30.0444 31.2357 egyptian shafi 2026-11-28
Africa/Cairo 30.0444 31.2357 egyptian hanafi 2026-06-21
Asia/Riyadh 21.4225 39.8262 makkah shafi 2026-03-10
America/New_York 40.7128 -74.0060 isna shafi 2026-07-04
America/New_York 40.7128 -74.0060 isna shafi 2026-03-08
Europe/London 51.5074 -0.1278 mwl shafi 2026-06-21
Asia/Karachi 24.8607 67.0011 karachi hanafi 2026-12-21
Australia/Sydney -33.8688 151.2093 mwl shafi 2026-01-15
L
else echo "SKIP comparison with prayer.js (set PRAYER_JS and install node)"; fi
# 2. Config and events with a fake player (no sound needed).
mkdir -p "$T/bin"; cat > "$T/bin/mpv" <<'P'
#!/bin/sh
echo "$@" >> "$MSLM_TEST_LOG"
P
cat > "$T/bin/notify-send" <<'P'
#!/bin/sh
echo "notify $*" >> "$MSLM_TEST_LOG"
P
chmod +x "$T/bin/"*; export MSLM_TEST_LOG="$T/log"; : > "$MSLM_TEST_LOG"
echo fake > "$T/adhan.mp3"
echo '{"prayer.lat":"30.0444","prayer.lng":"31.2357","prayer.adhan_volume":"40","prayer.reminder_minutes":"10"}' > "$T/c.json"
export TZ=Africa/Cairo
n=$($A next --json --config "$T/c.json" --now 2026-11-28T06:00:00+02:00)
echo "$n" | grep -q '"adhan": {"prayer": "fajr"\|"prayer": "dhuhr"' && ok "next prayer found: $n" || bad "next: $n"
dh=$($A times --config "$T/c.json" --date 2026-11-28 | awk '$1=="dhuhr"{print $2}')
PATH="$T/bin:$PATH" timeout 8 $A run --config "$T/c.json" --adhan "$T/adhan.mp3" --now "2026-11-28T${dh}:20+02:00" >/dev/null 2>&1
grep -q -- '--volume=40' "$MSLM_TEST_LOG" && ok "adhan played at volume 40 at dhuhr time ($dh)" || { bad "adhan not played"; cat "$MSLM_TEST_LOG"; }
: > "$MSLM_TEST_LOG"
PATH="$T/bin:$PATH" timeout 8 $A run --config "$T/c.json" --adhan "$T/adhan.mp3" --now "2026-11-28T12:00:00+02:00" >/dev/null 2>&1
grep -q mpv "$MSLM_TEST_LOG" && bad "played when nothing was due" || ok "nothing plays when nothing is due"
# 3. Disabled adhan: notification only, no sound. No location: exit 2, no crash.
echo '{"prayer.lat":"30.0444","prayer.lng":"31.2357","prayer.adhan_enabled":"false"}' > "$T/d.json"; : > "$MSLM_TEST_LOG"
PATH="$T/bin:$PATH" timeout 8 $A run --config "$T/d.json" --adhan "$T/adhan.mp3" --now "2026-11-28T${dh}:20+02:00" >/dev/null 2>&1
grep -q mpv "$MSLM_TEST_LOG" && bad "played while disabled" || ok "disabled: no sound"
$A next --config /nonexistent >/dev/null 2>&1; [ $? -eq 2 ] && ok "no location exits 2" || bad "no location"
# 4. DST: instants must be right on clock-change days (the old code was 1 h off after the change).
TZ=America/New_York python3 - "$H/mslm-adhan.py" <<'PY' && ok "DST days (New York 8 Mar, 1 Nov 2026)" || bad "DST days"
import sys, importlib.util, datetime as dt
from zoneinfo import ZoneInfo
sp = importlib.util.spec_from_file_location('a', sys.argv[1]); a = importlib.util.module_from_spec(sp); sp.loader.exec_module(a)
cfg = {'lat': 40.7128, 'lng': -74.006, 'method': 'isna', 'asr': 'shafi'}
for day in (dt.date(2026, 3, 8), dt.date(2026, 11, 1)):
    h = a.compute(day.year, day.month, day.day, cfg['lat'], cfg['lng'], a.tz_hours(day), 'isna')
    for k, t in a.day_times(day, cfg).items():
        want = (dt.datetime(day.year, day.month, day.day) + dt.timedelta(minutes=round(h[k] * 60))).replace(tzinfo=ZoneInfo('America/New_York'))
        assert t.timestamp() == want.timestamp(), (day, k, t, want)
PY
rm -rf "$T"; exit $fail
