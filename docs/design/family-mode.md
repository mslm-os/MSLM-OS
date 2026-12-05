# Family mode with a child account (design note, structure only)

Status: DRAFT design note, STRUCTURE ONLY. Child-safety defaults and what a child account can reach need scar's view first, so this note specifies no behaviour. It lists the shape of the feature and the questions, all open.

## Why structure only
Getting child safety wrong in either direction is bad: too loose and it protects nothing, too tight and the parent fights the machine every day. Defaults and reach are product decisions with a duty-of-care angle, so they start as questions for scar, not proposals.

## The shape
1. Account types: the existing user system gains a child type next to normal users. The Settings plan already has Users (add, remove, avatar) in section 12. A child account is a standard Linux account with restrictions layered on top, not a separate OS and not a separate edition.
2. Parent controls page: a Settings page reachable only behind the admin password, where the parent manages the child account.
3. The levers a parent could have (a menu, none decided): allowed apps and modules; web filtering level; time limits per day or by schedule; store installs blocked or approval-required; whether the Islamic modules stay available regardless of other limits.
4. What the child sees: a normal MSLM OS desktop inside those limits, with no messaging about being watched beyond what the parent chooses to say.
5. Privacy stance: no reporting of the child's activity to anyone but the parent on that machine, and nothing leaves the device. Whether the parent gets any activity report at all is one of the open questions.

## How it would fit the existing parts
- Users and the admin-password rule already exist in the Settings plan (section 12), so the account type and the parent page hang off what is already planned rather than a new subsystem.
- Restricting apps can lean on the existing module and desktop-entry structure rather than a separate shell.
- Time limits would need a small user service, the same pattern as the reminder and adhan services.
- Nothing in the current repo implements any of this; the shape above is the smallest one that fits the existing pieces.

## Risks
- A restriction that is easy for a child to undo is worse than none, because the parent believes it works. Say plainly in the UI what is enforced and what is only a setting.
- A restriction that locks the parent out of their own machine is worse still. The admin password and a recovery route matter more than the levers.
- Age tiers multiply the test surface. One child type is easier to keep honest.
- Any filtering that depends on a network service changes the privacy story of the whole OS.

## Open questions for scar (all of them)
- Which levers exist in v1 (the list above is a menu, not a plan).
- Child-safety defaults when a child account is created: everything restricted until allowed, or everything open until restricted.
- What a child account can reach by default: the Store, the browser, system settings.
- Whether the Islamic modules are exempt from app restrictions.
- Web filtering: built by us, or delegated to a DNS-level service, which is a network and privacy decision of its own.
- Time limits: hard cut-off, warning then cut-off, or advisory only.
- Whether the parent gets an activity report, and what is in it.
- Age tiers: one child type, or young and older child.
- Whether family mode is v1 at all, or a later item.
