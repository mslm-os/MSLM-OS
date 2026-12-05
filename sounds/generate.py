#!/usr/bin/env python3
"""MSLM OS sound theme generator. Python standard library only.

Every sound is made from plain sine waves with soft envelopes, written by this
script. Nothing is sampled or copied, so the sounds are original work. They are
released under CC0 1.0 (public domain) by the MSLM OS project.

Design rules: calm and warm, short, no melodies and no instruments, so they sit
well in a prayer or Quran session. Quiet by default (peak about -9 dBFS).

Usage:  python3 sounds/generate.py [out_dir]    (default: sounds/stereo)
Then, optional, convert to Ogg for the freedesktop theme:
        for f in out/*.wav; do ffmpeg -i "$f" -c:a libvorbis -q:a 4 "${f%.wav}.oga"; done
"""
import math, os, random, struct, sys, wave

SR = 44100
random.seed(7)  # same noise every run

def env(n, a, r, curve=2.0):
    """attack/release envelope over n samples, times in samples"""
    out = []
    for i in range(n):
        e = 1.0
        if i < a: e = (i / a) ** 1.0
        if i > n - r: e = min(e, ((n - i) / r) ** curve)
        out.append(e)
    return out

def tone(freq, dur, amp=0.5, attack=0.01, release=None, decay=3.0, harm=((1, 1.0), (2, 0.25), (3, 0.08))):
    """soft bell-like tone: sine plus quiet harmonics, exponential decay"""
    n = int(SR * dur)
    release = dur * 0.6 if release is None else release
    e = env(n, int(SR * attack), int(SR * release))
    buf = [0.0] * n
    for i in range(n):
        t = i / SR
        v = 0.0
        for k, w in harm:
            v += w * math.sin(2 * math.pi * freq * k * t)
        buf[i] = v * amp * e[i] * math.exp(-decay * t / dur)
    return buf

def mix(parts, total=None):
    """parts: list of (start_seconds, samples)"""
    n = max(int(SR * s) + len(b) for s, b in parts) if total is None else int(SR * total)
    out = [0.0] * n
    for s, b in parts:
        o = int(SR * s)
        for i, v in enumerate(b):
            if o + i < n: out[o + i] += v
    return out

def swell(freq, dur, amp=0.3, attack=0.5):
    """slow pad swell for boot and login"""
    n = int(SR * dur)
    e = env(n, int(SR * attack), int(SR * dur * 0.55), 1.6)
    return [amp * e[i] * (math.sin(2 * math.pi * freq * i / SR) + 0.3 * math.sin(2 * math.pi * freq * 2.003 * i / SR)) for i in range(n)]

def click(dur=0.03, amp=0.4, freq=1800):
    n = int(SR * dur)
    return [amp * math.sin(2 * math.pi * freq * i / SR) * math.exp(-9 * i / n) for i in range(n)]

def noise_burst(dur, amp=0.3, lp=0.25):
    n = int(SR * dur); y = 0.0; out = []
    for i in range(n):
        y += lp * (random.uniform(-1, 1) - y)
        out.append(amp * y * math.exp(-6 * i / n))
    return out

def fade(buf, ms=8):
    f = int(SR * ms / 1000)
    for i in range(min(f, len(buf))):
        buf[i] *= i / f; buf[-1 - i] *= i / f
    return buf

def normalize(buf, peak=0.35):
    m = max(abs(v) for v in buf) or 1.0
    return [v * peak / m for v in buf]

# Notes (equal temperament, A4 = 440). A calm pentatonic set.
N = {'C4': 261.63, 'D4': 293.66, 'E4': 329.63, 'G4': 392.00, 'A4': 440.00,
     'C5': 523.25, 'D5': 587.33, 'E5': 659.25, 'G5': 783.99, 'A5': 880.00, 'C6': 1046.50}

SOUNDS = {}

# 1. Boot: slow warm swell on C4+G4+C5, then a soft bell on E5. About 3.2 s.
SOUNDS['desktop-startup'] = lambda: mix([
    (0.0, swell(N['C4'], 3.2, 0.30, 0.9)), (0.25, swell(N['G4'], 2.9, 0.22, 0.9)),
    (0.5, swell(N['C5'], 2.7, 0.16, 0.9)), (1.4, tone(N['E5'], 1.8, 0.35, decay=3.5))])
# 2. Login: two rising soft bells. About 1.4 s.
SOUNDS['desktop-login'] = lambda: mix([(0.0, tone(N['G4'], 1.0, 0.4)), (0.22, tone(N['D5'], 1.2, 0.4))])
# 3. Logout: two falling soft bells.
SOUNDS['desktop-logout'] = lambda: mix([(0.0, tone(N['D5'], 1.0, 0.4)), (0.22, tone(N['G4'], 1.2, 0.4))])
# 4. Shutdown: slow falling swell.
SOUNDS['desktop-shutdown'] = lambda: mix([
    (0.0, tone(N['E5'], 1.6, 0.3, decay=3)), (0.3, swell(N['G4'], 2.0, 0.22, 0.3)), (0.5, swell(N['C4'], 2.0, 0.25, 0.3))])
