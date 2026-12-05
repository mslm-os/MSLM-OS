#!/usr/bin/env python3
"""MSLM OS: "Welcome" at desktop start. Standard library only.

Runs once per login from /etc/xdg/autostart/mslm-welcome-back.desktop. It
  1. does nothing in the live session (/run/archiso exists) or when switched off,
  2. finds the language (no name is shown: the greeting is just "Welcome"),
  3. takes a screenshot of the desktop (spectacle, optional) for the blur,
  4. shows the full-screen QML overlay (overlay.qml) for N seconds,
  5. plays the startup sound. There is no voice: the greeting is text only.

Environment variables (the public interface, also settable by other scripts):
  MSLM_WB_TEXT  text to show (default: built from phrases.json)
  MSLM_WB_RTL   1 for right-to-left (default: from phrases.json)
  MSLM_WB_SECS  seconds on screen (default 3)
  MSLM_WB_BG    path of a desktop screenshot used for the blur (default: taken here)
  MSLM_WB_THEME white or black, the overlay look (default: "theme" in the settings file, else black)
Settings file (optional): ~/.config/mslm/welcome-back.json
  {"enabled": true, "overlay": true, "seconds": 3, "language": "auto", "theme": "black"}
Options: --print (show what would happen), --lang xx (force a language), --force (also in the live session).
"""
import json, os, pwd, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
PHRASES = os.path.join(HERE, 'phrases.json')
QML = os.path.join(HERE, 'overlay.qml')
STARTUP = '/usr/share/sounds/mslm/stereo/desktop-startup.oga'
CONF = os.path.expanduser('~/.config/mslm/welcome-back.json')

def settings():
    d = {'enabled': True, 'overlay': True, 'seconds': 3, 'language': 'auto', 'theme': 'black'}
    try: d.update(json.load(open(CONF, encoding='utf8')))
    except Exception: pass
    return d

def user_name():
    p = pwd.getpwuid(os.getuid())
    full = (p.pw_gecos or '').split(',')[0].strip()
    return full.split()[0] if full else p.pw_name  # first name only

def language(cfg, forced):
    code = forced or (cfg['language'] if cfg['language'] != 'auto' else (os.environ.get('LC_MESSAGES') or os.environ.get('LANG') or 'en'))
    return code.replace('-', '_').split('_')[0].split('.')[0].lower() or 'ar'

def first(*names):
    for n in names:
        if shutil.which(n): return n

def screenshot():
    """Desktop screenshot for the blur. Returns a path or ''. Never blocks for long."""
    if not shutil.which('spectacle'): return ''
    path = os.path.join(tempfile.gettempdir(), 'mslm-wb-%d.png' % os.getuid())
    try:
        subprocess.run(['spectacle', '-b', '-n', '-f', '-o', path], timeout=3,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception: return ''
    return path if os.path.exists(path) else ''

def main():
    a = sys.argv[1:]
    dry = '--print' in a
    forced = a[a.index('--lang') + 1] if '--lang' in a else None
    if os.path.exists('/run/archiso') and '--force' not in a: return  # live session: no welcome back
    cfg = settings()
    if not cfg['enabled']: return
    data = json.load(open(PHRASES, encoding='utf8'))
    lang = language(cfg, forced)
    entry = data['languages'].get(lang) or data['languages'][data['default']]
    text = os.environ.get('MSLM_WB_TEXT') or entry['text']  # "Welcome" only, no name
    rtl = os.environ.get('MSLM_WB_RTL') or ('1' if entry['rtl'] else '0')
    secs = str(max(1, min(10, int(os.environ.get('MSLM_WB_SECS') or cfg['seconds']))))
    if dry:
        print(json.dumps({'language': lang, 'text': text, 'rtl': rtl, 'secs': secs, 'voice': None}, ensure_ascii=False, indent=1))
        return
    procs = []
    if cfg['overlay'] and shutil.which('qml6'):
        env = dict(os.environ, MSLM_WB_TEXT=text, MSLM_WB_RTL=rtl, MSLM_WB_SECS=secs)
        bg = os.environ.get('MSLM_WB_BG') or screenshot()
        theme = os.environ.get('MSLM_WB_THEME') or cfg.get('theme') or 'black'
        theme = 'white' if theme == 'white' else 'black'
        cmd = ['qml6', QML, '--text', text, '--theme', theme, '--rtl', rtl, '--secs', secs] + (['--bg', bg] if bg else [])
        procs.append(subprocess.Popen(cmd, env=env))
    pl = first('pw-play', 'paplay')
    if pl and os.path.exists(STARTUP):
        procs.append(subprocess.Popen([pl, STARTUP]))
    for p in procs:
        try: p.wait(timeout=int(secs) + 2)
        except Exception: p.terminate()

if __name__ == '__main__':
    main()
