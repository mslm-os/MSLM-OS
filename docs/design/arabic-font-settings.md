# Arabic font settings (design note, draft)

Status: DRAFT design note. Nothing here is built or tested.

Mockup: the Aspen Arabic text settings page (2026-12-04, English and Arabic RTL, marked Planned): size steps from Small to Largest, three font styles, and a live preview. The mockups are held outside this repo for now and scar has them directly; `mockups/README.md` records which mockup belongs to this note.

## What it does
One Settings page with two controls: text size and Arabic font family, and a live preview of a real Arabic sentence plus one English line that changes as either control moves. No apply-and-guess. "Apply" changes the system; "Reset" goes back to defaults.

## How it fits the existing parts
- `settings/SETTINGS.md` already plans "Font size and Arabic font choice [KDE]" under Appearance. This note is the design for that line.
- Fonts in the ISO today (`iso/packages/packages.txt`): `noto-fonts` (which carries Noto Sans Arabic) and `noto-fonts-emoji`; Scheherazade New sits in `optional-settings-extras.txt`. `ttf-amiri` is in no package list (`iso/packages/README.md`).
- `system/settings/mslm-setting` writes KDE keys with `kwriteconfig6`, the same route can set the general font and fixed font.
- The Quran module (`modules/quran`) plans its own font size and keeps it: reading text has different needs, and its text font is not changed by this page. The page says so in one line.

## What has to change
1. New setting ids, for example `appearance.font_scale` (percent, range limited) and `appearance.font_arabic` (a choice from a short fixed list), written through `mslm-setting` with the same validation as the existing ids.
2. A short list of allowed fonts, each shown by name in its own glyphs, containing only fonts that actually ship. Noto Sans Arabic is the default and first option. Adding a downloadable font later is a separate decision with size and licence review per font.
3. Settings UI: size steps (small, default, large, extra large) or a slider, the font list, and a preview box that updates in the page with CSS only, no system change until Apply.
4. Apply: set the kdeglobals font entries and the Plasma font DPI if size is scaled, system-wide, so every app follows and not only MSLM apps.
5. i18n strings for the page.

## Risks
- Large sizes break layouts in MSLM's own pages (Welcome, Store, Settings). Needs a limit and a check at the maximum.
- A font that lacks some Arabic letters or diacritics shows empty boxes. Test with a full Arabic sample and with Quran text.
- A web-page preview can differ from how Plasma draws the same font (hinting, smoothing).
- On a small screen a scaled system can hide buttons, so Reset must always stay reachable.

## Open questions

Answered from the repo:
- Which fonts ship today: Noto Sans Arabic (inside `noto-fonts`) and Scheherazade New (extra). Amiri and Cairo are not packaged. The mockup shows three styles, Naskh, Modern sans and Kufi: Modern sans maps to Noto Sans Arabic, but Naskh and Kufi need a family that is not in the ISO yet.
- Does a live apply need a session restart: KDE font keys are written to kdeglobals and KWin's live reload only covers kwinrc keys, so apps already running read the new font at their next start. The page should say so plainly. Not checked in a real Plasma 6 session.

Left for scar:
- Which Arabic fonts ship beyond Noto Sans Arabic (Amiri and Cairo are the usual candidates, both OFL, inclusion unverified), and whether the three styles in the mockup are the intended list.
- Whether the size control also scales the panel and title bars or only app text.
- Whether the Latin font changes too, or Arabic only.

Still unknown:
- The exact Plasma 6 keys for an Arabic-only font choice (KDE has one general font setting; a per-script choice may need fontconfig rules).
- Whether Flatpak apps follow the choice.
