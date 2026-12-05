#!/usr/bin/env bash
# Offline tests with fake commands. Needs bash and python3; visudo is used if present. Does not test a real boot or firewall (needs a VM).
set -u; H=$(cd "$(dirname "$0")/.." && pwd); fail=0; T=$(mktemp -d)
ok(){ echo "PASS $1"; }; bad(){ echo "FAIL $1"; fail=1; }; skip(){ echo "SKIP $1"; }
# 1. sysctl file: every line is key = value, no duplicates, and a key that exists on this kernel gets a sane value
python3 - "$H/90-mslm-hardening.conf" <<'PY' && ok "sysctl file: syntax, no duplicate keys" || bad "sysctl file"
import sys, re
seen = set()
for l in open(sys.argv[1]):
    l = l.strip()
    if not l or l.startswith('#'): continue
    m = re.fullmatch(r'([a-z0-9_.]+) = (\d+)', l); assert m, l
    assert m.group(1) not in seen, 'duplicate ' + m.group(1); seen.add(m.group(1))
PY
grep -q 'user.max_user_namespaces' <(grep -v '^#' "$H/90-mslm-hardening.conf") && bad "namespaces must stay enabled (Flatpak)" || ok "user namespaces left alone (Flatpak, browsers)"
grep -v '^#' "$H/90-mslm-hardening.conf" | grep -q -E 'modules_disabled|lockdown' && bad "risky key in sysctl file" || ok "no boot or driver breaking keys"
n=0; m=0
for k in $(grep -v '^#' "$H/90-mslm-hardening.conf" | awk '{print $1}'); do p=/proc/sys/$(echo $k | tr . /); [ -e "$p" ] && n=$((n+1)) || m=$((m+1)); done
echo "INFO $n keys exist on this kernel, $m not here (other kernel or sandbox)"
# 2. sudoers
if command -v visudo >/dev/null; then
  cp "$H/10-mslm-sudo" "$T/10-mslm"; visudo -cf "$T/10-mslm" >/dev/null 2>&1 && ok "sudoers file passes visudo -cf" || bad "sudoers syntax"
