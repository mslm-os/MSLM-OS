# MSLM OS sound theme

Original sounds, made by `generate.py` from plain sine waves. Nothing is sampled or copied from any other work. License: **CC0 1.0** (public domain), so no credit is required.

Style: calm, warm and short. No melodies and no instruments, so the sounds fit a prayer or Quran session. Quiet by default (peak about -9 dB, clicks lower). Pentatonic notes only (C D E G A), so any two sounds that overlap still sound fine together.

## Build

One step for the ISO build: `DESTDIR=/path/to/rootfs sh sounds/build.sh` writes `/usr/share/sounds/mslm/index.theme` and `/usr/share/sounds/mslm/stereo/*.oga`, including `desktop-startup.oga` (used by the welcome-back feature). Needs python3 and ffmpeg.

Manual steps:

```
python3 sounds/generate.py            # writes sounds/stereo/*.wav (mono files, 44.1 kHz, 16 bit)
for f in sounds/stereo/*.wav; do ffmpeg -i "$f" -c:a libvorbis -q:a 4 "${f%.wav}.oga"; done
```

Install the folder as `/usr/share/sounds/mslm/` (with `index.theme`) and pick it in Settings > Sound > Sound theme. The file names follow the freedesktop sound naming spec, so KDE Plasma finds them.

## Sounds

| File | When | Length |
| --- | --- | --- |
| desktop-startup | Boot, after the splash | 3.2 s |
| desktop-login | Login | 1.4 s |
| desktop-logout | Logout | 1.4 s |
| desktop-shutdown | Shutdown and restart | 2.5 s |
| dialog-information | Notification | 0.9 s |
| message-new-instant | New message | 0.6 s |
| alarm-clock-elapsed | Reminder and calendar | 1.2 s |
| dialog-error | Error (low double tick, not harsh) | 0.5 s |
| dialog-warning | Warning | 0.6 s |
| dialog-question | Question dialog | 0.5 s |
| complete | Task finished | 0.9 s |
| audio-volume-change | Volume slider feedback | 0.05 s |
| button-pressed | Optional button click (off by default) | 0.02 s |
| device-added / device-removed | USB or device plugged in / out | 0.55 s |
| screen-capture | Screenshot | 0.14 s |
| trash-empty | Empty the trash | 0.35 s |
| battery-low | Battery low | 1.5 s |
| adhkar-count | Adhkar counter tap (S150) | 0.18 s |
| adhkar-complete | Adhkar target reached | 1.7 s |
| prayer-reminder | Soft reminder before prayer time (not the adhan) | 2.2 s |

## Rules for the sound settings

- A master switch "System sounds" (on by default), and a separate one for the startup sound (off by default on laptops, so it never surprises anyone in a mosque or a class).
- The adhan is a separate setting in the prayer module and does not follow the system sound switch.
- No system sound plays while the Quran module is open and playing audio, or during "Do not disturb".
- Volume of system sounds is a separate slider from the main volume.

## Ideas to test with listeners

Short sounds like the notification and error ones are easy to judge on a laptop speaker. The startup is the one to check: it should feel calm, not like a jingle. If it is too long, drop the first two swell layers in `generate.py`.
