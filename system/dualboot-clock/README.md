# dualboot-clock (DRAFT, NOT TESTED on a real dual-boot PC)
Fixes wrong time after switching between Windows and MSLM OS. Alternative: tell Windows to use UTC (registry change, not ours to do). Zorin documents the same issue: https://help.zorin.com/docs/system-software/

## Files and install
- `mslm-dualboot-clock` -> `/usr/bin/mslm-dualboot-clock`, mode 755 (`install -m755`; the web editor used for this draft cannot set the executable bit, so git may hold mode 644 until someone runs `git update-index --chmod=+x`).
- `org.mslm.dualboot-clock.policy` -> `/usr/share/polkit-1/actions/` (same pattern as `system/snapshots/org.mslm.snapshot.policy`). Password always required (`auth_admin`). Needs `polkit` installed.

## How it works
- No argument: dry run, prints what it would run and the current setting. No root needed.
- `--apply` / `--undo`: if not root, the script re-runs itself with `pkexec /usr/bin/mslm-dualboot-clock <flag>`. The path is fixed to the installed path so it matches the policy. Only those two flags are accepted for the root path.
- It is wired to nothing yet: no menu entry, no Settings button, no installer step.

## Not done / not verified
- Never run on a real dual-boot machine, a VM, or with a real pkexec and timedatectl. Only a shell syntax check and a run with stub commands were done.
- Show only when the installer detects another OS: not implemented (detection step UNKNOWN), left for later.
- Touches system time settings: needs review before any default use.
