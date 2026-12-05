# Flathub and KDE Discover in MSLM OS: decision note

Status: a recommendation for the project owners. Nothing here was installed or run in a VM. NOT TESTED.

## Recommendation
Do not ship KDE Discover by default. The MSLM Store (`system/store`, PR #27) already covers Flathub apps, works with the curated list offline, and runs without a password. Keep Flathub as the only app source in the store.

## Why not Discover by default
- Discover can also show and install distribution (pacman) updates through PackageKit. MSLM OS decided that updates are by user choice, with a restore point first (snapshots, PR #25), and are never installed silently. A second update button that may bypass that flow is a risk. Whether a pacman hook (our snapshot hook) runs for a PackageKit transaction, and whether Discover can be limited to Flatpak only, must be tested in a VM before anyone ships it.
- Arch does not support partial upgrades (Arch Wiki, "Pacman": do not refresh the package list without upgrading the system). A store that installs single pacman packages can cause that.
- Two stores confuse users: two lists of installed apps, two update screens.
- Size: package `discover` (extra repo, version 6.8.3-1, LGPL-2.0-or-later) is 1.6 MB to download on the Arch package page, with 39 dependencies that add to it (including appstream-qt and archlinux-appstream-data). The installed size must be measured on a built ISO before it is quoted. Source: https://archlinux.org/packages/extra/x86_64/discover/ (read on 2026-11-28).

## Flathub remote
- The Store adds Flathub for the user on first use: `flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo`. No password, no root. The curated list works without the remote; search, install and update need internet.
- A system-wide remote is only needed if a second app (Discover or Flatpak command line for all users) should see it. Adding it needs root and a network at install time, so it is not done in the installer. If wanted: run `flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo` after the first boot with internet.
- Apps installed per user (as the Store does) are not visible to other users. A second user account on the same computer starts with no Store apps and no Flathub remote: it adds the remote on its first Store use and installs its own copy of each app it wants (more disk, one copy per user). Only the apps in the ISO itself (system packages) are shared. That fits a one-user laptop; a shared family computer would need a system-wide install (needs root).

## If the owners want Discover anyway
1. Add `discover` to `iso/packages/packages.txt` (name checked at archlinux.org). Check the exact Flatpak backend package at build; not verified here.
2. VM test: Discover shows no pacman updates, or an update runs the snapshot hook first. If it cannot be limited, do not ship it.
3. Measure the real install size with its dependencies on a built ISO and tell the owners before it goes in.
