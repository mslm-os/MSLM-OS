# mslm-setting

One command the Settings UI calls: `mslm-setting list|get|set`. 30 settings are ready, 4 are listed as `coming-later` (disabled in the UI).

```
mslm-setting list --json
mslm-setting get power.profile
mslm-setting set privacy.lock_minutes 10
mslm-setting --dry-run set sound.volume 70     # prints the command, runs nothing
```

## How it stays safe
- Only ids in the registry work. Every value is checked (type, range, choices, time zone, host name, layout codes) before anything runs.
- Commands are argument lists with no shell, so a value cannot become a command.
- Settings that change the system (time zone, NTP, host name) go through `timedatectl` / `hostnamectl` and polkit asks for the password. This tool never uses sudo.
- Nothing needs root.
- MSLM's own settings (prayer.*) live in `~/.config/mslm/settings.json`. KDE settings go through `kwriteconfig6`/`kreadconfig6`.

## Ready settings
Language and region: system.timezone, language.keyboard_layouts. Appearance: appearance.animation_factor, appearance.blur, appearance.night_light, appearance.night_temperature. Sound: sound.volume, sound.mute. Display and power: display.brightness, power.profile. Privacy: privacy.autolock, privacy.lock_minutes, privacy.lock_on_resume. Network: network.wifi, network.airplane, system.hostname. System: system.ntp. Notifications: notifications.popup_ms. Input: input.repeat_delay, input.repeat_rate, input.numlock. Apps: apps.default_browser. Prayer: prayer.method, prayer.asr, prayer.adhan_enabled, prayer.adhan_volume, prayer.reminder_minutes, prayer.lat, prayer.lng (the city for the adhan service; the Welcome and Prayer pages write them), prayer.hijri_adjust.

Coming later: sound.theme, appearance.accent, display.resolution, input.touchpad_natural_scroll.

## Test status
- `tests/test_mslm_setting.sh`: 18 offline checks pass (validation, injection attempts, dry-run commands, coming-later refusal, MSLM own file round trip). It runs no KDE or system command.
- **NOT TESTED on a real Plasma 6 session.** The KDE config keys (kxkbrc, kwinrc, kscreenlockerrc, kcminputrc, plasmanotifyrc, kdeglobals) come from the usual Plasma 6 layout and still need a VM check that each one takes effect. Items to check first: night light keys, blur plugin key, keyboard layout reload (the `qdbus6 org.kde.keyboard /Layouts reconfigure` call is unconfirmed), `NumLock` values.
- Light or dark and colour schemes are not in this tool: the Settings UI calls `mslm-theme apply` (the project's side). Commands that need polkit (time zone, NTP, host name) wait up to 120 s for the password prompt.
- Needed packages: kconfig (kwriteconfig6), plasma-workspace, pipewire/wireplumber (wpctl), networkmanager, power-profiles-daemon, brightnessctl and power-profiles-daemon (both must be in the ISO list), xdg-utils.
- Not wired to the Settings UI yet. The UI should read `list --json` and disable rows whose status is `coming-later`.

## Dependencies
`brightnessctl` (display.brightness) is a dependency of this package. It is already in `iso/packages/packages.txt`. KDE settings need `kwriteconfig6`/`kreadconfig6` (Plasma). NOT TESTED on a real Plasma 6 session in a VM.
