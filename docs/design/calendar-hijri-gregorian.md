# Calendar: Hijri plus Gregorian, with occasions and personal reminders (design note, draft)

Status: DRAFT design note. Nothing here is built or tested.

This note replaces the earlier proposals for a Hijri date display, a calendar app, an occasions layer and reminders (the line "Calendar: Gregorian, Hijri shown next to it" in `settings/SETTINGS.md`, plus the prayer and adhkar reminders in the Settings plan). Those are replaced by this note. Do not build them separately.

## What it does
A small calendar window showing the Gregorian month with the Hijri date on every day, both visible together. On top of it, the occasions a Muslim actually tracks, and the user's own reminders for lessons and study times. Works fully offline, no account, no sync.

## How it fits the existing parts
- It is a normal MSLM web module (`modules/calendar/`, same structure as `modules/prayer` and `modules/store`: `manifest.json`, `index.html`, `assets/`), with the same glass look, Black/White themes and Arabic/English.
- Reminders reuse what the adhan service already does: a small background program that shows `notify-send` notices even when the app is closed (`system/adhan/`). A reminder service can follow the same pattern (Python standard library, user systemd service).
- Prayer times show in the calendar from `modules/prayer/assets/prayer.js`, which already knows the user's city and calculation method. It has no Hijri date rule today, so a shared Hijri date function helps both (and would allow the Ramadan rule for the Makkah method).
- KDE PIM / Akonadi is deliberately not in the ISO (too heavy for 4 GB), so this does not use KOrganizer or Kalendar.
- Week start (Saturday) and Arabic-Indic digits come from the existing Settings items.

## Hijri date and occasions
1. Computed Hijri date (Umm al-Qura table or an astronomical calculation) in plain JavaScript, plus a Python copy for the service, tested against each other, with a +/- 1 day manual correction because moon sighting differs by country.
2. Known limit, accepted: the computed date can be off by a day from the locally sighted date. The UI says so once, gently, next to the date (for example "قد يختلف يوماً حسب رؤية الهلال"), and never pretends certainty on occasion nights. The caveat applies to Hijri occasion dates only, never to the user's own reminder times, which fire exactly when set.
3. Occasions: Ramadan start, the last ten nights, Eid al-Fitr, Dhul-Hijjah days, Arafa, Eid al-Adha, Hijri new year, Ashura. Each is a small card: name, Hijri date, one line about it, and a link to the related module where one exists (adhkar for Arafa, for example).
4. Excluded per scar's decision on the occasion-themes mapping (2026-12-04): no Mawlid, no 15 Sha'ban, no Isra/Mi'raj. Adding an occasion later is a content decision, not a code change.
5. Themes (item 25): an occasion may suggest the matching theme as a draft prompt ("اقتراح: ثيم رمضان؟"), never auto-applied. The dropped occasions get no theme and no card.

## Personal reminders
1. Adding a reminder is one screen: title, date, time, optional repeat (daily, weekly, none). Gregorian date entry, since personal schedules anchor to the civil calendar; the Hijri date shows beside it automatically.
2. Delivery is a normal system notification at the set time, the same plumbing as the adhkar alerts. Quiet hours and focus sessions still apply, and a study-time reminder can offer to start a student focus session instead of only notifying.
3. Stored in `~/.local/share/mslm/reminders.json`, exported and imported as one file so they can move to another PC. Deleting is one tap, no confirmation maze.
4. Reminders appear in the calendar view next to occasions, visually distinct, so a lesson never looks like an occasion card.

## What has to change
1. The Hijri date function and its tests (see above).
2. A user service `mslm-reminders` that reads the file and fires notifications. It must survive suspend and resume and must not fire missed old reminders in a burst.
3. The bridge must allow the module to call the reminder helper. Today each window may only run its own whitelisted helper (see the bridge note in `system/store/README.md`).
4. Settings rows: calendar default, Hijri correction, reminder sound on/off. Strings in i18n.
5. Optional later: one-click import of an `.ics` file for school timetables.

## Risks
- A wrong Hijri date is a visible religious error: label the method used and offer the correction.
- Missed reminders if the service is not running or the machine is asleep. Say so plainly in the UI.
- Reminder data is personal (study times). Keep it local, never sent anywhere.
- Time zone and daylight saving changes can shift repeating reminders.

## Open questions

Answered from the repo:
- Where should the reminders module live? There is no reminders module today. The two nearest pieces are `system/adhan/` (the user-service pattern that already shows notifications when the app is closed) and `modules/prayer` (which holds city and calculation method). The cleanest fit is reminders inside this calendar module with a service modelled on `system/adhan`, rather than a seventh module; it keeps one date engine and one bridge helper. The final call is scar's.

Left for scar:
- The final occasions list (the list above is the starting proposal, minus his three drops).
- Which calculation method is the default (Umm al-Qura vs Egyptian authority vs local sighting).
- Whether personal reminders live in this calendar module or as their own small module.
- Whether people want recurring "study blocks" or only one-off reminders.

Still unknown:
- Whether the notification should include a sound, and which existing MSLM sound.
- Calendar as its own app or a page inside the Prayer module.
