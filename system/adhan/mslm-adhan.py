#!/usr/bin/env python3
"""MSLM OS adhan and prayer reminder. Offline. Python standard library only.

  mslm-adhan.py run                     long-running loop (the systemd user service uses this)
  mslm-adhan.py next [--json]           print the next prayer and reminder, do not play
  mslm-adhan.py times [--date Y-M-D]    print today's six times
  mslm-adhan.py test-play               play the adhan once now (for the Settings test button)

Settings (read from ~/.config/mslm/settings.json, the same file mslm-setting writes):
  prayer.method egyptian|mwl|isna|makkah|karachi (default egyptian)   prayer.asr shafi|hanafi (default shafi)
  prayer.adhan_enabled true|false (default true)   prayer.adhan_volume 0-100 (default 70)
  prayer.reminder_minutes 0-60 (default 10, 0 = no reminder)
  prayer.lat, prayer.lng   decimal degrees. REQUIRED. Without them the program does nothing and says so.
Override for tests: --lat --lng --method --asr --config FILE --now ISO-TIME --adhan FILE.
Fajr plays adhan-fajr.mp3 when it is installed; every other prayer (and Fajr without that file) plays adhan.mp3.

The calculation is a port of the one in the prayer-times module (prayer.js), so both show the same times.
The time zone and daylight saving come from the system clock (Python local time).
Not handled yet: Do not disturb, and pausing while the Quran module plays.
"""
import argparse, datetime as dt, json, math, os, shutil, subprocess, sys, time

R = math.pi / 180
METHODS = {  # fajr angle, isha angle or minutes after maghrib (same values as prayer.js)
    'egyptian': (19.5, 17.5, None), 'mwl': (18, 17, None), 'makkah': (18.5, None, 90),
    'karachi': (18, 18, None), 'isna': (15, 15, None)}
NAMES = {'fajr': 'الفجر', 'dhuhr': 'الظهر', 'asr': 'العصر', 'maghrib': 'المغرب', 'isha': 'العشاء', 'sunrise': 'الشروق'}
ADHAN_PRAYERS = ('fajr', 'dhuhr', 'asr', 'maghrib', 'isha')  # no adhan at sunrise
ADHAN_FILES = ('/usr/share/mslm/adhan/adhan.mp3', '/usr/share/mslm/modules/prayer/adhan.mp3')
ADHAN_FAJR_FILES = ('/usr/share/mslm/adhan/adhan-fajr.mp3', '/usr/share/mslm/modules/prayer/adhan-fajr.mp3')  # Fajr only (CC BY 3.0); adhan.mp3 stays the fallback
CONF = os.path.expanduser('~/.config/mslm/settings.json')

def fix(a, b):
    if math.isnan(a): return a
    a = a - b * math.floor(a / b)
    return a + b if a < 0 else a

def sin(a): return math.sin(a * R)
def cos(a): return math.cos(a * R)
def tan(a): return math.tan(a * R)
def asin(x): return math.asin(x) / R
def acos(x): return math.acos(x) / R
def atan(x): return math.atan(x) / R
def atan2(y, x): return math.atan2(y, x) / R

def _sun(jd):
    d = jd - 2451545.0
    g = fix(357.529 + 0.98560028 * d, 360); q = fix(280.459 + 0.98564736 * d, 360)
    L = fix(q + 1.915 * sin(g) + 0.020 * sin(2 * g), 360); e = 23.439 - 0.00000036 * d
    ra = atan2(cos(e) * sin(L), cos(L)) / 15
    return asin(sin(e) * sin(L)), q / 15 - fix(ra, 24)

def _julian(y, m, d):
    if m <= 2: y -= 1; m += 12
    a = y // 100; b = 2 - a + a // 4
    return math.floor(365.25 * (y + 4716)) + math.floor(30.6001 * (m + 1)) + d + b - 1524.5

