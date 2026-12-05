# Welcome back (system/welcome-back)

When the desktop starts: a soft startup sound, the text "Welcome" shows full screen over a blurred desktop for 3 seconds. There is no voice: the greeting is text only.

## Parts

| File | What it does |
| --- | --- |
| `mslm-welcome-back.py` | Runs once per login. Skips the live session (`/run/archiso`) and when switched off. Finds the language (no name is shown), takes a desktop screenshot (spectacle) for the blur, opens the overlay, plays the startup sound. `--print` shows what would happen, `--lang xx` forces a language, `--force` also runs in the live session. Standard library only. |
| `overlay.qml` | The full-screen overlay for `qml6` (Qt 6.5+): frameless, full screen, translucent, blurred screenshot behind, fade in and out, quits after N seconds (click closes it early). QML cannot read environment variables, so values are arguments: `qml6 overlay.qml --text "..." --rtl 0 --secs 3 --bg /path/shot.png`. The script exports `MSLM_WB_TEXT`, `MSLM_WB_RTL`, `MSLM_WB_SECS`, `MSLM_WB_BG` and builds these arguments, so call the script, not qml6, when you can. |
| `phrases.json` | The phrase in 29 languages with a right-to-left flag. Written by the project, not checked by native speakers: please review. |
| `mslm-welcome-back.desktop` | KDE autostart entry. Install to `/etc/xdg/autostart/mslm-welcome-back.desktop`, files to `/usr/share/mslm/welcome-back/`. |
| `overlay.html` | Design reference only (the first web version). Not used at runtime. |

## Offline and licences

- Blur: the overlay blurs a screenshot taken just before it opens, so it works on any compositor. Without a screenshot it falls back to a dark glass veil.
- The scripts, the QML and the page are original, CC0 1.0. The startup sound is from `sounds/generate.py` (CC0), installed as `/usr/share/sounds/mslm/stereo/desktop-startup.oga`.

## Settings (for the Settings app)

`~/.config/mslm/welcome-back.json`:

```
{"enabled": true, "overlay": true, "seconds": 3, "language": "auto"}
```

Suggested switches: Welcome back (on/off), Show full screen, Language (auto or pick). It should stay silent when system sounds are off.
