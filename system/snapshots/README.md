# Snapshots and rollback (plan + prototype)

**Status: NOT TESTED. Nothing here is proven to work until it passes the VM test below.** Written from the snapper and btrfs manuals. Not reviewed by anyone else yet.

Goal: before every package change MSLM OS takes a snapshot, and the user can go back from Settings if an update breaks something.

## Layout (btrfs, top-level subvolumes)
| subvolume | mounted at | note |
|---|---|---|
| `@` | `/` | fstab and GRUB mount `subvol=@` explicitly |
| `@home` | `/home` | never touched by rollback |
| `@.snapshots` | `/.snapshots` | separate subvolume, so snapshots survive a rollback |

Because `/` is mounted by name (`subvol=@`), `snapper rollback` (which changes the default subvolume) would silently boot the old root. So rollback here is **rename-based**: `mslm-snapshot rollback N` copies `@.snapshots/N/snapshot` to `@.new`, renames `@` to `@.broken-<time>` and `@.new` to `@`, then asks for a restart. The old system stays on disk as `@.broken-<time>` until the user deletes it (Settings should offer that, since it uses space). If the second rename fails, the script puts the original `@` back (or prints the exact recovery step), so the machine can never be left without a bootable `@`. This depends on fstab AND `/boot/grub/grub.cfg` mounting the root subvolume by name (`subvol=@`): if either records a subvolid or relies on the default subvolume, a rollback silently boots the old system. Check both files in the VM test.

## Pieces
- `mslm-snapshot`: `create`, `pre-update`, `list`, `status` (JSON), `rollback N`.
- `00-mslm-snapshot.hook`: pacman PreTransaction hook that runs `pre-update`.
- `root.snapper-config`: keeps 10 numbered snapshots, no timeline snapshots (light on small disks and 4 GB RAM).
- `mslm-snapshot-setup`: installer step (Calamares shellprocess in the target). Registers the config with `SNAPPER_CONFIGS="root"` in `/etc/conf.d/snapper` and takes a first snapshot. It does not use `snapper create-config`, since that would make a nested `.snapshots` inside `@`. The partitioner must create `@`, `@home`, `@.snapshots` and the `/.snapshots` mount first. It never fails the install: every problem is printed and it exits 0. Because the snapper CLI needs D-Bus, which is usually absent in the installer chroot, a failed first snapshot is deferred to a one-shot `mslm-first-snapshot.service` at first boot.
- `org.mslm.snapshot.policy`: polkit action for `/usr/bin/mslm-snapshot`, password always required (`auth_admin`). Install to `/usr/share/polkit-1/actions/`. The Settings app calls `pkexec /usr/bin/mslm-snapshot ...`.

## Decisions
- **Disk size:** btrfs plus snapshots only on disks of 40 GB or more. The setup script checks and skips below that. On ext4 or small disks `status` returns `supported:false` and Settings hides the page.
- **Updates are never blocked** (project decision, Nov 28: updates warn, then continue; rollback stays the user's choice). The hook has no `AbortOnFail` and `pre-update` always exits 0. If a snapshot cannot be made it writes `/var/lib/mslm/snapshot-failed`; `status` then returns `last_failed:true` and Settings/updates must show a clear warning that no rollback point was made. No marker is written on systems where snapshots are unsupported by design (no registered snapper config: non-btrfs or <40 GB), so they get no spurious warning.
- **Rollback input:** only a snapshot number is accepted (digits, exactly one argument), the snapshot must exist, the layout must be `@` plus `@.snapshots`, and polkit asks for the password.

## Needs in the ISO and the installed system
`btrfs-progs` and `snapper` must be in the ISO (the installer copies the squashfs, there is no packages step) and so in the installed system. `mslm-snapshot-setup` tests the filesystem with `stat -f -c %T /` because `findmnt` may not report btrfs inside the chroot.

## Not decided or not done
- GRUB entries for snapshots (`grub-btrfs`): not included. A rolled-back system boots from the normal `@`, so it is not needed for this flow.
- Deleting `@.broken-*` from Settings.

## VM test (must pass before anyone calls this working)
1. Install in a VM with the layout above on a 40 GB+ disk.
2. `mslm-snapshot status`, then install a package: a snapshot must appear and `last_failed` stay false.
3. Break something, run `pkexec mslm-snapshot rollback N`, reboot: the broken change is gone, `/home` is untouched.
4. Make snapper fail (stop it or fill the disk): the update must still run and `last_failed` must become true.
5. Try bad input: `rollback abc`, `rollback 1 2`, a missing number. All must refuse.

## Package (PKGBUILD)
`PKGBUILD` installs: `/usr/bin/mslm-snapshot`, `/usr/bin/mslm-snapshot-setup`, `/usr/share/libalpm/hooks/00-mslm-snapshot.hook`, `/usr/share/polkit-1/actions/org.mslm.snapshot.policy`, `/usr/share/mslm/snapshots/root.snapper-config` (the setup script copies it to /etc/snapper/configs/root). Depends: snapper, btrfs-progs, polkit, util-linux (findmnt, mount). NOT TESTED: makepkg, and that the hook runs on a real pacman transaction.

## Script tests (no VM needed)
`bash tests/test_mslm_snapshot.sh` uses fake `stat`, `snapper` and `findmnt`. It checks: pre-update always exits 0 and sets or clears the failed marker, status JSON (btrfs and not btrfs), rollback refuses bad input (abc, 0, two arguments, no number, not root), the setup script skips on non-btrfs, the polkit file is valid XML, the hook has no AbortOnFail. It does NOT test a real rollback: that is steps 1 to 5 of the VM test above.

Everything here is original and CC0.
