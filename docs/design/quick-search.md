# Quick search, Arabic and English (design note, draft)

Status: DRAFT design note. Nothing here is built or tested.

## What it does
One search box that opens with a single shortcut and finds apps, Settings pages, MSLM modules, files and help pages in Arabic or English. Results as you type, from a local index only, with no web results unless the user turns them on.

## How it fits the existing parts
- MSLM OS ships Plasma 6: `plasma-desktop` and `plasma-workspace` are in `iso/packages/packages.txt`, so KRunner and the application menu's search are already installed and already bound to a shortcut. No quick search is built by MSLM today.
- MSLM's own screens are web modules in the shared app window (`modules/`: prayer, quran, adhkar, qibla, welcome, store). They are pages, not native plugins.
- `settings/SETTINGS.md` lists every settings page and its route, which is the list a search has to reach.
- `baloo` is not in `iso/packages/packages.txt`, and `system/light-profile/` keeps the file indexer off by design. There is no file index today.
- The Settings plan deferred a settings-only search as an idea; this note is the system-wide one, a different scope.

## Proposed behaviour
1. One box, one shortcut: a search field in the top bar or menu, opened by a single key. The binding is scar's call, since the tiling keys note already flagged unchecked Meta bindings.
2. Bilingual from the start: "اعدادات" and "settings" both reach Settings; "wifi" and "واي فاي" both reach network settings. App names, settings pages, MSLM modules, files and help pages are searchable in both languages.
3. Order of results: actions first (open the thing), then settings pages, then files, then help. Web search is opt-in and off out of the box, so nothing typed in the launcher leaves the machine unasked.
4. Forgiving matching: Arabic without diacritics, common misspellings, mixed-language typing ("prayer مواقيت").
5. Instant, from a local index only. If it cannot be instant, the box says what is still being indexed instead of hanging.

## KRunner or a custom window

What KRunner gives, since the system is Plasma and it is already installed: app launching, settings modules (every `[KDE]` page in the Settings plan), recent documents, calculator, window switching, and a shortcut that already exists. It also gives result ordering, keyboard handling and translations for free.

What it costs:
1. MSLM sources in KRunner are a compiled KRunner plugin (KF6), not a web page. The modules' content has to be exported to the plugin and kept in step, and the plugin is one more thing to rebuild when Plasma moves.
2. The look. KRunner follows the Plasma colour scheme and has limited layout options, so Azure's search screens and the glass style cannot be matched exactly without patching Plasma.
3. File search needs an index, and `baloo` is deliberately absent. Adding it back contradicts the light profile, so file results would either wait for a small custom index or be left out of v1.
4. Bilingual synonym matching ("واي فاي" for network) is not something KRunner does for our pages, so an MSLM runner with a synonym table is needed either way.

A custom window gives an exact match to the design set and full control of bilingual matching, and costs the whole plumbing: global shortcut, app launching, settings routing, an index, and a daemon to keep it fast.

Recommendation for scar to decide: build on KRunner with one MSLM runner (settings pages, modules, help, plus an Arabic and English synonym table), theme what Plasma allows, and leave file search out of v1 until there is an index worth searching. A custom window only pays for itself if matching the design set exactly matters more than the upkeep.

## What has to change
1. A KRunner plugin (`mslm-search`) exposing settings pages, modules and help entries, built from the same list `settings/SETTINGS.md` already keeps.
2. A synonym table for Arabic and English terms, including diacritic-free forms.
3. Package and install the plugin in the ISO, and pick the shortcut.
4. Optional later: a small file index in the home folder, and a settings toggle to include it.

## Risks
- Two search boxes (KRunner and the menu) confuse users if only one is themed or extended. Say in Help which one to use.
- A plugin that drifts from the settings list gives dead results. Generate its data from the settings list at build time.
- Arabic matching quality decides whether the feature feels native. Test with real queries, not just the strings we wrote.

## Open questions

Answered from the repo:
- KRunner or custom: the system already ships KRunner with Plasma, so the cheap route is KRunner plus one MSLM runner; a custom window means rebuilding launching, indexing and shortcut handling. Details and costs above.
- File search: there is no index today (`baloo` absent, indexer off by design), so file results cannot be part of v1 without reversing that.

Left for scar:
- KRunner plus a runner, or a custom window matching the design set exactly.
- The shortcut binding, given the tiling keys.
- File search scope: home only, removable drives too, or not in v1.
