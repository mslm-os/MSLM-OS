# Open questions for scar

Status: DRAFT. One page, so every decision that is only yours can be answered in a couple of minutes. Each line has my recommendation and, in case you would rather not decide now, the default we would ship with. The reasoning is in the note named at the end of each group.

## System and look (`low-spec-mode.md`)
- **Does the low-spec switch get a first-run suggestion, and where does the slow-computer page live?** Recommend: one suggestion on machines with 4 GB RAM or less, and the diagnostic page in Help, linked from Settings. If you pick nothing: the switch stays in Settings only and the diagnostic lives in Help.
- **One on/off switch or a reduced middle step?** Recommend one switch. If nothing: one switch.
- **Which services does it hold back?** Recommend blur and animations only. If nothing: blur and animations only.

## Arabic text (`arabic-font-settings.md`)
- **Which Arabic fonts ship, and do the mockup's three styles stay?** Recommend Noto Sans Arabic plus Amiri, and keep three styles only if a Kufi family is added. If nothing: Noto Sans Arabic only, three styles dropped.
- **Does the size control scale panels and title bars, and does the Latin font change too?** Recommend panel text follows, icons do not, Latin font unchanged. If nothing: app text only, Arabic only.

## Calendar and reminders (`calendar-hijri-gregorian.md`)
- **The occasions list.** Recommend the eight in the note minus your three drops. If nothing: that list.
- **Default calculation method.** Recommend Egyptian authority, user-changeable. If nothing: Egyptian authority.
- **Where reminders live.** Recommend inside the calendar module, with an adhan-style user service. If nothing: calendar module.
- **Recurring study blocks and reminder sound.** Recommend one-off and weekly only, notifications silent by default. If nothing: that.

## First run and the video (`start-here-first-run.md`)
- **The video target.** Recommend the storyboard: about 52 seconds, eight frames, on-screen Arabic and English, no voice, and three steps rather than four cards. If nothing: that storyboard version.
- **Bundled on the ISO or linked from the site?** Recommend linked, so the ISO does not grow. If nothing: linked.
- **What belongs in v1's first run.** Recommend the adhkar offer only, and the adhan toggle in Settings only. If nothing: no optional offers, adhan in Settings.
- **Does Start here fold into the existing Welcome screen or sit alongside it?** Recommend fold in, one screen. If nothing: fold in.

## Updates and snapshots (`snapshot-rollback-updates.md`)
- **If the pre-update snapshot fails, hard stop or warn and continue?** Recommend warn and continue after one automatic prune-and-retry, because the user guide already promises updates are never blocked. If nothing: warn and continue.
- **Boot-menu rollback at all?** Recommend yes once updates ship, since a dead boot needs it. If nothing: in-system rollback only.
- **How many snapshots to keep, and where the rollback page lives.** Recommend five pre-update plus the timeline cleanup, as its own page in Settings. If nothing: five, own page.

## Backup (`usb-backup.md`)
- **What a backup includes, and how safe it is.** Recommend everything in home except cache and trash, plain files in v1, USB drives only. If nothing: that.

## Search (`quick-search.md`)
- **KRunner with an MSLM runner, or a custom window, and which shortcut?** Recommend KRunner plus one MSLM runner, keeping KRunner's existing shortcut. If nothing: plain KRunner, no MSLM runner.
- **File search in v1?** Recommend out of v1. If nothing: out.

## Notes and tasks (`quick-notes-study-tasks.md`)
- **One module or two, a desktop widget, and a task that creates a reminder?** Recommend one module with two tabs, no widget in v1, and a one-way link to the calendar. If nothing: that.

## Library (`offline-islamic-library.md`)
- **Which books ship, from which sources, and bundled or from the Store?** Recommend no books bundled in v1, reader plus user import, and anything bigger through the Store. If nothing: that.
- **Tafsir in the same reader, import formats, and who gets the library?** Recommend no tafsir for now, plain text import in v1, library for everyone. If nothing: that.

## Family mode (`family-mode.md`)
- **Is family mode in v1, and with which levers?** Recommend out of v1; if it must be in, app allow-list and Store approval only. If nothing: out of v1.
- **Child defaults and reach.** Recommend everything restricted until the parent allows it, no browser and no Store by default, Islamic modules always available, no web filtering of our own, advisory time limits with a warning, no activity report, one child type. If nothing: that.
