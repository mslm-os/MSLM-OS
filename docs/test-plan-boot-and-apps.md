# MSLM OS test plan: boot test per build, and the 7-app release gate

DRAFT, 2026-12-04. A plan only. Covers proposals 1 and 2 from the team's list. Nothing here is built yet unless marked as existing.

## What exists today (verified in muslim-os main)

- `.github/workflows/build.yml` (build-iso): builds the ISO on a GitHub runner, publishes it as a private prerelease asset. Manual trigger (`workflow_dispatch`).
- `.github/workflows/boot-smoke.yml` + `scripts/boot_smoke.py`: boots a built ISO headless under QEMU (TCG, no KVM on hosted runners), passes when the serial log shows the graphical target / SDDM started, fails on kernel panic or emergency patterns, and takes screenshots (stops after two consecutive non-black frames; a run that reaches the marker but only shows black frames is a FAIL). Evidence goes to a `boot-evidence-<run>` branch. Manual trigger, needs the exact release tag. It proves the ISO boots to the live session; it does NOT prove an install works (says so in the workflow comment).
- `.github/workflows/ui-tour.yml` + `scripts/ui_tour.py`: boots an ISO and captures real screenshots of the bootloader menu, boot splash, desktop, apps and login screen over a second serial login. Manual trigger.
- `post_install_check.sh`: run as root on an INSTALLED system. Checks SDDM and NetworkManager, zram, earlyoom, mslm-theme, snapper and the btrfs layout when the root is btrfs and 40 GB or larger, no leftover live user, no NOPASSWD sudo, no autologin. Prints PASS/FAIL/SKIP per check, exits non-zero on any FAIL.
- Known blocker (reported by the project owner, 2026-12-03): none of the 7 MSLM apps opens a window on the current ISO. The shared launch path is being diagnosed. So item 2 below fails today; that is expected and is exactly why the gate is needed.

## Item 1: automatic QEMU boot test per change, with screenshots

Goal: every change that reaches the ISO is boot-tested with screenshot evidence, without anyone remembering to trigger it.

1. Trigger `boot-smoke` automatically after every successful `build-iso` run (`workflow_run` on the build workflow), passing the release tag the build just published. Keep the manual trigger for ad-hoc runs.
2. "Per change" means per ISO build. The build already pins mslm-os by commit, so each built ISO maps to exactly one mslm-os commit; record that commit and the ISO size in the evidence branch next to the screenshots and the serial tail.
3. Pass criteria (already encoded in `boot_smoke.py`, restated here as the contract):
   - serial marker reached: graphical target or SDDM started;
   - no FAIL pattern in the serial log;
   - at least two consecutive non-black frames after the marker.
4. Evidence per run: `screen.png`, `first-visible.png`, `serial-tail.txt`, `result.txt`, ISO tag, mslm-os commit, ISO size. Retention: keep the last N evidence branches (N to be set by scar) and prune older ones.
5. Cost note: a boot under TCG takes up to roughly an hour; the workflow timeout is 240 minutes. Keep the 120-minute marker timeout as default.

## Item 2: script that checks all 7 apps open, run before any release

The 7 apps: Adhkar, Prayer, Qibla, Quran, Settings, Welcome, Store.

Plan: new script `scripts/app_check.py` in muslim-os, built on the same QEMU + serial-login machinery as `ui_tour.py`, plus a thin workflow `app-check.yml`.

Per app, in the booted live session:
1. Launch the app the same way a user would (its desktop entry / menu command).
2. Wait a fixed window (suggest 60 seconds under TCG, tune after the first real runs).
3. Take a screendump and confirm a window appeared: frame is not black and changes after launch. UNVERIFIED whether a reliable window-list check is available over the serial shell (for example `wmctrl -l` or a KWin script); if it is, prefer that over pixels and keep the screenshot as evidence.
4. Record PASS or FAIL per app, with the screenshot.

Gate rules:
- The script exits non-zero if any of the 7 fails.
- No release (public or handed to testers) without a green run of both boot-smoke and app-check on that exact ISO. Scar decides what counts as a release; the script does not.
- A FAIL is a blocker to fix, not to waive silently. If a check is flaky (TCG slowness), mark it flaky in the output with the reason, never as PASS.

Later, not part of this plan: the same script extended to the installed system, and `post_install_check.sh` wired into an install test so a full install gets checked end to end.

## What this does not cover

Install success on real hardware, performance, and the app-launch bug itself. Those are separate work items.
