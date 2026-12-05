# Snapshots, rollback and the update flow (design note, draft)

Status: DRAFT design note. Nothing here is built or tested.

This note replaces the earlier snapshot and update-screen proposals. Snapshots, rollback and the update flow are one subject, so they live here together and not in two notes.

## What exists today (verified in the repo)
- The installer lays out btrfs subvolumes `@`, `@home` and `@.snapshots` (PR #28). `muslim-build.sh` runs `mslm-snapshot-setup` after install, and that helper exits 0 on every problem by design, so snapshots never block an install.
- `system/snapshots/` already ships the pre-update snapshot: `00-mslm-snapshot.hook` is a pacman PreTransaction hook that runs `mslm-snapshot pre-update`, installed to `/usr/share/libalpm/hooks/`. It has no `AbortOnFail` and `pre-update` always exits 0, setting a failed marker instead.
- Rollback is rename-based, not `snapper rollback`, because `/` is mounted as `subvol=@` and `snapper rollback` would silently boot the old root.
- Snapshots are on for btrfs roots of 40 GB or more; below that they are skipped, and `post_install_check.sh` verifies the snapper `root` config only above that size.
- `system/updates/` ships `mslm-update-notify` with a user timer and `strings.json` for the Settings > Updates page. It installs nothing and never calls pacman.
- Settled decisions: no silent updates, updates warn and then continue, rollback is the user's choice, and a restore point is taken before updates with that explained to the user.

## What the note adds
1. Boot-menu rollback. A "MSLM OS snapshots" submenu in GRUB, so a machine that will not boot can go back without a command line (the grub-btrfs approach).
2. An in-system rollback page in Settings that lists snapshots with dates, explains in plain Arabic what rolling back does, and runs it only on explicit confirmation.
3. Space safety. btrfs breaks badly when full, so before an update the flow checks free space and prunes with snapper's number and timeline cleanup, so the pre-update habit cannot fill the disk. The 40 GB minimum stays.
4. Failure path: if the system will not boot after an update, the user picks a snapshot entry from the boot menu.

## The update flow the user sees
1. Notice: an update is available, in plain Arabic, with what kind of update it is, and never silent.
2. One button: "حدّث دلوقتي" in the update screen (Settings section 12 plans a pacman-through-helper page with a clear Arabic summary). Postponing is one tap and respected.
3. Restore point first, automatically: the hook takes the snapshot before anything is installed, and the screen says so in one line ("هنحفظ نقطة استرجاع الأول").
4. Progress in words: downloading, installing, finishing. No package names unless the user asks for details.
5. If it goes wrong: the next boot offers the snapshot entries, and the update screen on the next successful login says what happened and points at the rollback page.

## What has to change
1. Decide the boot-menu route and package it (grub-btrfs or a hand-rolled submenu), and make sure the GRUB theme work does not break it.
2. A Settings rollback page wired to `mslm-snapshot list` and `mslm-snapshot rollback N` through the existing polkit rule.
3. A free-space check and prune step in the update flow, reusing snapper's cleanup settings.
4. The update screen itself (Settings section 12) with the strings already in `system/updates/strings.json`.

## Risks
- A boot-menu submenu is a second path into the system. It must be read-only entries plus an explicit "make permanent" step, never an automatic rollback.
- A full disk is the common failure. Pruning is not optional if pre-update snapshots are automatic.
- The rollback page is destructive. It needs plain-Arabic wording, a confirmation, and a note that user files in `/home` are not rolled back.

## Open questions

Answered from the repo:
- Does a pre-update snapshot hook ship today? Yes, `system/snapshots/00-mslm-snapshot.hook`, a pacman PreTransaction hook installed by the package. It never blocks an update and sets a failed marker when it cannot snapshot.
- grub-btrfs or a hand-rolled submenu: `grub-btrfs` is not in `iso/packages/packages.txt`, and `system/snapshots/README.md` says GRUB snapshot entries are not included and not needed for this flow, because rollback is rename-based and the system boots from `@`. So boot-menu rollback is a change to that decision, not a missing piece.
- Does the rollback page go in Settings section 12? Section 12 already lists "Backup and restore of MSLM settings", which is a different thing and stays separate, so the rollback page is its own row there.

Recommendation on the failed-snapshot question (flagging, not deciding):
If the pre-update snapshot fails, proceed with a warning, after one automatic retry. Reasons: the shipped user guide already promises that updates are never blocked and that a missing restore point shows a warning (`docs/USER-GUIDE.en.md`); the hook has no `AbortOnFail` today, and a hard stop would break that promise; and the failure that actually happens is a full disk, which is exactly when a user most needs the update to go through. The retry is a prune of old snapshots followed by one more attempt, so the common case still gets its restore point. If it still fails, the update proceeds and the warning appears on the update screen and at the next login, saying plainly that no restore point was made. The alternative, hard-stop, is defensible for safety but it would also stop security updates on a full disk.

Left for scar:
- Hard-stop or proceed with a warning when the snapshot fails.
- Boot-menu rollback at all, given the current decision against it.
- How many pre-update snapshots to keep (suggestion: 5) and the timeline retention.
- Whether the rollback page is its own Settings page or a section inside the update page.
