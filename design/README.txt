MSLM OS branding pack: icon theme, Plymouth boot themes, installer logos

icon-theme/MSLM
  Copy to /usr/share/icons/MSLM (or ~/.local/share/icons/MSLM), then Settings > Icons > MSLM.
  Partial set: browser, Dolphin, Settings, Kate/KWrite, Konsole, Calamares installer, Discover,
  Gwenview, Okular, System Monitor, Wine, start menu logo, folders, home. Everything else
  falls back to Breeze (Inherits=breeze,hicolor). Neutral dark tiles, same grey and white as
  the black/white logo. They do not change with the colour theme.
  Folder icons replace Breeze's blue folders.

plymouth/
  12 themes, one per colour theme: mslm-black ... mslm-white. Each has the splash background
  (1080p and 2160p, logo and text baked in, progress bar removed) and a script that draws the
  progress bar, a boot message and the disk password prompt. Picks 2160p when height > 1500.
  Install: sudo ./install.sh [theme]  (default black). It runs plymouth-set-default-theme -R,
  which rebuilds the initramfs. The initramfs needs the plymouth hook, and kernel cmdline "splash".

installer-logos/
  installer-<theme>-{128,256,512}.png for all 12 themes, transparent background.
  black and white are the team's original files, unchanged.
  The other 10 reuse the final logo geometry with colours sampled from the rebuilt splashes.

wallpapers and the theme pack (mslm-themes.tar.xz in the separate build repo)
  12 theme wallpapers ship inside mslm-themes.tar.xz, one per colour theme.
  green-gold and violet are the 1920x1080 originals; the other ten exist only at 1280x720.

Known art defect, logged 2026-12-04
  Nine of the 1280x720 theme wallpapers carry a hard vertical seam at 50.8% of the width
  (x=650 of 1280, about 13 units of brightness drop, running 435 of 720 rows):
  black, white, burgundy, midnight-plum, mono-ink, nile-night, oasis-light, rose-marble,
  saffron-souk. desert-dusk is 1280x720 and clean. The two 1920x1080 files do not have it.
  No 1920x1080 original exists for the nine, so they ship unchanged until the artist
  supplies new art. Do not rescale, recolour or recomposite them to hide the seam.
