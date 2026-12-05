# Settings API client (JavaScript)

`mslm-settings-client.js` is the small library the Settings window uses to talk to `mslm-setting` (PR #33) through the bridge: `window.mslm.run('mslm-setting', args)`. Original, CC0, no dependencies, no network.

```js
const api = MslmSettings.create(window.mslm);
const rows = await api.list();        // all settings, with page, labels (AR/EN), type, status, range, choices
const v = await api.get('sound.volume');   // typed value (number, boolean, string); null for coming-later
await api.set('sound.volume', 70);    // true, or an Error with the tool's message
```

- `get` returns `null` when no value is available (a coming-later row, or the system could not read it). The UI must show the row as unavailable and must not guess a value.
- `set` sends `--` before the value (`mslm-setting set <id> -- <value>`), so a negative number is never read as an option. This needs the matching change in `mslm-setting` (PR #33, optional `--`, 24 tests pass).
- Sends only `list`, `get` and `set`, so the bridge can allow exactly those three for this window. `--dry-run` is never sent.
- Rows with `status: 'coming-later'` are read-only: `set` refuses them without calling the bridge; the UI should disable them.
- Setting ids are checked (`page.name` shape) and values may not contain line breaks. The real validation (type, range, choices) stays in `mslm-setting`; its message comes back as the Error message.
- The bridge itself belongs to the build team's side. It must also require the per-session token and allow this window only the three commands (see `system/store/README.md` in PR #27).

Test: `node test_client.js` (fake bridge, 14 checks, passes). NOT TESTED against the real bridge or in the MSLM window.
