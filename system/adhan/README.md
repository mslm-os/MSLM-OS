# MSLM OS adhan and prayer reminder

A small background program that plays the adhan at prayer time and shows a reminder before it, even when the Prayer times app is closed. Offline, Python standard library only.

Files: `mslm-adhan.py` (install as `/usr/bin/mslm-adhan`), `mslm-adhan.service` (a systemd USER service, install to `/usr/lib/systemd/user/`, enable with `systemctl --user enable mslm-adhan` or a preset), `tests/test_adhan.sh`.

Note on the design: the task asked for "a user timer plus a script". Prayer times change every day and a fixed timer cannot follow them, so this is one light service that sleeps until the next event (wakes at most every 30 s, reads settings when the file changes). `mslm-adhan next` shows what it will do next.

## Settings it reads (`~/.config/mslm/settings.json`, written by mslm-setting)
`prayer.method`, `prayer.asr`, `prayer.adhan_enabled`, `prayer.adhan_volume`, `prayer.reminder_minutes` (all exist in mslm-setting, PR #33) and **`prayer.lat`, `prayer.lng`** (NOT in mslm-setting yet, see gaps). Time zone and daylight saving come from the system clock.

## Behaviour
- Adhan for Fajr, Dhuhr, Asr, Maghrib, Isha. Nothing at sunrise. The complete adhan file plays from start to end (no cut or fade; the 20 s clip sent for listening was only a preview). One adhan file for all five (the repo has one adhan.mp3, in modules/prayer/assets). The player is the first found of mpv, pw-play, paplay, ffplay, with the volume setting.
- A desktop notification (notify-send) at prayer time, and before it if `prayer.reminder_minutes` > 0. The adhan sound plays only when `prayer.adhan_enabled` is true. The reminder is a notification only, no sound.
- After a suspend it still fires an event up to 2 minutes late, never older, and never twice.
- The calculation is a port of `prayer.js` in the Prayer times module, so both show the same minutes. High-latitude fallback (night/7) is included.
- The adhan file is CC BY-SA 4.0 (see modules/prayer/assets/ADHAN-LICENSE.md in the repo). The program does not change it.

## Test status
`PRAYER_JS=.../prayer.js bash tests/test_adhan.sh`: 13 checks pass here. They compare the times with `prayer.js` (run in node) for 8 place/method/date/time-zone cases, including a DST switch (New York, 8 March 2026), a high latitude (London, June), Hanafi Asr, and the southern hemisphere; plus an event test with a fake player (plays at the right minute, at the set volume, nothing when nothing is due, silent when disabled, exits 2 with no location).
**NOT TESTED:** a real audio player and a real adhan file, notify-send on KDE, the systemd user service on the ISO, suspend/resume, and the times against an official timetable (I only compared with our own prayer.js).

## Gaps (decisions or work for others)
1. **Location is not stored anywhere the program can read.** The Welcome and Prayer modules keep city and country in the browser's localStorage. The program needs `prayer.lat` and `prayer.lng` in settings.json. Fix: add those two keys to mslm-setting (small change in #33) and have the Welcome and Prayer pages call it when the city changes. Until then it waits and does nothing (`mslm-adhan next` says "no location").
2. Do not disturb and "no sound while the Quran plays" are not handled yet.
3. Separate Fajr adhan file (setting S136 exists): not done, there is only one adhan file.
4. The Settings test button can run `mslm-adhan test-play`.

## Package (PKGBUILD)
`PKGBUILD` installs: `/usr/bin/mslm-adhan`, the user service, a systemd user preset (`enable mslm-adhan.service`, so it starts for the live user without a manual step), `/usr/share/mslm/adhan/adhan.mp3` (the complete file) and `/usr/share/licenses/mslm-adhan/ADHAN-LICENSE.md` (the CC BY-SA 4.0 credit).
Depends: python, libnotify (notify-send), pipewire-pulse (pw-play/paplay). Optional: mpv. The notification icon `mslm` comes from the theme package.
NOT TESTED: `makepkg` and the preset on a real Arch/ISO build. The two `_repo` paths in the PKGBUILD point at modules/prayer/assets/adhan.mp3 and ADHAN-LICENSE.md (both exist in the repo); makepkg must run from a full checkout.

## DST
Times are built as a local wall-clock time and then converted, so they are right on days when the clocks change (Egypt, USA, Europe). `tests/test_adhan.sh` has a check for 8 Mar and 1 Nov 2026 in New York (it failed before the fix).

## Not done
Makkah method: the Ramadan rule (isha 120 min after maghrib) is not added. It needs a Hijri date, and `prayer.js` has no such rule either, so the app and the service would disagree. Needs a decision.
