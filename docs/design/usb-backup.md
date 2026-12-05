# One-click backup of user files to a USB drive (design note, draft)

Status: DRAFT design note. Nothing here is built or tested.

## What it does
One page in Settings > Backup with one button. The user plugs in a USB drive, picks it, presses "انسخ ملفاتي", and the home folder is copied to a dated folder on the drive. A second run only copies what changed. It never formats the drive and never deletes anything on it.

## How it fits the existing parts
- User files live in `/home/<user>`; on installed systems the installer puts `/home` on its own btrfs subvolume `@home` (verified in muslim-build.sh / PR #28). Documents, Pictures, Downloads and the rest are the ordinary XDG folders under home, so the backup scope is the home directory and not a hunt across the disk. MSLM modules keep their settings in `~/.config/mslm/`, which is inside home anyway.
- `system/snapshots/` covers the system only (`@` is rolled back, `@home` is never touched), so user files have no protection today. This fills that gap and is separate from snapshots.
- `udisks2` and `gvfs` are already in `iso/packages/packages.txt`, so USB drives are detected and mounted without root. `exfatprogs`, `ntfs-3g` and `dosfstools` are there too, so common drive formats can be read.
- `settings/SETTINGS.md` already lists "Backup and restore of MSLM settings to a file". That item stays separate: it is settings only, this one is files. The USB backup can carry the settings file too, so one backup holds files plus settings.
- Same pattern as other helpers: a small command (`mslm-backup`, Python standard library, JSON output) called from a web module through the bridge, with a polkit-free user-level path.

## What has to change
1. `mslm-backup`: commands `list-drives`, `estimate`, `run`, `restore`, `status`. It copies only inside the user's home to `MSLM-backup-<date>/` on the chosen drive, excluding caches and trash (`.cache`, Trash), checks free space first, and verifies the copy with checksums.
2. A Settings page: the mounted removable drives with label and free space, a size estimate, a progress bar, a clear result, a cancel button. Nothing happens without a drive chosen.
3. Honest checks first: compare home size with free space on the drive and say so in plain Arabic if it will not fit, instead of failing halfway.
4. Honest finish: a clear "تم" with what was copied and where, or a clear failure with what happened. No silent background runs; a backup is always user-started.
5. Restore: v1 is copy-back-by-hand with a one-line explanation, since the files are plain files in a dated folder with no special format. A guided restore is a later item.
6. Add the helper to the bridge whitelist, plus i18n strings and a short help page.
7. One line on the page about the difference from snapshots: snapshots protect the system, this protects personal files on a separate physical drive.
8. Optional: remind the user after some weeks without a backup (reuse the reminder service from the calendar note).

## Risks
- Choosing the wrong drive. Show only removable drives, never the system disk, and never write outside the dated backup folder.
- Drive formats: FAT32 cannot hold files over 4 GB and loses Linux permissions. Detect and warn; suggest exFAT.
- Privacy: a backup on a plain USB drive is readable by anyone who finds it. Say so, and offer optional password protection later.
- Drive pulled out mid-copy: leave a half backup clearly marked incomplete, never replace the last good one.
- Large home folders on a small drive: estimate first and let the user untick folders.
- Restore overwriting newer files: restore to a separate folder by default.
- Windows-formatted NTFS drives that were not shut down cleanly.

## Open questions

Answered from the repo:
- Does rsync ship? No. `iso/packages/packages.txt` has no `rsync`, so "rsync-style" means either adding the package (small) or copying with Python and comparing size and mtime. For v1, Python with checksums keeps the package list unchanged and matches the other `mslm-*` helpers; adding rsync is the alternative if speed on big folders matters.

Left for scar:
- Hidden config folders (`.config`, dotfiles) in by default, or only visible documents? (Suggestion: everything except cache and trash, so app settings travel too.)
- Encryption: none in v1, plain files readable anywhere, or optional password protection later.
- Whether to support phones over MTP (`gvfs-mtp` exists) or USB drives only.

Still unknown:
- Full copy each time or incremental: start with a full copy per dated folder and measure.
- Which folders are the default set, and whether browser profiles are included.
