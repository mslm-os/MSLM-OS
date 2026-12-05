# Quick notes and simple study tasks (design note, draft)

Status: DRAFT design note. Nothing here is built or tested.

## What it does
One tap opens a small note window: type, close, it is saved. Beside it, simple study tasks: one line each, an optional checkbox, an optional subject typed by the user. No account, no folders, no setup.

## How it fits the existing parts
- There is no notes or tasks module today; `modules/` holds prayer, quran, adhkar, qibla, welcome and store. A notes module would follow the same shape (`manifest.json`, `index.html`, `assets/`) and the shared window.
- Mohammed's note says the design icon set already carries a notes tile (`design/icons`, `mslm-notes.svg`), so the visual identity exists.
- Related but separate: personal reminders in the calendar note and student focus sessions in the focus note. This note covers the notes and tasks themselves, not scheduling or focus.
- Notes live in the home folder, so the USB backup note picks them up without any extra work.

## Proposed behaviour
1. Quick note: one tap from the desktop or panel opens a small note window. Type, close, saved. No title required, no folder picking, no account.
2. Study tasks: a task is one line with an optional checkbox and an optional link to a subject (free text, the same rule as student focus: typed, never a list). Checking it off is the whole interaction.
3. On the desktop: an optional widget showing open tasks and the latest note. Off by default, and the apps work without it.
4. Storage: plain local files in the home folder, one file per note, tasks in one file, human-readable (plain text or markdown), so nothing is locked in and any editor can open them.
5. Connections kept loose: a task may mention a reminder, but the reminder itself is created in the calendar. A task may name a subject that matches a focus session, but there is no automatic linking in v1.
6. Private and offline: nothing leaves the device, and deletion is real deletion (plus the normal trash).

## What has to change
1. A notes module with two tabs (notes, tasks) in the shared window, matching the glass look and both themes.
2. A save path in the home folder that the module is allowed to write. The bridge whitelist decides what a window may call, so this needs its own small helper (`mslm-notes`, Python standard library, JSON output) rather than direct file writes from the page.
3. i18n strings, and an entry in the menu.
4. Optional widget, if it lands in v1.
5. A link from the notes module to the calendar's reminder screen, one way only.

## Risks
- A note that is not saved because the window was closed too fast is the one failure users will not forgive. Save on every change, not on close.
- Two stores of the same text (a note and a task) drift apart. Keep them separate on purpose and say so.
- Anything that looks like sync will be expected to sync. Say plainly that notes stay on this machine.
- The widget must not cost a running process on a 4 GB machine.

## Open questions

Answered from the repo:
- Is there a notes or tasks module already? No. `modules/` has six modules and none of them stores user text, so this is new and needs its own helper for writing files, since modules call whitelisted helpers rather than the filesystem.

Left for scar:
- Notes and tasks as one module with two tabs, or two modules (the one-module-per-folder rule points at one module).
- Desktop widget in v1 or later.
- Whether a task can create a reminder in one step later, or stays separate.
