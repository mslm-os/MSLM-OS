# MSLM OS: source code offer (draft)

Status: draft. This is a plain-language template, not legal advice. NOT TESTED. OPEN: the real place where the source is hosted (below).

MSLM OS is based on Arch Linux and KDE Plasma. It contains free software under licences such as the GNU GPL and LGPL. You have the right to get the source code of that software.

## What you can get
1. **Package list.** Every release has a `packages-<version>.txt` with each installed package and its version, and the date of the Arch Linux Archive snapshot it was built from (`https://archive.archlinux.org/repos/YYYY/MM/DD/`).
2. **Arch Linux packages.** Each Arch package has a public build recipe (PKGBUILD) in the Arch build system, which holds the build files and points to the upstream source; it does not contain the source itself (Arch Wiki, "Arch build system", https://wiki.archlinux.org/title/Arch_build_system). Running `makepkg` in that recipe downloads the exact upstream source.
3. **MSLM OS own files.** The MSLM OS scripts, modules, themes and configuration are in the project repository (OPEN: repository address). Our own files are original or CC0 unless a file says otherwise (see `modules/CREDITS.md`).
4. **Anything you cannot find.** Ask for it by opening an issue on the project's issues page. We will send the source of any GPL or LGPL software in the ISO on request, for at least three years after we last distribute that version. (GPLv3 section 6(b) asks for a written offer valid for at least three years; the project owner should confirm the wording he wants.)

## Packages that need the most care
- `espeak-ng` (GPL-3.0): on hold, not shipped by default until the project owner decides (PR #42).
- Linux kernel, KDE Plasma, Calamares, systemd: GPL or LGPL. Sources come through the Arch recipes above.

## Our own modifications of other people's software
If a release changes the source of a GPL program, the changed source (patch) is published with the release. None are planned today.
