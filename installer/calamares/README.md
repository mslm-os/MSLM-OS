# Calamares: btrfs layout for snapshots (prototype)

**Not tested in a VM.** Written from the Calamares module docs; key names must be checked against the Calamares version in the build (partition and mount keys changed a bit between 3.2 and 3.3).

Files (copy to `/etc/calamares/modules/`; the shellprocess one keeps its hyphenated name `shellprocess-snapshots.conf` there - an earlier version of this note wrote it with an underscore; the instance config name must match the file):
- `partition.conf`: btrfs default, EFI partition 512M at `/boot/efi`, no swap partition. The kernel lives in the btrfs root (`/boot` is not a separate FAT partition), so a rollback also restores the matching kernel and initramfs.
- `mount.conf`: subvolumes `@` (/), `@home` (/home), `@.snapshots` (/.snapshots), `compress=zstd,noatime`.
- `shellprocess-snapshots.conf`: runs `mslm-snapshot-setup` in the target.

## Needs (from the team)
1. `settings.conf`: the snapshots step needs an `instances:` entry (`id: snapshots, module: shellprocess, config: shellprocess-snapshots.conf`) AND the exec-sequence line `shellprocess@snapshots` after `users` and before `initcpio` (the installer copies the squashfs, there is no `packages` module). Apply it together with the #53 security step: `calamares/settings-snippet.yaml` has both in one coordinated edit. `btrfs-progs` and `snapper` must be in the ISO, so they are in the copied system (both are already in main's iso/packages/packages.txt).
2. Package that ships `/usr/bin/mslm-snapshot`, `/usr/bin/mslm-snapshot-setup` (chmod +x: the web upload dropped the executable bit), `/usr/share/mslm/snapshots/root.snapper-config`, the pacman hook and the polkit policy (all in `system/snapshots`). If the package is missing from the image, `mslm-snapshot-setup` now prints a skip and exits 0 instead of aborting the install.
3. Bootloader: GRUB with the ESP at `/boot/efi`. `grub-install` then writes `rootflags=subvol=@` itself; check `/boot/grub/grub.cfg` in the VM. systemd-boot would need the ESP at `/boot` (kernel on FAT), which breaks rollback of the kernel, so do not use it with this layout.
4. Disk size: the Calamares default is btrfs for every disk (it cannot choose by size). Under 40 GB the layout still works but `mslm-snapshot-setup` skips snapper, so no restore points, and `mslm-snapshot status` says unsupported. If the team prefers ext4 on small disks, that is a manual choice in the partition page.

## VM test
Install on a 40 GB+ virtual disk, then check: `findmnt /` shows `subvol=/@`, `findmnt /.snapshots` exists, `btrfs subvolume list /` shows `@`, `@home`, `@.snapshots`, `ls /boot` has the kernel, and `snapper -c root list` shows "fresh install" (if the installer chroot had no D-Bus, the first snapshot is taken by `mslm-first-snapshot.service` at first boot instead - check `systemctl status mslm-first-snapshot` if it is missing). ALSO check that `/etc/fstab` AND `/boot/grub/grub.cfg` mount the root subvolume BY NAME (`subvol=@`), not by subvolid and not via the default subvolume: the rename-based rollback in `system/snapshots` silently boots the old system otherwise. Then run the rollback test in `system/snapshots/README.md`.

Original, CC0.
