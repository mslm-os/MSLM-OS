# MSLM OS security defaults (system/security)

Strong by default, nothing for the user to set up, nothing that touches boot or drivers. Status: **NOT TESTED on a real ISO or VM.** The tests below use fake commands.

| File | Installs to | What it does |
|---|---|---|
| `90-mslm-hardening.conf` | `/usr/lib/sysctl.d/` | Kernel hardening: hide kernel pointers and dmesg from users, no unprivileged BPF, no kexec, protected fifos/regular files/links, SYN cookies, reverse-path filter, no ICMP redirects or source routing. User namespaces are left on (Flatpak and browsers need them). |
| `10-mslm-sudo` | `/etc/sudoers.d/10-mslm` (mode 0440) | Admin actions always ask for the password (wheel group), `use_pty`, 15 minute timeout, 3 tries, no NOPASSWD. |
| `90-mslm-privacy.conf` | `/usr/lib/NetworkManager/conf.d/` | Random MAC while scanning Wi-Fi, a stable per-network MAC when connected, IPv6 privacy addresses, no computer name sent to the router. A network that filters by MAC needs `nmcli connection modify "<name>" 802-11-wireless.cloned-mac-address permanent`. |
| `mslm-firewall-setup` | `/usr/bin/` | Sets ufw to enabled, incoming blocked, outgoing allowed. Run by the installer in the target (Calamares shellprocess) or by hand. Safe to run twice. |
| `90-mslm-security.preset` | `/usr/lib/systemd/system-preset/` | Starts `ufw.service` on every boot. |
| `90-mslm-ssh.conf` | `/etc/ssh/sshd_config.d/90-mslm.conf` | If the user ever turns SSH on: root login off, no empty passwords, 3 tries, no X11 forwarding. The SSH server itself stays OFF (preset `disable sshd.service`). |
| `mslm-auth-setup` | `/usr/bin/` | Sets pam_faillock: 10 wrong passwords lock the account for 5 minutes. It is 10 because failed sudo passwords count too (sudo gives 3 tries per command), so a few typos do not lock the login screen. Run by the installer next to `mslm-firewall-setup`. Needs pam_faillock in the PAM stack (stock Arch has it; NOT TESTED). |
| `kscreenlockerrc` | `/etc/xdg/` | Screen locks after 10 idle minutes and on wake, for every user (system-wide default; a user's own setting wins). NOT TESTED on Plasma 6. |
| `firefox-policies.json` | `/usr/lib/firefox/distribution/` | Firefox: telemetry, studies, Pocket and recommendations off. Only applies if Firefox is installed. Other browsers: not covered yet. |
| (preset) | | `enable archlinux-keyring-wkd-sync.timer` keeps the pacman signing keys fresh. Pacman signature checks are Arch's default (`SigLevel Required`); nothing here weakens them and the status command flags it if someone does. |
| `mslm-security-status` | `/usr/bin/` | Read-only summary for the Settings security page (below). |
| `PKGBUILD` | | Package `mslm-security`. Depends: ufw, sudo, networkmanager, python, iproute2, util-linux. |

## Security status command
`mslm-security-status` (JSON) or `mslm-security-status --text`. Runs without root. Output:
`{"overall": "good|attention|unknown", "items": [{"id", "state": "ok|warn|unknown", "detail"}]}`
`open_ports` is information only while the firewall is on (a normal KDE desktop listens on a few ports, such as KDE Connect); it is a warning only when the firewall is off. Items: `firewall`, `disk_encryption`, `restore_points`, `open_ports`, `sudo_rules`, `reboot_needed`, `ssh_server`, `package_signatures`. `detail` is plain English, to be translated by the Settings page from the item id and state. What needs root to read (sudo rules) is `unknown`, never guessed. Missing disk encryption and no restore points on small disks do not make `overall` "attention" on their own (they are choices made at install time). The Settings page (UI) belongs to the build team; the bridge can call this command with `window.mslm.run('mslm-security-status', [])`.

## Tests
`bash tests/test_security.sh`: sysctl syntax and no risky keys, `visudo -cf` on the sudo file, no NOPASSWD, NetworkManager file parses, firewall setup on a fake root (twice), preset, and the status command in six cases with fake `systemctl`, `ss`, `findmnt`, `lsblk`, `uname`.

## Installer steps (Calamares)
In the target after packages: `mslm-firewall-setup` and `mslm-auth-setup` (both safe to run twice). Add `ufw` to the package list. ISO release note: publish `sha256sum` output and a GPG signature (`gpg --detach-sign`) next to each ISO.

## Not built, on hold (could break boot or drivers, or needs a decision)
LUKS disk encryption in Calamares, AppArmor, kernel lockdown or module-signing parameters (break NVIDIA/DKMS), USBGuard, DNS over TLS, silent auto-install of updates (the build team: updates are by user choice, with a snapshot first).

## VM test (before anyone calls this working)
1. Install in a VM. `sudo ufw status` shows active, deny incoming. `ss -tuln` shows nothing on the network.
2. `sysctl kernel.kptr_restrict` is 2. Flatpak apps and the browser still start.
3. `sudo -l` asks for the password. `mslm-security-status --text` matches reality.
4. Wi-Fi connects. `nmcli -f 802-11-wireless.cloned-mac-address connection show <name>` shows the stable setting.
Original, CC0.
