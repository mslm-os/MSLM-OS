# Calamares side of the security defaults (PR #45)

Status: **NOT TESTED.** No Calamares run, no VM install. The build repo is not visible from mslm-os, so these are files and a patch for the build team's test branch.

| File | Goes to | What |
|---|---|---|
| `shellprocess-mslmsecurity.conf` | `/etc/calamares/modules/` | Checks the image first, then runs the setup. Checks (any failure stops the install): the 3 scripts exist, are executable, non-empty and start with `#!`; the firewall script is the new one (`grep MSLM_STRICT`); the other 7 #45 files exist and are non-empty (sysctl, sudoers, NM privacy, ssh conf, preset, screen-lock, Firefox policy, exact paths from PR #45); `/etc/sudoers.d/10-mslm` is mode 0440 and passes `visudo -c`. Then runs both setup scripts. Works with the mslm-security package **or** embedded files. |
| `settings-sequence.patch` | `settings.conf` | Adds `shellprocess@mslmsecurity` to the exec sequence right after `shellprocess@mslmfix` (after unpackfs, before services-systemd and the bootloader). The exec line alone is not enough: the step also needs an `instances:` entry - see `settings-snippet.yaml`, which covers this step and the #28 snapshots step in one coordinated edit. |
| `services-systemd.conf.additions` | **merge by hand** into `modules/services-systemd.conf` | Explicit `enable ufw.service` (mandatory), `disable sshd.service`, `enable archlinux-keyring-wkd-sync.timer`. The preset in #45 does the same, but a preset may not start a unit during a Calamares install, so they are also named here. |
| `packages-additions.txt` | the build's package list | `ufw`, plus `pacman-contrib` and `libnotify` for the update notice (below). |

## Why pacman-contrib and libnotify are in the list
The update notice (PR #51, system/updates) runs `checkupdates` from `pacman-contrib` and shows its message with `notify-send` from `libnotify`. It never installs anything. They are not needed by the firewall step, they are listed here only so one package-list change covers both.

## Merging services-systemd.conf
1. The file already exists in the build, so the additions must be **merged by hand**: put the three entries into the existing `units:` list, never a second `units:` key.
2. Remove duplicates: keep a single `ufw.service`, `sshd.service` and `archlinux-keyring-wkd-sync.timer` entry. If the existing file already has one, keep one, and keep `mandatory: true` for ufw.
3. Module name is `services-systemd` and the key is `units` (checked against Calamares master). Older Calamares used `services:` and `targets:`. Check the Calamares version in the build before merging.

## Strict mode
If the build embeds the #45 files instead of installing a package, embed the other #45 files it needs too (sysctl, sudoers, NetworkManager privacy conf, ssh conf, preset, screen-lock and Firefox files); this step only covers the two scripts.

The step runs `MSLM_STRICT=1 /usr/bin/mslm-firewall-setup`. With that variable the script exits 1 if ufw is not installed, so the shellprocess step fails and the install stops. Without it (run by hand) it only prints "skipping" and exits 0. This needs the version of the script from PR #45 (the #45 test file has 30 offline checks, all pass).

## Things to check in the test VM
1. **Positive control first (h):** a clean build (ufw installed, the 3 scripts and the 7 other #45 files in place, correct modes) installs without any error and the Calamares log shows both outputs (see 2).
   **Negative tests.** For each one, Calamares must show its failure dialog, stop at `shellprocess@mslmsecurity`, and the log must show the MSLM message. The install must not reach the bootloader step.
   - (a) no `ufw` package: firewall script fails in strict mode.
   - (b) one of the 3 scripts missing, empty (size 0), not executable, or without a `#!` first line (g): "MSLM: missing, empty, not executable or no #! line: <path>".
   - (c) 3 scripts present but one **other** #45 file dropped (for example the sysctl file): "MSLM: missing or empty <path>".
   - (d) `/etc/sudoers.d/10-mslm` with mode 0644, or one that fails `visudo -c`: "MSLM: ... must be mode 0440 and pass visudo -c". If the `sudo` package is missing, visudo is "not found" and the same message follows.
   - (e) an old firewall script without the line that tests `MSLM_STRICT` (the check greps for the code text `MSLM_STRICT:-0}" = 1`).
   - (f) `mslm-auth-setup` failing: make `/etc/security/faillock.conf` immutable in the image (`chattr +i`, needs ext4 or similar) or the folder read-only before the step. The script exits non-zero and the install stops.
2. Calamares log (usually `~/.cache/calamares/session.log` of the live user, or the log shown on failure). The four check commands print nothing when they pass, so the first visible lines are the output of the setup scripts: `firewall defaults set: incoming blocked, outgoing allowed`, then `lockout set: 10 wrong passwords lock the account for 5 minutes`. Both must be there, in that order, with no error for `shellprocess@mslmsecurity` or `services-systemd`. `verbose: true` in the config is what puts command output in the log. Save the log with the test result.
3. After first boot: `systemctl is-enabled ufw` = enabled, `systemctl is-active ufw` = active, `sudo ufw status` active with incoming blocked, `systemctl is-enabled sshd` = disabled, `systemctl is-enabled archlinux-keyring-wkd-sync.timer` = enabled.
4. `grep -E 'deny|fail_interval|unlock_time' /etc/security/faillock.conf` shows 10 / 900 / 300.
5. Faillock, both ways (use a test user, not the only admin account; reset with `faillock --user NAME --reset` from a root console):
   - a) 10 wrong `sudo` passwords in a row (sudo allows 3 tries per command, so about 4 commands), then try to unlock the screen or log in with the **right** password. Expected: refused for 5 minutes, then works.
   - b) 10 wrong passwords on the lock screen, then run `sudo` with the right password. Expected: refused for 5 minutes (same counter), then works.
   - Also check that 3 typos in a row do **not** lock anything.
