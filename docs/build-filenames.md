# MSLM OS: filenames the build hardcodes

DRAFT, 2026-12-04. Docs only, nothing here changes the build.
Sources: muslim-os `muslim-build.sh` (current main), mslm-os `design/` tree, `design/README.txt`, and scar's path list of 2026-12-04. Items marked UNVERIFIED were not confirmed against the repos.

## How the build gets the design pack

- The ISO build lives in the private `muslim-os` repo. `muslim-build.sh` clones `mslm-os` at a pinned commit (`MSLM_COMMIT`, one pin for packages and modules) and reads the design pack from `mslm-os/design/`. Assets merged anywhere else do not reach the image.
- The pin and `muslim-build.sh` are scar's. Do not touch them in design PRs; the pin is bumped after merge, by scar.
- Gate check: the design pack is used only if ALL of these exist in the checkout. If any is missing, the build falls back to the older `mslm-brand.tar.xz` assets:
  - `design/plymouth/mslm-black/` (directory)
  - `design/icon-theme/MSLM/index.theme`
  - `design/installer-logos/installer-black-256.png`

## Logos

Path: `design/logo/png/`

Hardcoded name pattern (per scar):
- `logo-{black,white}-{32,64,128,256,512,1080,2160}.png`
- `welcome-{black,white}.png`

Verified to exist on main: `logo-black-256.png`, `welcome-white.png`, `welcome-black.png`.

Extra sizes also exist (added in PR #80, merged): 16, 24, 48 for black and white, and PNGs 16 through 512 for the other 10 themes. These extra sizes are additions, not part of the hardcoded set above.

Where the build uses them:
- `design/logo/png/welcome-white.png`: composed at build time onto a #222222 field as the Calamares sidebar image.
- `logo-black-256.png`: copied to `/usr/share/pixmaps/mslm.png` (from the brand pack; see note under Fallback below).

## Installer logos

Path: `design/installer-logos/`

Hardcoded name pattern (per scar): `installer-<theme>-{128,256,512}.png`, one set per colour theme. The 12 themes: black, white, green-gold, violet, burgundy, mono-ink, nile-night, rose-marble, desert-dusk, oasis-light, saffron-souk, midnight-plum.

- That pattern is 36 PNG files and all 36 exist on main (including `installer-white-512.png`). Four installer SVGs (`installer-{black,green-gold,violet,white}.svg`, PR #81, merged) sit next to them, so the directory has 36 PNGs + 4 SVGs.
- Per `design/README.txt`: transparent background; the black and white sets are the team's original files, unchanged; the other 10 reuse the final logo geometry with colours sampled from the rebuilt splashes.

Where the build uses them:
- Existence of `installer-black-256.png` is part of the design-pack gate (above).
- All `installer-*.png` are copied to `/usr/share/mslm/brand/installer-logos/`.
- `installer-black-256.png` becomes the Calamares `logo.png`; `installer-black-128.png` becomes the Calamares `icon.png`.

## Icon theme

Path: `design/icon-theme/MSLM/`

- `index.theme` plus `scalable/<category>/<name>.svg`.
- Categories: `apps`, `places`, `mimetypes`, `status`.
- Names: lowercase, dashed, named as the app requests them (for example `org.kde.dolphin.svg`, `system-file-manager.svg`).
- `index.theme` inherits `breeze,hicolor` so anything missing falls back to Breeze (per `design/README.txt`).
- The build copies the whole `MSLM` folder to `/usr/share/icons/MSLM` and writes `/usr/share/icons/default/index.theme` with `Inherits=MSLM`. The MSLM theme is installed but NOT the default icon theme yet; the default stays Breeze until the Breeze fallback is proven on a boot (note in `muslim-build.sh`).

Separate from the icon theme: the 21-icon black/white sets. The build does NOT read them. They live in `design/icons/black/` and `design/icons/white/` as a holding area only (PR #82, merged).

## Plymouth boot themes

Path: `design/plymouth/mslm-<theme>/`, 12 themes, `mslm-black` through `mslm-white` (same theme list as installer logos). Each holds a `.plymouth` file and a `.script` file; there is no `theme.txt`.

- The build copies every `design/plymouth/mslm-*` folder to `/usr/share/plymouth/themes/`.
- The default boot theme stays `mslm-black` (`plymouthd.conf` is written in the brand block).
- Per `design/README.txt`: each theme ships splash backgrounds at 1080p and 2160p (logo and text baked in, progress bar drawn by the script); 2160p is picked when screen height is over 1500.

## Wallpapers

- Today the build reads exactly two wallpaper files from the `muslim-os` repo ROOT: `mslm-wallpaper-greengold.jpg` and `mslm-wallpaper-violet.jpg`. The green-gold one is copied as the default `wallpaper.jpg`.
- New wallpapers are on hold until scar decides their location.
- The 12 theme wallpapers ship inside `mslm-themes.tar.xz` in muslim-os (per `design/README.txt`). Known defect logged 2026-12-04: nine of the ten 1280x720 theme wallpapers carry a hard vertical seam; they ship unchanged until the artist supplies new art. Do not rescale, recolour or recomposite them to hide it.

## Fallback brand pack (mslm-brand.tar.xz, muslim-os repo root)

Used when the design-pack gate fails. Paths inside the tarball that the build reads:
- `calamares-branding/mslm/`: `branding.desc`, `logo.png`, `icon.png`, `welcome.png`, `logo.svg`, `stylesheet.qss`
- `12-sddm/mslm-black/` (login theme), `12-plymouth/mslm-black/` (boot theme), `12-grub/mslm-black/` (GRUB theme)
- `05-brand/logo/` (including `05-brand/logo/png/logo-black-256.png` -> `/usr/share/pixmaps/mslm.png`), `05-brand/icons/hicolor/`, `12-topbar/`

`mslm-snapshot.tar.xz` (repo root) is the fallback for the app modules if the mslm-os clone fails.

## Protected files: do not rename, move or delete

Per scar (2026-12-04):
- `design/plymouth/mslm-black/`
- `design/icon-theme/MSLM/index.theme`
- `design/installer-logos/installer-black-256.png`
- `design/logo/png/logo-black-256.png` (kept; PR #84, which would have replaced it, was closed unmerged)

General rules from scar for design PRs: loose files at the exact names, no tarballs in the repo; overwrite only files a newer export actually replaces and list every overwrite in the PR body; additions-only is preferred.