# 5. Notification: one clean bell with a quiet second partial.
SOUNDS['dialog-information'] = lambda: mix([(0.0, tone(N['A5'], 0.9, 0.35, decay=4)), (0.0, tone(N['E5'], 0.9, 0.2, decay=4))])
# 6. Message: two short drops.
SOUNDS['message-new-instant'] = lambda: mix([(0.0, tone(N['E5'], 0.35, 0.35, decay=5)), (0.14, tone(N['A5'], 0.5, 0.35, decay=5))])
# 7. Reminder / calendar: three even bells, gentle.
SOUNDS['alarm-clock-elapsed'] = lambda: mix([(i * 0.28, tone(N['D5'], 0.6, 0.35, decay=4)) for i in range(3)])
# 8. Error: low double tick, not harsh.
SOUNDS['dialog-error'] = lambda: mix([(0.0, tone(196.0, 0.22, 0.5, decay=6, harm=((1, 1), (2, .1)))), (0.18, tone(174.6, 0.3, 0.5, decay=6, harm=((1, 1), (2, .1))))])
# 9. Warning: two equal mid tones.
SOUNDS['dialog-warning'] = lambda: mix([(0.0, tone(N['A4'], 0.25, 0.45, decay=5)), (0.25, tone(N['A4'], 0.35, 0.45, decay=5))])
# 10. Success / task complete: rising two notes with a quiet top.
SOUNDS['complete'] = lambda: mix([(0.0, tone(N['C5'], 0.4, 0.35, decay=4)), (0.12, tone(N['G5'], 0.8, 0.35, decay=4))])
# 11. Volume change feedback: short tick.
SOUNDS['audio-volume-change'] = lambda: click(0.05, 0.5, 1400)
# 12. Click / button.
SOUNDS['button-pressed'] = lambda: click(0.025, 0.4, 2200)
# 13. Device connected / removed.
SOUNDS['device-added'] = lambda: mix([(0.0, tone(N['E5'], 0.3, 0.35, decay=5)), (0.1, tone(N['A5'], 0.45, 0.35, decay=5))])
SOUNDS['device-removed'] = lambda: mix([(0.0, tone(N['A5'], 0.3, 0.35, decay=5)), (0.1, tone(N['E5'], 0.45, 0.35, decay=5))])
# 14. Screenshot: soft click with a short airy burst.
SOUNDS['screen-capture'] = lambda: mix([(0.0, click(0.04, 0.5, 1600)), (0.02, noise_burst(0.12, 0.35))])
# 15. Trash empty: short falling airy sweep.
SOUNDS['trash-empty'] = lambda: mix([(0.0, noise_burst(0.35, 0.6, 0.12)), (0.0, tone(300, 0.3, 0.2, decay=6, harm=((1, 1),)))])
# 16. Battery low: two slow low bells.
SOUNDS['battery-low'] = lambda: mix([(0.0, tone(N['G4'], 0.8, 0.4, decay=3)), (0.5, tone(N['C4'], 1.0, 0.4, decay=3))])
# 17. Dialog / question: a single mid bell.
SOUNDS['dialog-question'] = lambda: tone(N['D5'], 0.5, 0.4, decay=4)

# 18. Islamic modules. Adhkar counter tick, adhkar target reached (33/100), soft pre-prayer reminder.
SOUNDS['adhkar-count'] = lambda: mix([(0.0, tone(N['E5'], 0.18, 0.3, decay=7, harm=((1, 1),)))])
SOUNDS['adhkar-complete'] = lambda: mix([(0.0, tone(N['G4'], 0.9, 0.35, decay=3)), (0.18, tone(N['D5'], 1.0, 0.35, decay=3)), (0.36, tone(N['G5'], 1.3, 0.3, decay=3))])
SOUNDS['prayer-reminder'] = lambda: mix([(0.0, tone(N['D5'], 1.3, 0.35, decay=3)), (0.0, tone(N['G4'], 1.3, 0.25, decay=3)), (0.9, tone(N['D5'], 1.3, 0.3, decay=3)), (0.9, tone(N['G4'], 1.3, 0.2, decay=3))])

def write(path, buf):
    buf = fade(normalize(buf))
    with wave.open(path, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, v)) * 32767)) for v in buf))

def main():
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'stereo')
    os.makedirs(out, exist_ok=True)
    for name, fn in SOUNDS.items():
        buf = fn()
        write(os.path.join(out, name + '.wav'), buf)
        print(f'{name}.wav  {len(buf) / SR:.2f}s')

if __name__ == '__main__':
    main()
