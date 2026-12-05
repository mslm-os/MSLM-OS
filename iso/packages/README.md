# ISO package lists

Checklist for the project's build: start from archiso's releng list and use packages.txt as a checklist of what MSLM needs on top. (the build team adds btrfs-progs, snapper, snap-pac, zram-generator, earlyoom, brightnessctl, power-profiles-daemon, pciutils, usbutils, qt6-declarative, espeak-ng, spectacle and pipewire in his own list; they stay here so the list is complete.) One name per line. Every name was checked against archlinux.org (core/extra) on 2026-11-27; `check-packages.sh` repeats the check.

| File | What | Direct installed size* |
|---|---|---|
| packages.txt | everything in every install: base, KDE Plasma pieces, Files/Editor/Terminal/Firefox/mpv, sound/network/power, fonts, snapshots, light profile | about 1.68 GB (sum of the package's own sizes, dependencies NOT included) |
| optional-voice.txt | runtime for the optional Piper voice for names (onnxruntime and numpy) | about 114 MB |
| live-iso.txt | archiso tools, only for building the live ISO | about 6 MB |
| drivers-online.txt | NOT in the ISO. Installed after detection by `mslm-drivers` (mesa, nvidia-open, ...). Reference only | about 1.6 GB, online only |

\* Sum of each package's own installed size from the Arch package database. **Dependencies are not counted** (Plasma, Firefox and Qt pull many more), so the real installed size is larger. Measure it at build time (`pacman -Sp --print-format '%s' $(cat packages.txt)` or an archiso build) before telling anyone a size. No ISO has been built yet.

## Choices and why
- No `plasma-meta`/`plasma` group and no KDE PIM/Akonadi: fewer packages, lighter on 4 GB RAM (see system/light-profile).
- `sddm` is the login manager (Plasma 6.8 also ships `plasma-login-manager`; not chosen here, the project owner can switch).
- Photos, music, video editor, office, etc. are NOT in the ISO. The installer's Flatpak choices cover them (installer/apps/flatpak-apps.json).
- `nvidia-open` (and `broadcom-wl-dkms`, custom licence) are never automatic; see installer/drivers.
- `brightnessctl` and `power-profiles-daemon` are needed by `mslm-setting`.
- `snapper`, `snap-pac`: snapshots (system/snapshots). `grub-btrfs` is NOT used: the snapshot design adds no GRUB entries.
- Firmware: the full `linux-firmware` meta package is replaced by the split packages (amd, amdgpu, radeon, atheros, broadcom, cirrus, intel, mediatek, realtek, other, whence; about 323 MB). Left out on purpose: nvidia, qcom, marvell, mellanox, qlogic, ti, nfp, liquidio (server, phone and NVIDIA-GPU firmware; add `linux-firmware-nvidia`, 104 MB, if nouveau is wanted). `zram-generator`, `earlyoom`: light profile.

## Not available in the official repos (checked 2026-11-27)
- **calamares**: not in core/extra. the project's CI builds it from the AUR into a local repo (confirmed by the build team). It is not in packages.txt.
- `ttf-amiri` and a `hunspell-ar` package: not found. Arabic text uses Noto and Scheherazade New (extra). Arabic spell-check has no package yet.
- Old or renamed names to avoid: `libva-mesa-driver` (gone), `p7zip` (now `7zip`), `systemd-zram-generator`, `broadcom-wl`.

## Status
NOT TESTED: nothing here was installed or built. Dependency conflicts, the real size and boot are unknown until a build.

## Review notes (2026-11-27)
- `7zip` added next to `ark` so Ark can open .7z files (size not checked).
- Offline installs get only what the base packages pull in as dependencies of mesa. `vulkan-radeon`, `vulkan-intel` and `intel-media-driver` are in drivers-online.txt (installed after detection), so an offline install has OpenGL but no Vulkan. This is as designed, to be confirmed by the build team.
- `nvidia-open` and `nvidia-open-dkms` conflict: `mslm-drivers` installs one (see comments in drivers-online.txt).
- Wine is NOT in any list. Where "Install a Windows app" gets it is an open decision (not decided here).
- `check-packages.sh` now reads a last line with no newline and searches Core and Extra only.
