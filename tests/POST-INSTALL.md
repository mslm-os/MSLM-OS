# Post-install check (run in the VM after the first boot of the installed system)

    sudo bash tests/post_install_check.sh          # human readable
    sudo bash tests/post_install_check.sh --json   # for scripts

Checks: sddm and NetworkManager enabled and active, active zram swap, earlyoom, `mslm-theme` command, snapper config `root` (plus btrfs layout `@` and `/.snapshots`; skipped with a reason on non-btrfs or disks under 40 GB), no leftover live user (`muslim`, uid 1000: no passwd entry, no `/etc/sudoers.d/muslim`, no `/home/muslim`; names in `MSLM_LIVE_USERS`), no NOPASSWD sudo rules, no SDDM autologin (`/etc/sddm.conf.d/autologin.conf` must be gone).

Exit code 0 only when nothing failed. SKIP is not a pass: read the reason. It refuses to run on the live ISO.
Tested here only against fake systemctl/swapon (pass and fail paths, JSON output). NOT run in a real VM. Live user name `muslim` and the autologin file come from the build team. Original, MIT.
