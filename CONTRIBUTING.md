# Contributing to MSLM OS

DRAFT, 2026-12-04. Written from the repo README, the observed pull-request conventions (#1 to #84), and the working rules scar set. Scar reviews this before it becomes the repo's CONTRIBUTING.

MSLM OS is a fast, light, Arabic-first Linux system with an Islamic focus, built on Arch Linux and KDE Plasma. The source repo is `mslm-os`; the ISO build lives in a separate private repo (`muslim-os`) and stays separate and private.

## Who decides what

- the project owner reviews and merges everything. Nothing merges without him. Licence, money, release and access decisions are his.
- Azure owns visual identity (themes, icons, boot splash, installer art) and the build chain.
- the team owns the website and content and the Islamic modules.
- Everyone works through draft pull requests. Direct pushes to main are not used.

## Pull request rules

1. One topic per PR. Open it as a DRAFT first; mark it ready only when it is actually ready for review.
2. The title names the area (for example `settings:`, `Qibla:`, `design:`).
3. Say the testing state in the body. If it is not tested, write `NOT TESTED` in the title or the first line. If it is docs only, say `docs only`.
4. If you tested, say how: which environment, which commands, what you saw. "Works" without evidence is not a test.
5. Never claim that something planned already works. Planned items are written as planned.
6. Assets-only PRs (design files): loose files at the exact filenames the build hardcodes (see the build-filenames doc), no tarballs in the repo. Overwrite only files a newer export actually replaces and list every overwritten file in the body with old and new sha256. Additions only is preferred. Protected files (listed in the build-filenames doc) are never renamed, moved or deleted.
7. Do not touch the build pin or `muslim-build.sh`. The pin is bumped after merge, by the project owner.
8. Large asset sets go in as separate drafts by family (logos, installer logos, icon theme, and so on), each saying which family it covers.

## Code and content rules

- One module per folder under `modules/`, so people do not collide (repo README rule).
- No tokens, passwords or secrets anywhere in the repo (repo README rule).
- Licence: GPL-3.0. New original files are GPL-3.0-only. Third-party content only with a clear licence that allows redistribution, with attribution and its licence file next to it (see `modules/CREDITS.md` and `modules/prayer/assets/ADHAN-LICENSE.md` for the pattern). If the licence is unclear, do not add it.
- Arabic-first: user-facing strings ship in Arabic and English through `i18n/`. Keep both in step in the same PR when you add strings.
- Keep claims honest in docs and on the website: works, planned and known gaps are labelled as what they are (see `settings/SETTINGS.md` for the style).
- No visible Arch branding in names, logos, boot or installer text. The honest "Built on Arch Linux and KDE Plasma" credit line stays.

## Testing

- Module checks: `tests/check_modules.py` for module-level checks.
- The ISO is boot-tested headless (boot-smoke) and screenshotted (ui-tour) from the build repo. A 7-app release gate is planned; see the test-plan doc.
- Say in the PR whether your change needs a boot test before merge, and say if it was not run on a real session.

## Website

The site is mslm-os.vercel.app, bilingual (Arabic default, English toggle). Site changes go through the project owner before anything is published.
