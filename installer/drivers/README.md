# Drivers installer step (prototype, NOT TESTED in a VM)

`mslm-drivers` reads `mslm-hwcheck` (from `system/drivers`) and picks GPU and Wi-Fi packages from the Arch repos. `plan` prints the list, `apply` installs with `pacman -S --needed` and always exits 0 (log: `/var/log/mslm-drivers.log`), so a missing network never fails the install. `shellprocess-drivers.conf` runs it in the target system after the `users` step and before `initcpio` (the installer copies the squashfs; there is no packages module).

Tested here with a fake hwcheck (NVIDIA+Realtek, AMD+Broadcom, Intel+Intel, unknown): the plan output is right for each. `apply` was not run (no pacman or hardware here).

## Package names
`drivers.json` lists every name with repo and licence. All "verified: true" entries were looked up on archlinux.org (core and extra) on 2026-11-27. the build team re-verifies at build, since versions and splits move.
Names that must NOT be used (checked on 2026-11-27): `broadcom-wl` (not in core/extra; only `broadcom-wl-dkms` exists), `systemd-zram-generator` (the package is `zram-generator`), `libva-mesa-driver` (not found).

## Licence decisions for the team (build team)
- `broadcom-wl-dkms`: licence "custom", not freely redistributable. Never installed automatically and not on the ISO. `mslm-hwcheck` tells the user when an old Broadcom chip may need it; newer chips work with `linux-firmware-broadcom`.
- `nvidia-utils`: NVIDIA driver licence. Not on the ISO by default; installed online only when an NVIDIA GPU is found. the build team confirms whether it may be shipped on the ISO.
- `nvidia-open` / `nvidia-open-dkms`: MIT and GPL-2.0, for Turing and newer GPUs. Older NVIDIA cards use the open nouveau driver in `mesa`.

## Needs
1. `settings.conf`: shellprocess instance `drivers` (config `shellprocess_drivers.conf`) after `users` and before `initcpio` (no packages module: the squashfs is copied).
2. In the target: `pciutils`, `usbutils`, `mslm-hwcheck`, `mslm-drivers` (chmod +x).
3. Network or a local repo in the ISO for `apply`. With no network the step does nothing and the system boots with `mesa` and `linux-firmware` from the ISO.
4. Kernel: assumes `linux` (prebuilt `nvidia-open`). Other kernels get the DKMS variant plus `<kernel>-headers`.
Original, CC0.
