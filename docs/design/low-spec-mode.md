# Low-spec mode (design note, draft)

Status: DRAFT design note. Nothing here is built or tested.

## What it does
One switch in Settings > Appearance, "وضع الأجهزة الضعيفة" (low-spec mode), for old or small machines (4 GB RAM, slow disk, weak GPU). It is a preset, not a new subsystem: animations off, glass blur off, and the light-profile config applied. Off: the normal MSLM look returns. Reversible in one click, no reinstall.

## How it fits the existing parts
- `system/light-profile/` already holds the static 4 GB defaults (zram, earlyoom, Baloo indexing off, no Akonadi, cups/bluetooth/ModemManager on demand). Those stay on for everyone; this mode applies that config on top.
- `system/settings/mslm-setting` already has `appearance.animation_factor` (kdeglobals `AnimationDurationFactor`) and `appearance.blur` (kwinrc `Plugins/blurEnabled`, with `KWIN_RELOAD`), so the preset needs no new KDE keys.
- `settings/SETTINGS.md` plans "Animations: full, reduced, off" and "Glass blur: off, low, normal". The switch sits above them and shows their current values.
- `system/welcome-back/` (the blurred-screenshot overlay at login) is skipped in this mode.

## What has to change
1. New setting id `performance.low_spec` (bool) in `~/.config/mslm/settings.json`; `mslm-setting set performance.low_spec on` applies the preset and remembers the previous values so "off" restores them.
2. Preset on: `appearance.animation_factor=0`, `appearance.blur=off`, welcome-back off, no live blur previews in Settings.
3. The preset applies once per flip. A user who changes an individual setting afterwards keeps that choice; the mode does not watch and override.
4. It never changes the colour theme, the fonts, or anything the user set by hand.
5. A Settings row plus a short Arabic/English explanation (i18n ids in `i18n/strings/settings.ar.json`).
6. Offered, never forced: on a machine with 4 GB RAM or less the Welcome app may suggest it once. Auto-enabling without asking is out.
7. Measurement before claims: no "faster" wording on the page until a real measurement on a 4 GB machine exists. All testing so far is VMs. Until then the page says what it turns off, not how fast it gets.
8. The 2 GB lite edition is a separate, later build decision. Low-spec mode is for the main edition on modest hardware, and the two must not be conflated in UI text.

## What the user notices
Windows open and close instantly, the glass look becomes plain flat panels, no startup overlay. Colours, theme and layout stay the same.

## Risks
- The glass look is part of the brand. Turning it off must still look clean, not broken: check both themes (Black, White).
- Restoring the previous values must not lose a choice the user made while the mode was on.
- The KDE keys are NOT TESTED in a real Plasma 6 session (see `system/settings/README.md`), and the speed gain is unmeasured.
- A wrong auto-suggestion would annoy users on good hardware, so suggest only, never switch on silently.

## Entry point: "Why is my computer slow?"
The switch gets a plain-language front door. A "جهازي بطيء، ليه؟" page, in Help and linked from Settings, that:
1. Checks instead of lecturing: current RAM use and swap pressure, free disk space, startup app count, and whether the indexer or animations are on. Each check is one line of plain Arabic: what it found and whether it matters right now. Which counters can be read without root is unverified, so the page shows only what it can actually read.
2. Ends at the switch: when the findings point at modest hardware (4 GB RAM or less, constant swap pressure), it offers the low-spec switch right there with one line on what it turns off. When the findings point elsewhere (disk nearly full, too many startup apps), it says that instead and links the right Settings page. The switch is never applied from the diagnostic without the user pressing it.
3. Never shames: no scores, no red numbers, no "your PC is old". Findings and one suggested action, nothing more.

## Open questions

Answered from the repo:
- Does the compositor toggle need a session restart? For the blur half, no. `mslm-setting` writes `kwinrc` and then runs `qdbus6 org.kde.KWin /KWin reconfigure` (`KWIN_RELOAD` in `system/settings/mslm-setting`), which applies without a logout. The animation half is a kdeglobals key with no reload command on its entry today, so it either needs the same reconfigure added there or it waits for the next session. Neither path has been checked on a real Plasma 6 session, so the page should only say "applies at once" after that check.

Left for scar:
- Is the Welcome suggestion in v1 or deferred?
- Does the diagnostic live in Help, in Settings, or both (one shared page either way)?
- Whether to offer a "reduced" middle step, or keep one on/off switch.
- Which optional services beyond blur and animations should be held back (for example the Store update check).

Still unknown:
- Real RAM and boot-time numbers with and without the mode (light-profile says to measure on the first ISO).
- Whether blur can be turned off cleanly on very old GPUs using software rendering.
