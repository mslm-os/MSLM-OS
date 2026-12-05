# Light profile for 4 GB machines (plan + config prototype)

Goal: MSLM OS stays fast on 4 GB RAM and a slow disk. All settings below are standard Arch/systemd options. Numbers are targets to measure on the first ISO, not results.

## Memory
- `zram` swap via `zram-generator`: compressed RAM swap, no swap file needed. Config in `zram-generator.conf` (half of RAM, zstd). Cheap and big win on 4 GB.
- `earlyoom`: kills the biggest process before the machine freezes. Config in `earlyoom.default`. Fires at 5% free RAM and 10% free swap.
- `vm.swappiness=150` for zram, `vm.vfs_cache_pressure=50` (`99-mslm-light.conf`).

## KDE Plasma
- Disable file indexing by default (Baloo): `baloofilerc` sets `Indexing-Enabled=false`. Biggest background load on slow disks.
- Animations: `kwinrc` keeps animation speed normal on 4 GB+ but the Settings page offers "Light mode" (turn off blur and animations) for weaker GPUs. The glass look uses blur, so light mode trades looks for speed. The default design stays.
- No Akonadi/KDE PIM in the ISO (heavy). Fewer autostart entries; the welcome-back overlay is only used at login.

## Services off by default
`cups` (until a printer is added), `bluetooth` (until a device is used: socket activation), `ModemManager`. Enabled on demand by Settings.

## What to measure at the first ISO build
Idle RAM after login (target under 1.2 GB), boot to desktop time, RAM with Firefox plus one Flatpak app open. Report real numbers; do not claim them before testing.

## Status: NOT TESTED. Files are plain config drop-ins. Package names (`zram-generator`, `earlyoom`) were checked on archlinux.org (extra) on 2026-11-27; the old name `systemd-zram-generator` does not exist. Original, CC0.