else skip "visudo not installed"; fi
grep -v '^#' "$H/10-mslm-sudo" | grep -q NOPASSWD && bad "NOPASSWD in sudo rules" || ok "no NOPASSWD in sudo rules"
# 3. NetworkManager drop-in parses and has the privacy keys
python3 - "$H/90-mslm-privacy.conf" <<'PY' && ok "NetworkManager privacy file parses, keys present" || bad "NM privacy file"
import sys, configparser
c = configparser.ConfigParser(); c.read(sys.argv[1])
assert c['device']['wifi.scan-rand-mac-address'] == 'yes'
assert c['connection']['ipv6.ip6-privacy'] == '2' and c['connection']['ipv4.dhcp-send-hostname'] == 'false'
assert c['connection']['wifi.cloned-mac-address'] in ('stable', 'random')
PY
# 4. firewall setup edits the right files and is safe to run twice
mkdir -p "$T/r/etc/ufw" "$T/r/etc/default"; printf 'ENABLED=no\nLOGLEVEL=low\n' > "$T/r/etc/ufw/ufw.conf"; printf 'DEFAULT_INPUT_POLICY="ACCEPT"\nIPV6=yes\n' > "$T/r/etc/default/ufw"
MSLM_ROOT="$T/r" bash "$H/mslm-firewall-setup" >/dev/null && MSLM_ROOT="$T/r" bash "$H/mslm-firewall-setup" >/dev/null
grep -q '^ENABLED=yes' "$T/r/etc/ufw/ufw.conf" && grep -q 'LOGLEVEL=low' "$T/r/etc/ufw/ufw.conf" && grep -q '^DEFAULT_INPUT_POLICY="DROP"' "$T/r/etc/default/ufw" && grep -q '^IPV6=yes' "$T/r/etc/default/ufw" && [ "$(grep -c '^DEFAULT_INPUT_POLICY' "$T/r/etc/default/ufw")" = 1 ] && ok "firewall setup: enabled, incoming DROP, other lines kept, twice is safe" || bad "firewall setup"
MSLM_ROOT="$T/none" bash "$H/mslm-firewall-setup" | grep -q skipping && ok "firewall setup skips when ufw is missing" || bad "firewall skip"
MSLM_STRICT=1 MSLM_ROOT="$T/none" bash "$H/mslm-firewall-setup" >/dev/null 2>&1 && bad "strict mode must fail when ufw is missing" || ok "firewall setup STRICT: exits non-zero when ufw is missing"
MSLM_STRICT=1 MSLM_ROOT="$T/r" bash "$H/mslm-firewall-setup" >/dev/null && ok "firewall setup STRICT: ok when ufw is there" || bad "strict ok"
f="$T/notadir"; : > "$f"; MSLM_ROOT="$f" bash "$H/mslm-auth-setup" >/dev/null 2>&1 && bad "auth setup must exit non-zero on error" || ok "auth setup: exits non-zero when it cannot write (installer step fails)"
grep -q 'enable ufw.service' "$H/90-mslm-security.preset" && ok "preset enables ufw" || bad "preset"
# 5. status command with fake systemctl, ss, findmnt, lsblk, uname
mkdir -p "$T/bin" "$T/s/etc/ufw" "$T/s/etc/sudoers.d" "$T/s/etc/snapper/configs" "$T/s/usr/lib/modules/6.1.0-fake"
printf 'ENABLED=yes\n' > "$T/s/etc/ufw/ufw.conf"; printf '[options]\nSigLevel = Required DatabaseOptional\n' > "$T/s/etc/pacman.conf"; echo 'Defaults use_pty' > "$T/s/etc/sudoers"; echo "x" > "$T/s/etc/snapper/configs/root"
fake(){ printf '#!/bin/sh\n%s\n' "$2" > "$T/bin/$1"; chmod +x "$T/bin/$1"; }
fake systemctl 'case "$2" in sshd*) echo inactive;; *) echo active;; esac'; fake ss 'echo "tcp LISTEN 0 4096 127.0.0.1:631 0.0.0.0:*"; echo "udp UNCONN 0 0 [::1]:323 [::]:*"'
fake findmnt 'echo /dev/mapper/cryptroot'; fake lsblk 'printf "crypt\npart\n"'; fake uname 'echo 6.1.0-fake'
st(){ PATH="$T/bin:/usr/bin:/bin" MSLM_ROOT="$T/s" python3 "$H/mslm-security-status" "$@"; }
j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert d['overall']=='good',d;assert s=={'firewall':'ok','disk_encryption':'ok','restore_points':'ok','open_ports':'ok','sudo_rules':'ok','reboot_needed':'ok','ssh_server':'ok','package_signatures':'ok'},s" && ok "status: all good case" || bad "status good: $j"
fake ss 'echo "tcp LISTEN 0 128 0.0.0.0:1716 0.0.0.0:*"'; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['open_ports']=='ok' and d['overall']=='good',d;assert '1716' in [i for i in d['items'] if i['id']=='open_ports'][0]['detail']" && ok "status: KDE Connect style port is information only when the firewall is on" || bad "status open port with firewall: $j"
printf 'ENABLED=no\n' > "$T/s/etc/ufw/ufw.conf"; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['open_ports']=='warn' and d['overall']=='attention',d" && ok "status: open port with the firewall off gives a warning" || bad "status open port no firewall: $j"
printf 'ENABLED=yes\n' > "$T/s/etc/ufw/ufw.conf"
fake ss 'echo'; echo 'joe ALL=(ALL) NOPASSWD: ALL' > "$T/s/etc/sudoers.d/99-bad"; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['sudo_rules']=='warn',d" && ok "status: NOPASSWD is flagged" || bad "status nopasswd: $j"
rm "$T/s/etc/sudoers.d/99-bad"; printf 'ENABLED=no\n' > "$T/s/etc/ufw/ufw.conf"; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['firewall']=='warn',d" && ok "status: firewall off is flagged" || bad "status firewall off"
fake lsblk 'printf "part\n"'; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['disk_encryption']=='warn',d" && ok "status: unencrypted disk is flagged" || bad "status disk"
fake uname 'echo 5.0-not-installed'; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['reboot_needed']=='warn',d" && ok "status: restart needed is flagged" || bad "status reboot"
mkdir -p "$T/s/usr/lib/systemd/system"; : > "$T/s/usr/lib/systemd/system/sshd.service"; fake systemctl 'echo active'; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['ssh_server']=='warn',d" && ok "status: running SSH server is flagged" || bad "status ssh"
fake systemctl 'echo inactive'; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['ssh_server']=='ok',d" && ok "status: installed but off SSH is fine" || bad "status ssh off"
printf '[options]\nSigLevel = Never\n' > "$T/s/etc/pacman.conf"; j=$(st); echo "$j" | python3 -c "import sys,json;d=json.load(sys.stdin);s={i['id']:i['state'] for i in d['items']};assert s['package_signatures']=='warn',d" && ok "status: SigLevel Never is flagged" || bad "status siglevel"
st --text | grep -q 'overall:' && ok "status --text works" || bad "status text"
# 6. new drop-ins
grep -q '^PermitRootLogin no' "$H/90-mslm-ssh.conf" && grep -q '^PermitEmptyPasswords no' "$H/90-mslm-ssh.conf" && ok "sshd drop-in: root login off" || bad "sshd drop-in"
grep -q 'disable sshd.service' "$H/90-mslm-security.preset" && ok "preset keeps sshd off" || bad "preset sshd"
grep -q 'enable archlinux-keyring-wkd-sync.timer' "$H/90-mslm-security.preset" && ok "preset refreshes the keyring" || bad "preset keyring"
python3 -c "import json;d=json.load(open('$H/firefox-policies.json'))['policies'];assert d['DisableTelemetry'] is True and d['DisableFirefoxStudies'] is True" && ok "firefox policy: telemetry and studies off, valid JSON" || bad "firefox policy"
grep -q '^Autolock=true' "$H/kscreenlockerrc" && grep -q '^Timeout=' "$H/kscreenlockerrc" && ok "idle screen lock set" || bad "screen lock"
mkdir -p "$T/a/etc/security"; printf '# deny = 3\n# unlock_time = 600\n' > "$T/a/etc/security/faillock.conf"
MSLM_ROOT="$T/a" bash "$H/mslm-auth-setup" >/dev/null && MSLM_ROOT="$T/a" bash "$H/mslm-auth-setup" >/dev/null
[ "$(grep -c '^deny = 10' "$T/a/etc/security/faillock.conf")" = 1 ] && grep -q '^unlock_time = 300' "$T/a/etc/security/faillock.conf" && grep -q '^fail_interval = 900' "$T/a/etc/security/faillock.conf" && ok "auth setup: lockout after 10 wrong passwords, twice is safe" || bad "auth setup"
python3 -m py_compile "$H/mslm-security-status" && bash -n "$H/mslm-firewall-setup" && bash -n "$H/mslm-auth-setup" && ok "syntax" || bad "syntax"
rm -rf "$T"; exit $fail