6. `mslm-security-status` runs.

## Notes
- The `services-systemd` module in Calamares enables units inside the target with systemctl, which works in a chroot. ufw needs no running system to be enabled.
- The scripts only write config files (ENABLED=yes and the default policies in /etc/ufw, faillock settings), so they work inside the chroot where `ufw enable` would not.
- Order matters only loosely: the shellprocess step must run after `unpackfs` (files must exist). The `mkinit` step later removes the live user's sudoers files, not the one from `mslm-security` (`/etc/sudoers.d/10-mslm`).
- I did not have the current `services-systemd.conf`, so the additions file must be merged by hand.

## What was tested offline (sandbox, fake root, paths rewritten)
The four check commands passed with all files present and failed with: one #45 file dropped, sudoers mode 0644, sudoers with a syntax error (visudo), an old firewall script, an empty script, and a non-executable script. `mslm-auth-setup` exits non-zero when it cannot write (test added to #45, 30 checks pass). Not run inside Calamares. Whether Calamares accepts these one-line commands as written is part of the VM test. They contain no `${...}`, which Calamares would substitute itself.

## Package list comments
`packages-additions.txt` uses whole-line `#` comments, the same convention as `iso/packages/packages.txt` in mslm-os (its header says lines starting with # are comments). I could not see the build's own parser, so **the build team must confirm** that it ignores `#` lines. If it does not, delete the comment lines.

## ufw is not in the main package list
Verified 2026-12-02 against main: `iso/packages/packages.txt` has pacman-contrib and libnotify but no `ufw` (the earlier comment in packages-additions.txt saying it came with PR #42 was wrong). The fix branch adds `ufw` to `iso/packages/packages.txt`. The build's own list needs it too: without ufw in the image, the strict firewall step fails AND the mandatory `ufw.service` enable in services-systemd fails, and either one stops the install.

## Shellprocess keys
`dontChroot: false`, `timeout: 60` (seconds, default is 30) and `verbose: true` are documented keys in the current shellprocess.conf of Calamares master (github.com/calamares/calamares/blob/master/src/modules/shellprocess/shellprocess.conf). I did **not** check them against the 3.4.2 tag itself. `-s` in the checks only means the file is not empty, not that its content is right. The Calamares docs call `timeout` the "global" timeout of the command list. Aspen reads it as applying to each of the 6 commands separately, not the whole list; I have not confirmed which. It does not matter here: every command takes well under a second, far less than 60 s either way.

## The exact-text grep can fail a good build
FIXED: check 2 now greps for `MSLM_STRICT:-0}` (the parameter expansion itself) in `/usr/bin/mslm-firewall-setup`, so harmless edits to quoting or the comparison operator no longer fail a good build. It still requires the real expansion in code; comments only say `MSLM_STRICT=1`. Whenever the script changes, re-check that the expansion is still there, and re-run the offline test.

## Expected log strings must be compared with the real output
The two log lines in VM test 2 ("firewall defaults set: incoming blocked, outgoing allowed" and "lockout set: 10 wrong passwords lock the account for 5 minutes") are copied from the scripts in PR #45. In the VM, compare them with what the scripts actually print in the log, and fix this README if the scripts' wording has changed since.
