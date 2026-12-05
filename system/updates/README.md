# MSLM OS update notice (system/updates)

An update is never installed silently. This package only **tells the user** that updates are ready, and explains the restore point. Status: **NOT TESTED on a real desktop.** Tests use fake `checkupdates` and `notify-send`.

| File | Installs to | What it does |
|---|---|---|
| `mslm-update-notify` | `/usr/bin/` | Runs `checkupdates` (package `pacman-contrib`, no root needed) and shows one notification per set of pending updates, in Arabic or English by `LANG`. Installs nothing, never uses sudo or pacman -S. Offline or failing checks stay silent. |
| `mslm-update-notify.service`, `.timer` | `/usr/lib/systemd/user/` | User timer: 10 minutes after login, then every 6 hours (random delay up to 15 minutes). Enabled for all users by a symlink in `timers.target.wants`. |
| `strings.json` | `/usr/share/mslm/updates/` | Arabic and English texts for the Settings > Updates page: restore point first, you decide, restore point failed, snapshots off on small disks. |
| `PKGBUILD` | | Depends: python, pacman-contrib, libnotify (all in `iso/packages`, check). |

## The notice
Arabic, with the right plural: "تحديث واحد جاهز." / "تحديثان جاهزان." / "3 تحديثات جاهزة." (3 to 10) / "12 تحديثاً جاهزاً." Then: "لن يُثبَّت شيء بدون موافقتك. عند التحديث يحاول النظام حفظ نقطة استعادة أولاً. صفحة التحديث في الإعدادات قريباً، وإلى ذلك الحين لا يتغير شيء من تلقاء نفسه." English has the same text ("1 update is ready." / "N updates are ready.").

Language: the first non-empty of `LC_ALL`, `LC_MESSAGES`, `LANGUAGE`, `LANG` (`C` and `POSIX` are skipped); `ar*` gives Arabic, anything else English.

Session bus: `notify-send` needs the user's D-Bus session bus. The service sets `DBUS_SESSION_BUS_ADDRESS=unix:path=%t/bus`, and the script sets it from `XDG_RUNTIME_DIR` if it is missing. If there is still no bus, no notice is shown and it tries again next time. NOT TESTED on a real login session.

There is no "open Settings" instruction yet because the Updates page is not built. Add it when that page exists.

It says "tries" because the build team's design is that updates are never blocked: if a restore point cannot be made, the update continues with a warning (`snapshot_failed` text, same as the user guide), and snapshots are off on disks under 40 GB.

## What the Settings > Updates page (the build team's UI) should do
Show `snapshot_first` and `you_decide` above the Update button, `snapshot_failed` as a warning when the snapshot step fails (the update continues), and `snapshots_off_small_disk` on small disks. The install step itself is not in this package.

## Tests
`bash tests/test_update_notify.sh`: no updates, 1/2/3/12 updates in Arabic and 1/2 in English, repeat, a new set, language order, session bus, offline, missing tool, no install commands in the script, strings and unit files.

## VM test (before anyone calls this working)
Install in a VM, wait for the timer (or `systemctl --user start mslm-update-notify.service`), and check that a notification appears in Plasma, appears once, and that no package changed (`pacman -Qu` still lists them). Original, MIT.