def compute(y, m, d, lat, lng, tz, method='egyptian', hanafi=False):
    """Hours (0-24) per prayer in local time with offset tz hours. NaN when the sun never rises or sets."""
    fa, ia, imin = METHODS[method]
    jd = _julian(y, m, d) - lng / (15 * 24)
    nan = float('nan')
    at = lambda h: _sun(jd + h / 24) if not math.isnan(h) else (nan, nan)
    noon = lambda h: 12 - at(h)[1]
    def angle_t(angle, h, ccw):
        decl = at(h)[0]
        x = (-sin(angle) - sin(decl) * sin(lat)) / (cos(decl) * cos(lat))
        if x < -1 or x > 1: return float('nan')
        t = acos(x) / 15
        return noon(h) + (-t if ccw else t)
    t = {'fajr': 5, 'sunrise': 6, 'dhuhr': 12, 'asr': 13, 'maghrib': 18, 'isha': 18}
    for _ in range(2):
        t['fajr'] = angle_t(fa, t['fajr'], True)
        t['sunrise'] = angle_t(0.833, t['sunrise'], True)
        t['dhuhr'] = noon(t['dhuhr'])
        decl = at(t['asr'])[0]; factor = 2 if hanafi else 1
        aa = atan(1 / (factor + tan(abs(lat - decl))))
        x = (sin(aa) - sin(decl) * sin(lat)) / (cos(decl) * cos(lat))
        t['asr'] = noon(t['asr']) + (acos(x) / 15 if -1 <= x <= 1 else float('nan'))
        t['maghrib'] = angle_t(0.833, t['maghrib'], False)
        t['isha'] = t['maghrib'] + imin / 60 if imin else angle_t(ia, t['isha'], False)
    if math.isnan(t['sunrise']) or math.isnan(t['maghrib']):
        return {k: float('nan') for k in t}
    night = fix(t['sunrise'] - t['maghrib'], 24)
    if math.isnan(t['fajr']): t['fajr'] = t['sunrise'] - night / 7
    if math.isnan(t['isha']): t['isha'] = t['maghrib'] + night / 7
    adj = tz - lng / 15
    return {k: fix(v + adj, 24) for k, v in t.items()}

