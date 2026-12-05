# Arabic strings per module

Source: the reviewed 883-row file (English, Arabic, correction). Each file is `{id: {en, ar, page}}` where `ar` is the final text (my correction when there was one, else the original). Ids are the review ids (S1..S358 Settings, W1/W2 Welcome back, numbers for the rest), so any row can be traced back.

| File | Module |
|---|---|
| settings.ar.json | Settings UI (358) |
| installer.ar.json | Installer pages (account, apps, disk, finish, summary, language, region, keyboard, install, welcome page) |
| welcome.ar.json | Welcome app |
| update.ar.json, store.ar.json | System Update and App Store pages (both marked coming later) |
| tray.ar.json | Tray, volume, network, power panels |
| login.ar.json | Login and lock screens |
| files.ar.json, notifications.ar.json, menus.ar.json | Files, notifications, menus/search/cursors |
| boot.ar.json | Boot text. GRUB stays English (stock GRUB cannot shape Arabic); only splash/progress/handoff use Arabic |
| welcome-back.ar.json | Welcome back overlay. `{name}`/`{username}` placeholders are kept in English letters so the code can fill them |

`python3 check_strings.py strings/*.ar.json` checks valid JSON, unique ids, no empty Arabic and identical placeholders. It passes.

## Status
- 98 corrections from my first pass are applied. Rows I marked doubtful (30) are still doubtful and need a native read (see mslm-arabic-doubtful-rows.md in the earlier report).
- Each module still needs a loader that reads its file. Not done here, except Welcome back, which has its own `phrases.json`.
- Calamares has its own translation system (`lang/calamares_ar.ts` is keyed by Calamares' English source strings). These JSON files cannot replace it. They cover our custom installer pages and the branding slideshow text only.
- NOT TESTED in any UI.
