#!/usr/bin/env python3
"""MSLM OS module checks. Run from the repo root: python3 tests/check_modules.py
Checks every folder in modules/: manifest, entry and icon files, no outside web
requests (the modules must work offline), JS syntax (when node is installed),
RTL/lang attributes, and the Quran/Tanzil notice. Exit code 1 if anything fails."""
import json, os, re, shutil, subprocess, sys, tempfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
MODS = os.path.join(ROOT, 'modules')
REQ = ['id', 'name_ar', 'name_en', 'description_ar', 'description_en', 'version', 'entry', 'icon']
fails, warns = [], []

def fail(m, msg): fails.append(f'{m}: {msg}')
def warn(m, msg): warns.append(f'{m}: {msg}')

# things that would load from the network
NET = [r'<(?:script|link|img|iframe|source|audio|video)\b[^>]*\b(?:src|href)\s*=\s*["\']?(?:https?:)?//',
       r'url\(\s*["\']?(?:https?:)?//', r'@import\s+(?:url\()?["\']?(?:https?:)?//',
       r'\bfetch\(\s*["\']https?://', r'XMLHttpRequest', r'new\s+WebSocket\(', r'importScripts\(\s*["\']https?://']

def text_files(d):
    for base, _, fs in os.walk(d):
        for f in fs:
            if f.endswith(('.html', '.js', '.css', '.json', '.svg')):
                yield os.path.join(base, f)

def main():
    if not os.path.isdir(MODS): sys.exit('modules/ folder not found')
    node = shutil.which('node')
    if not node: warns.append('node not installed: JS syntax check skipped')
    names = sorted(d for d in os.listdir(MODS) if os.path.isdir(os.path.join(MODS, d)))
    for m in names:
        d = os.path.join(MODS, m)
        mf = os.path.join(d, 'manifest.json')
        if not os.path.isfile(mf): fail(m, 'manifest.json missing'); continue
        try: man = json.load(open(mf, encoding='utf8'))
        except Exception as e: fail(m, f'manifest.json is not valid JSON ({e})'); continue
        for k in REQ:
            if not man.get(k): fail(m, f'manifest key "{k}" missing or empty')
        if man.get('id') and man['id'] != m: fail(m, f'manifest id "{man["id"]}" differs from folder name')
        for k in ('entry', 'icon'):
            if man.get(k) and not os.path.isfile(os.path.join(d, man[k])): fail(m, f'{k} file "{man[k]}" not found')
        entry = os.path.join(d, man.get('entry', 'index.html'))
        html = open(entry, encoding='utf8').read() if os.path.isfile(entry) else ''
        if html:
            if 'charset' not in html[:600].lower(): fail(m, 'no charset meta in the first 600 characters')
            if not re.search(r'<html[^>]*\blang=', html): warn(m, 'html has no lang attribute')
            if not re.search(r'dir\s*=|\.dir\s*=', html): warn(m, 'no RTL/LTR handling found')
            # every local script/link target must exist
            for ref in re.findall(r'(?:src|href)\s*=\s*["\']([^"\'#?]+)', html):
                if re.match(r'(?:[a-z]+:|//|data:)', ref): continue
                if not os.path.exists(os.path.join(d, ref)): fail(m, f'referenced file missing: {ref}')
        for f in text_files(d):
            t = open(f, encoding='utf8', errors='replace').read()
            rel = os.path.relpath(f, ROOT)
            for p in NET:
                if re.search(p, t, re.I): fail(m, f'possible outside network use in {rel} (pattern {p[:28]}...)')
            if f.endswith('.json'):
                try: json.loads(t)
                except Exception as e: fail(m, f'{rel} is not valid JSON ({e})')
            if node and f.endswith('.js'):
                r = subprocess.run([node, '--check', f], capture_output=True, text=True)
                if r.returncode: fail(m, f'JS syntax error in {rel}: {r.stderr.strip().splitlines()[0] if r.stderr else ""}')
            # inline scripts in html
            if node and f.endswith('.html'):
                for i, body in enumerate(re.findall(r'<script(?![^>]*\bsrc=)[^>]*>(.*?)</script>', t, re.S)):
                    tmp = tempfile.NamedTemporaryFile('w', suffix='.js', delete=False, encoding='utf8'); tmp.write(body); tmp.close()
                    r = subprocess.run([node, '--check', tmp.name], capture_output=True, text=True); os.unlink(tmp.name)
                    if r.returncode: fail(m, f'inline script {i+1} in {rel} has a syntax error')
        if m == 'quran':
            for f in text_files(os.path.join(d, 'assets')):
                if os.path.basename(f).startswith('quran-') and 'tanzil' not in open(f, encoding='utf8').read(2000).lower():
                    fail(m, f'Tanzil notice missing at the top of {os.path.relpath(f, ROOT)}')
            if 'tanzil.net' not in html.lower(): fail(m, 'visible Tanzil credit link not found in index.html')
        if m == 'prayer':
            ad = os.path.join(d, 'assets', 'adhan.mp3')
            if not os.path.isfile(ad): warn(m, 'assets/adhan.mp3 not in the repo yet (the adhan will be silent)')
        if m == 'welcome' and 'Arch Linux and KDE Plasma' not in html: fail(m, 'credit line "Arch Linux and KDE Plasma" missing')
        for f in text_files(d):
            if re.search(r'#(?:00[0-9a-f]{2}ff|[0-3][0-9a-f]{1}[0-9a-f]{2}ff)\b', open(f, encoding='utf8', errors='replace').read(), re.I) and f.endswith(('.html', '.css')):
                warn(m, f'possible blue colour (#..ff) in {os.path.relpath(f, ROOT)}: check the design rule (no blue)')
        print(('PASS ' if not any(x.startswith(m + ':') for x in fails) else 'FAIL ') + m)
    for w in warns: print('WARN', w)
    for f in fails: print('FAIL', f)
    print(f'{len(names)} modules, {len(fails)} failures, {len(warns)} warnings')
    sys.exit(1 if fails else 0)

main()
