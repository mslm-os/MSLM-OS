# MSLM OS Calamares branding

Two ready branding folders: `mslm` (Black look) and `mslm-white` (White look). Install one to `/usr/share/calamares/branding/<name>/` and set `branding: <name>` in `/etc/calamares/settings.conf`.

What it sets:
- Sidebar: glass 55% fill, white 18% border, 18 px radius, light label (readable on both looks), no blue. The selected step is a solid light (Black look) or dark (White look) bar with the opposite text colour.
- Final MSLM logo in the sidebar, window icon and welcome page (`logo.png` 128 px, `icon.png` 256 px, `welcome.png`, `logo.svg`).
- Slideshow `show.qml`: one calm slide with the logo.

Limits: Calamares draws the step list itself with a flat colour (`sidebarBackground`), so the 55% value is already mixed over the window colour there. The rounded border and real 55% alpha come from `stylesheet.qss` on the sidebar widget. Real blur is not available in Calamares. Not tested on a real Calamares build (not installed where this was prepared); object names follow Calamares 3.3. Project URLs in `branding.desc` are placeholders.
