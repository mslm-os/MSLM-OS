# MSLM Store: plumbing and UI (prototype)

- `system/store/mslm-store`: backend, Python standard library only. Runs as the user (Flatpak `--user`, no root, no password prompt). Commands print one JSON line: `catalog`, `installed`, `search TEXT`, `install ID`, `remove ID`, `update`.
- `modules/store/`: the Store window (same look as the Welcome app: glass, no blue, Black or White from `mslm-theme`, AR/EN, fully offline code, no CDN). It calls `window.mslm.run('mslm-store', [...])` and reads `{code, stdout, stderr}`.
- Catalog: the installer's `installer/apps/flatpak-apps.json` must also be installed to `/usr/share/mslm/store/flatpak-apps.json` (or set `MSLM_STORE_CATALOG`). The catalog works offline; search, install and update need internet and show "No internet connection" otherwise.

## Bridge security (requirement for the project's side)
The local bridge (127.0.0.1:17878) must only serve our own windows, so that a web page in a browser cannot call it: (1) a random per-session token, handed to our windows at launch and required on every request (not guessable, not in a URL that is logged); (2) reject any request whose `Origin`/`Host` is not the bridge's own, and answer no CORS headers; (3) an allowlist of commands per window: the Store may only run `mslm-store` with `catalog|installed|search|install|remove|update`. This is not in this PR; the bridge is not in this repo.
Defence in depth in `mslm-store` itself: `install` accepts only ids from the curated catalog or from the last `search` shown to the user (cached in `~/.cache/mslm/store-search.json`), so even a hijacked call cannot install an arbitrary app.

## First run
`install`, `search` and `update` first run `flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo` (URL checked: HTTP 200). No-op when the remote exists.

Safety: app ids must look like a reverse-DNS id (no spaces, no leading dash, so no option injection), the remote is fixed to `flathub`, commands run without a shell.

Tested here with a fake `flatpak` (catalog with installed state, search, install, remove, update, bad ids refused, offline error mapped) and screenshots of the UI in Chrome (Black AR, White EN with search results). NOT tested with a real Flatpak or inside the MSLM shell (`window.mslm`). The window must be allowed to run only `mslm-store` for this to work; the project's side owns that bridge. Original, CC0.