def hm(h): m = round(h * 60); return '%02d:%02d' % ((m // 60) % 24, m % 60)

def tz_hours(day, now_tz=None):
    """UTC offset (with DST) of the system time zone at local noon of that day."""
    noon = dt.datetime(day.year, day.month, day.day, 12).astimezone()
    return noon.utcoffset().total_seconds() / 3600

def day_times(day, cfg):
    h = compute(day.year, day.month, day.day, cfg['lat'], cfg['lng'], tz_hours(day), cfg['method'], cfg['asr'] == 'hanafi')
    out = {}
    for k, v in h.items():
        if math.isnan(v): continue
        mins = round(v * 60)
        # Naive local wall-clock time first, then attach the zone. Adding minutes to an aware midnight keeps midnight's UTC
        # offset and is 1 h off after a DST change.
        out[k] = (dt.datetime(day.year, day.month, day.day) + dt.timedelta(minutes=mins)).astimezone()
    return out

def events(now, cfg):
    """Sorted list of (time, kind, prayer) for yesterday..tomorrow. kind: reminder | adhan."""
    ev = []
    for off in (-1, 0, 1):
        day = (now + dt.timedelta(days=off)).date()
        for k, t in day_times(day, cfg).items():
            if k in ADHAN_PRAYERS:
                ev.append((t, 'adhan', k))
                if cfg['reminder'] > 0: ev.append((t - dt.timedelta(minutes=cfg['reminder']), 'reminder', k))
    return sorted(ev)

def load_cfg(a):
    d = {}
    try:
        with open(a.config or CONF, encoding='utf8') as f: d = json.load(f)
    except (OSError, ValueError): pass
    def g(k, default=None):
        v = d.get(k, default); return default if v in (None, '') else v
    def b(v): return str(v).lower() in ('1', 'true', 'yes', 'on')
    try:
        lat = float(a.lat if a.lat is not None else g('prayer.lat')); lng = float(a.lng if a.lng is not None else g('prayer.lng'))
    except (TypeError, ValueError):
        return None
    if not (-90 <= lat <= 90 and -180 <= lng <= 180): return None
    method = a.method or g('prayer.method', 'egyptian')
    if method not in METHODS: method = 'egyptian'
    asr = a.asr or g('prayer.asr', 'shafi')
    try: vol = min(100, max(0, int(g('prayer.adhan_volume', 70))))
    except (TypeError, ValueError): vol = 70
    try: rem = min(60, max(0, int(g('prayer.reminder_minutes', 10))))
    except (TypeError, ValueError): rem = 10
    return {'lat': lat, 'lng': lng, 'method': method, 'asr': 'hanafi' if asr == 'hanafi' else 'shafi',
            'enabled': b(g('prayer.adhan_enabled', True)), 'volume': vol, 'reminder': rem}

def adhan_file(a, prayer=None):
    # --adhan overrides every prayer. Otherwise Fajr tries adhan-fajr.mp3 first and falls back to adhan.mp3.
    cands = ([a.adhan] if a.adhan else []) + list(ADHAN_FILES)
    if prayer == 'fajr' and not a.adhan:
        cands = list(ADHAN_FAJR_FILES) + cands
    for p in cands:
        if p and os.path.isfile(p): return p

def play(path, volume):
    """First player that exists. Volume 0-100. Returns True if a player was started and exited 0."""
    v = max(0, min(100, volume))
    for cmd in (['mpv', '--no-video', '--really-quiet', '--volume=%d' % v, path],
                ['pw-play', '--volume', '%.2f' % (v / 100), path],
                ['paplay', '--volume=%d' % round(v * 655.36), path],
                ['ffplay', '-nodisp', '-autoexit', '-loglevel', 'quiet', '-volume', str(v), path]):
        if shutil.which(cmd[0]):
            try: return subprocess.run(cmd, timeout=600).returncode == 0
            except (OSError, subprocess.TimeoutExpired): return False
    return False

def notify(title, body):
    if shutil.which('notify-send'):
        try: subprocess.run(['notify-send', '-a', 'MSLM OS', '-i', 'mslm', title, body], timeout=10)
        except (OSError, subprocess.TimeoutExpired): pass

def fire(kind, prayer, cfg, a):
    if kind == 'reminder':
        notify('اقترب وقت صلاة ' + NAMES[prayer], 'بعد %d دقيقة' % cfg['reminder']); return
    notify('حان وقت صلاة ' + NAMES[prayer], '')
    if cfg['enabled']:
        f = adhan_file(a, prayer)
        if not f: print('mslm-adhan: no adhan file found', file=sys.stderr)
        elif not play(f, cfg['volume']): print('mslm-adhan: no working audio player', file=sys.stderr)

def now_(a):
    return dt.datetime.fromisoformat(a.now).astimezone() if a.now else dt.datetime.now().astimezone()

LATE = dt.timedelta(minutes=2)  # fire an event up to 2 min late (after suspend), never older

def cmd_run(a):
    fired = set(); cfg = None; mtime = None
    while True:
        try:
            m = os.path.getmtime(a.config or CONF)
        except OSError: m = None
        if cfg is None or m != mtime: cfg = load_cfg(a); mtime = m
        n = now_(a)
        if cfg is None:
            time.sleep(30); continue  # no location yet: wait, the Welcome/Prayer module writes it
        wait = 30
        for t, kind, p in events(n, cfg):
            key = (t.isoformat(), kind)
            if key in fired: continue
            if t <= n <= t + LATE:
                fired.add(key); fire(kind, p, cfg, a)
            elif t > n:
                wait = min(wait, max(1, (t - n).total_seconds())); break
        fired = {k for k in fired if k[0] > (n - dt.timedelta(days=2)).isoformat()}
        time.sleep(wait)

def cmd_next(a):
    cfg = load_cfg(a)
    if cfg is None: print('no location: set prayer.lat and prayer.lng', file=sys.stderr); return 2
    n = now_(a)
    nxt = [(t, k, p) for t, k, p in events(n, cfg) if t > n]
    out = {'now': n.isoformat(timespec='minutes')}
    for kind in ('reminder', 'adhan'):
        for t, k, p in nxt:
            if k == kind: out[kind] = {'prayer': p, 'at': t.isoformat(timespec='minutes')}; break
    print(json.dumps(out, ensure_ascii=False) if a.json else '\n'.join('%s %s %s' % (k, v['prayer'], v['at']) for k, v in out.items() if k != 'now'))
    return 0

def cmd_times(a):
    cfg = load_cfg(a)
    if cfg is None: print('no location: set prayer.lat and prayer.lng', file=sys.stderr); return 2
    day = dt.date.fromisoformat(a.date) if a.date else now_(a).date()
    for k, t in day_times(day, cfg).items(): print(k, t.strftime('%H:%M'))
    return 0

def cmd_test(a):
    cfg = load_cfg(a) or {'volume': 70}
    f = adhan_file(a)
    if not f: print('no adhan file', file=sys.stderr); return 3
    return 0 if play(f, cfg['volume']) else 4

def main(argv=None):
    p = argparse.ArgumentParser(description='MSLM OS adhan')
    p.add_argument('cmd', choices=['run', 'next', 'times', 'test-play'])
    for o in ('--lat', '--lng'): p.add_argument(o, type=float)
    for o in ('--method', '--asr', '--config', '--now', '--adhan', '--date'): p.add_argument(o)
    p.add_argument('--json', action='store_true')
    a = p.parse_args(argv)
    return {'run': cmd_run, 'next': cmd_next, 'times': cmd_times, 'test-play': cmd_test}[a.cmd](a)

if __name__ == '__main__':
    sys.exit(main())
