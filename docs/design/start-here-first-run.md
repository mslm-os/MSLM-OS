# First-run setup and the "Start here" page with a short intro video (design note, draft)

Status: DRAFT design note. Nothing here is built or tested.

Mockups: three Aspen design sets cover this note, the first-run setup screens, the Start here page, and the intro video storyboard (2026-12-04, English and Arabic RTL, marked Planned). They are held outside this repo for now and scar has them directly; `mockups/README.md` records which mockup belongs to this note.

This note covers the earlier first-boot, welcome and intro-video proposals. Those are replaced by this note. Do not build them separately. The existing Welcome app is the base to extend, not a second app.

## What it does
After the installer, first boot runs a short setup (language, region, prayer city, theme, a few optional offers) and then lands on a "ابدأ من هنا" (Start here) page with a short intro video and the first useful steps. The page can be reopened from the menu, and Reset Welcome runs the same flow again safely.

## How it fits the existing parts
- Installer flow decisions (settled): language, region, keyboard, choose apps, white/black mode, modelled on Zorin. Country, timezone and system language are the user's pick; about 14 locales bundled, the rest downloadable. the Aspen installer mockup shows the Calamares steps (Welcome, Disk, User, Summary, Install).
- `modules/welcome` is already the first-boot welcome with a theme picker, a get-started list and credits, and it already sets country and prayer location through `mslm-setting` (`prayer.lat`/`prayer.lng` for the adhan service). Start here is this module with a video block and a clearer step list.
- A "Reset Welcome" entry is planned in `settings/SETTINGS.md` (section 12), and `mslm-welcome-once` autostart runs the app once.
- `system/welcome-back/` is a different thing (a 3-second overlay at every login). It stays as it is.
- Playback: `mpv` and `qt6-multimedia-ffmpeg` are already in `iso/packages/packages.txt`, so no new player package is expected.
- Startup greeting decision: text only, "Welcome" / "مرحباً", no name, no voice.

## Proposed first-run behaviour (AR/EN, Arabic first)
1. Welcome screen: greeting text only, one "ابدأ" button. No questions before this screen.
2. Confirm language and region, pre-filled from the install choices; changing them writes through `mslm-setting` only.
3. City and country for prayer times, with the calculation method on the same screen (Egyptian authority preselected for Egypt). One line says this stays on the device and GPS is never used.
4. Theme choice: white or black. The other themes live in Settings, not here.
5. Optional offers, each a plain toggle, all default off: morning/evening adhkar reminders, developer tools group, adhan on/off with volume.
6. Done screen: what was saved, in plain Arabic, and a link to Help for new Linux users.

## Start here page with the video
1. The intro video front and centre. Aspen's intro storyboard is a plan only; the video is produced after approval, so the page ships with a placeholder slot, never a fake video. Playback choice is open: bundling on the ISO works offline but spends scarce size (ISO is about 1.99 GB of the 2 GiB release-asset cap); linking the website copy costs nothing in size but needs network, and anything on the site goes through scar before publishing.
2. The next steps under the video, in plain Arabic: explore your apps (opens the menu), set up prayer times (opens the Prayer module or returns to step 3 if skipped), learn the system (opens Help).
3. A quiet exit: "ابدأ الاستخدام" closes first run for good. The page stays reachable from the Welcome app and from Reset Welcome, so closing is never a loss.
4. The video is skippable, muted by default with subtitles if it has narration, and never autoplays on later boots.

## Behaviour rules
- Every write goes through mslm-setting's verified keys; the page never edits config files itself.
- Skippable at any point; skipped steps keep the install-time or default values.
- Idempotent: closing halfway and reopening resumes, never doubles effects. Reset Welcome runs the same flow again safely.
- Nothing religious is decided here beyond defaults already settled; wording of religious options follows scar's direction.

## What has to change
1. A video file under `/usr/share/mslm/start-here/` if bundled (Arabic voice with Arabic and English subtitles as separate text tracks), kept to a few MB, H.264/AAC or VP9/Opus.
2. Welcome module: a video block, the step list and a "show again" menu entry, plus i18n strings.
3. The setup steps above, added to the same module rather than a second app.
4. Skip the page in the live session (same check as welcome-back: `/run/archiso`) so it only shows after install.
5. Any feature shown in the video that is not yet built is marked "Planned" on screen.

## Risks
- The video must not promise things that do not work yet. Check every claim against the ISO before release.
- The voice is synthetic in the current draft. Pronunciation of Arabic and religious terms needs a native listener before release.
- Video licence and credits: the file and any music must be GPL or CC compatible and listed in `modules/CREDITS.md`.
- A two-minute video on a slow machine may stutter; the page must still work if it does not play.
- Showing the page on every boot would annoy users: show once, then only from the menu.

## Open questions

Answered from the repo:
- Does Start here duplicate the get-started list from PR #18? Yes, the list already exists inside `modules/welcome` (it builds its cards in the page's own script). So Start here is that same screen with the video block on top, not a second screen and not a second list; the existing cards become the step list.

Left for scar:
- The video target: the Start here mockup shows a 1 min 52 s video with Arabic narration and four cards (language and keyboard, themes, prayer times, focus mode); the storyboard says about 52 seconds, eight frames, on-screen Arabic and English, no voice. Which one is the target, and whether the page carries three steps or four cards, is his call.
- Intro video: bundled on the ISO (offline, costs size) or linked from the site (needs network, publishing through scar), and the final cut.
- Which of the optional offers (adhkar alerts, developer tools) belong in v1's first run.
- Does the adhan toggle live in first run, or only in Settings?
- Does Start here replace the current Welcome get-started screen or sit alongside it (the repo answer above says fold it in; his call).

Still unknown:
- Whether the shell's web view plays H.264 without extra packages (patent-encumbered codecs on Arch). Test on a built ISO.
- Whether subtitles are burned in or separate files.
