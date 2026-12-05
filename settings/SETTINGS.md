# MSLM OS Settings: planned content

A starting list, so the Settings app can offer many options while staying simple. Items marked [helper] need a small root helper like `mslm-locale` (polkit, whitelisted values). Items marked [KDE] already exist in KDE System Settings and only need a nicer page or a shortcut. Items marked [web] are plain pages in the shared mslm-app window.

## 1. Language and region
- System language [helper] (done: set-language)
- Time zone [helper] (done: set-timezone)
- Country and formats: date, time, numbers, currency [helper] (done: set-country)
- Calendar: Gregorian, Hijri shown next to it [web]
- First day of the week (Saturday for Egypt and the Gulf) [KDE]
- 12 or 24 hour clock [KDE]
- Keyboard layouts and the Arabic/English switch key [KDE]
- Arabic numerals: Western (123) or Eastern (١٢٣) [KDE]

## 2. Appearance
- Theme: Green and gold (default), Violet, others optional [web]
- Light or dark [KDE]
- Accent colour (green or gold only, no blue) [web]
- Glass blur strength: off, low, normal. Off helps small RAM [KDE]
- Animations: full, reduced, off [KDE]
- Wallpaper picker with the two MSLM wallpapers [KDE]
- Font size and Arabic font choice [KDE]
- Icon size, taskbar position and size [KDE]
- Window buttons side (left or right) [KDE]
- Window tiling: a short card that explains Meta+T and Shift-drag [KDE, docs only]. Default keys NOT checked in a real Plasma session

## 3. Sound
- System sounds on or off
- Startup sound on or off (default off on laptops)
- Sound theme: MSLM (default), None
- System sound volume (separate slider)
- Per event on or off: notification, message, error, reminder, screenshot, trash, device plug
- Output device, input device, per-app volume [KDE]
- Volume limit (for example max 80 percent) [KDE]
- Test button next to each sound

## 4. Prayer and Islamic modules
- Calculation method (Egyptian General Authority, Umm al-Qura, MWL, ISNA, Karachi) [web]
- Asr method: Shafi or Hanafi [web]
- Manual time adjustments per prayer (minutes) [web]
- City and country (follows the Welcome choice) [web]
- Adhan: which prayers, which sound, volume, Fajr different [web]
- Reminder minutes before each prayer [web]
- Quiet time after the adhan (Do not disturb for 10 minutes) [web]
- Show next prayer on the desktop panel [web]
- Qibla: show the Kaaba distance in km or miles [web]
- Quran: font size, translation on or off, last read position [web]
- Adhkar: counter vibration/sound, daily reminders for morning and evening [web]

## 5. Display
- Resolution and scale [KDE]
- Night light (warm colours at night) [KDE]
- Night light schedule: automatic, or Maghrib to Fajr from the prayer city [KDE + web]. The kwinrc mode key is UNKNOWN, check in a real session
- Brightness, auto brightness [KDE]
- Multiple screens [KDE]
- Screen rotation [KDE]

## 6. Power and battery
- Power profile: balanced, power saver, performance [helper]
- Screen off and sleep time [KDE]
- Lid close action [KDE]
- Battery charge limit (80 percent) on supported laptops [helper]
- Low battery warning level [KDE]
- Show battery percentage in the panel [KDE]. Widget key UNKNOWN

## 7. Network and sharing
- Wi-Fi, Ethernet, hotspot [KDE]
- VPN [KDE]
- Proxy [KDE]
- Bluetooth [KDE]
- Network drives: shortcut to smb:// in Dolphin [KDE]
- Computer name [helper]
- Firewall on or off, with a clear message [helper]

## 8. Notifications and focus
- Do not disturb with a schedule (including prayer times) [KDE]
- Per-app notifications [KDE]
- Notification position and time on screen [KDE]

## 9. Apps and storage
- Default apps: browser, mail, files, media [KDE]
- App store: Flatpak updates, auto-update on or off [helper]
- Installed apps with a size and remove button [web + flatpak]
- Startup apps [KDE]
- Disk usage and a clean-up button [web]

## 10. Privacy and security
- Screen lock time and lock on sleep [KDE]
- Password change [helper]
- Disk encryption status (read only) [helper]
- App permissions (Flatseal-style, for Flatpak) [web]
- Clear recent files [KDE]
- Location: off by default. Prayer times use the chosen city, never GPS [web]

## 11. Input and accessibility
- Mouse and touchpad speed, tap to click, natural scroll [KDE]
- Keyboard repeat delay and rate [KDE]
- Shortcuts [KDE]
- Large text, high contrast, reduce motion [KDE]
- Screen reader and magnifier [KDE]
- On-screen keyboard [KDE]

## 12. Users and system
- Users: add, remove, avatar [helper]
- Automatic login on or off [helper]
- Date and time: automatic from the network or manual [helper]
- System updates (pacman through a helper, with a clear Arabic summary) [helper]
- About: MSLM version, based on Arch Linux and KDE Plasma, hardware summary, credits and licences [web]
- Backup and restore of MSLM settings to a file [web]
- Reset Welcome (show first boot again) [web]
- Windows dual-boot clock fix [helper] (system/dualboot-clock, draft PR #60). Not wired to anything. Show it only when another OS is detected; that detection is not built

## 13. Printers and sharing (KNOWN GAPS vs Zorin OS 18, PLANNED, not built)

Zorin OS 18 settings has these pages. MSLM OS has nothing for them yet, not even a stub page. Everything in this section is PLANNED, not built, and nothing here works today.

- Printers: add and manage printers through CUPS [KDE + helper]. KNOWN GAP, PLANNED, not built. cups and print-manager are in the base package list (draft PR #57), but no MSLM OS settings page manages printers yet. First settings page worth building, and only after an ISO boots.
- Sharing: screen sharing, media sharing and file sharing [KDE + helper]. KNOWN GAP, PLANNED, not built. Remote desktop or RDP only if it is off by default and the page shows a clear on or off state. Build after printers.

## Suggested order
1. Language and region, Sound, Prayer and Islamic modules (small, mostly web pages in the shared window).
2. Appearance, Power, Notifications (mostly KDE pages with MSLM colours).
3. The rest as shortcuts to KDE System Settings with Arabic names.

Keep the first page short: show 6 big cards (Language, Appearance, Sound, Prayer, Network, About) and put the long list under "More settings", so a new user is not overwhelmed.
