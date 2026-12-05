#!/bin/bash
# MSLM OS post-install check. Run as root in the VM after the first boot of the INSTALLED system. Original, MIT.
#   sudo bash post_install_check.sh [--json]
# Prints PASS / FAIL / SKIP per check. Exit code 0 only when nothing failed. SKIP is not a pass: read the reason.
# Env: MSLM_LIVE_USERS="muslim" (live-session user names to look for; default muslim, set by the live ISO).
json=0; [ "${1:-}" = --json ] && json=1
fails=0; res=()
LIVE_USERS=${MSLM_LIVE_USERS:-"muslim"}   # live session user (uid 1000); the installer must remove it
rec(){ # status name detail
  res+=("$1|$2|$3"); [ "$1" = FAIL ] && fails=$((fails+1))
  [ $json = 1 ] || printf '%-5s %-28s %s\n' "$1" "$2" "$3"
}
have(){ command -v "$1" >/dev/null 2>&1; }
svc(){ # name unit
  if ! have systemctl; then rec SKIP "$1" "systemctl missing"; return; fi
  if ! systemctl cat "$2" >/dev/null 2>&1; then rec FAIL "$1" "$2 is not installed"; return; fi
  en=$(systemctl is-enabled "$2" 2>/dev/null); ac=$(systemctl is-active "$2" 2>/dev/null)
  if [ "$ac" = active ] && { [ "$en" = enabled ] || [ "$en" = static ] || [ "$en" = alias ]; }; then rec PASS "$1" "$2 enabled and active"
  else rec FAIL "$1" "$2 enabled=$en active=$ac"; fi
}
[ "$(id -u)" -eq 0 ] || [ -n "${MSLM_CHECK_ALLOW_NONROOT:-}" ] || { echo "run as root" >&2; exit 2; }
[ -e /run/archiso ] && rec FAIL "installed-system" "this is the live ISO (/run/archiso exists), run it after installing"

svc sddm sddm.service
svc NetworkManager NetworkManager.service

# zram: a zram swap device must be in use
if have swapon; then
  if swapon --noheadings --show=NAME 2>/dev/null | grep -q '^/dev/zram'; then rec PASS "zram" "$(swapon --noheadings --show=NAME,SIZE,PRIO 2>/dev/null | grep zram | head -1 | tr -s ' ')"
  else rec FAIL "zram" "no active zram swap (is zram-generator installed and /etc/systemd/zram-generator.conf present?)"; fi
else rec SKIP "zram" "swapon missing"; fi

svc earlyoom earlyoom.service

# mslm-theme: helper exists and is executable
if have mslm-theme; then rec PASS "mslm-theme" "$(command -v mslm-theme)"; else rec FAIL "mslm-theme" "command not found"; fi

# snapper: only expected on btrfs roots of 40 GB or more
fst=$(findmnt -no FSTYPE / 2>/dev/null); size_gb=$(df -BG --output=size / 2>/dev/null | tail -1 | tr -dc 0-9)
if [ "$fst" != btrfs ]; then rec SKIP "snapper" "root is $fst, not btrfs"
elif [ "${size_gb:-0}" -lt 40 ]; then rec SKIP "snapper" "disk under 40 GB, snapshots are skipped by design"
else
  if [ -f /etc/snapper/configs/root ] && have snapper && snapper -c root list >/dev/null 2>&1; then
    rec PASS "snapper" "config root present, $(snapper -c root list --columns number 2>/dev/null | tail -n +3 | wc -l) snapshot(s)"
  else rec FAIL "snapper" "no working snapper config 'root'"; fi
  findmnt -no OPTIONS / | grep -q 'subvol=/@\(,\|$\)' && rec PASS "btrfs-layout" "root mounted from subvol @" || rec FAIL "btrfs-layout" "root is not mounted from subvol=/@"
  mountpoint -q /.snapshots && rec PASS "snapshots-mount" "/.snapshots mounted" || rec FAIL "snapshots-mount" "/.snapshots not mounted"
fi

# no leftover live user
left=""
for u in $LIVE_USERS; do getent passwd "$u" >/dev/null && left="$left $u"; done
for u in $LIVE_USERS; do [ -e "/etc/sudoers.d/$u" ] && left="$left (sudoers.d/$u)"; [ -d "/home/$u" ] && left="$left (/home/$u)"; done
[ -z "$left" ] && rec PASS "no-live-user" "none of: $LIVE_USERS" || rec FAIL "no-live-user" "found:$left"
if grep -rqsE 'NOPASSWD' /etc/sudoers /etc/sudoers.d 2>/dev/null; then rec FAIL "no-nopasswd-sudo" "NOPASSWD found in sudoers"; else rec PASS "no-nopasswd-sudo" "no NOPASSWD rules"; fi
# The live ISO autologin file must be gone, and no other autologin user may be set.
al=$(cat /etc/sddm.conf /etc/sddm.conf.d/*.conf 2>/dev/null | awk '/^\[/{sec=$0} sec=="[Autologin]" && /^[[:space:]]*User[[:space:]]*=[[:space:]]*[^[:space:]#]/{print; exit}')
if [ -e /etc/sddm.conf.d/autologin.conf ]; then rec FAIL "no-autologin" "/etc/sddm.conf.d/autologin.conf still exists"
elif [ -n "$al" ]; then rec FAIL "no-autologin" "SDDM autologin set: $al"
else rec PASS "no-autologin" "no SDDM autologin"; fi

# ---- Security defaults (package mslm-security, system/security). Checks only; nothing is changed.
svc firewall ufw.service
if have ufw; then ufw status 2>/dev/null | grep -qi '^Status: active' && rec PASS "ufw-status" "ufw reports active" || rec FAIL "ufw-status" "ufw is not active"; else rec FAIL "ufw-status" "ufw not installed"; fi
# sysctl: every key in the MSLM hardening file must have the value set there
sf=/usr/lib/sysctl.d/90-mslm-hardening.conf
if [ ! -f "$sf" ]; then rec FAIL "sysctl-hardening" "$sf missing (mslm-security not installed)"
elif ! have sysctl; then rec SKIP "sysctl-hardening" "sysctl missing"
else
  bad=""; n=0
  while IFS='=' read -r k v; do
    k=$(echo "$k" | tr -d ' '); v=$(echo "$v" | tr -d ' ')
    case "$k" in ''|\#*) continue;; esac
    cur=$(sysctl -n "$k" 2>/dev/null) || continue   # key not on this kernel: not a failure
    n=$((n+1)); [ "$cur" = "$v" ] || bad="$bad $k=$cur(want $v)"
  done < "$sf"
  [ -z "$bad" ] && rec PASS "sysctl-hardening" "$n keys match" || rec FAIL "sysctl-hardening" "differs:$bad"
fi
# sudoers parses
if have visudo; then visudo -c >/dev/null 2>&1 && rec PASS "sudoers-valid" "visudo -c ok" || rec FAIL "sudoers-valid" "visudo -c reports an error"; else rec SKIP "sudoers-valid" "visudo missing"; fi
# TCP ports open to the network: fail only when the firewall is not active. UDP is listed in the detail.
if have ss; then
  tcp=$(ss -H -tln 2>/dev/null | awk '{print $4}' | grep -v -E '^(127\.|\[::1\]|::1|\[::ffff:127\.)' || true)
  udp=$(ss -H -uln 2>/dev/null | awk '{print $4}' | grep -v -E '^(127\.|\[::1\]|::1)' | tr '\n' ' ' || true)
  # A normal KDE desktop listens on some ports (KDE Connect). With the firewall active they are not reachable, so it is only a failure when ufw is not active.
fw=$(ufw status 2>/dev/null | grep -qi '^Status: active' && echo on || echo off)
if [ -z "$tcp" ]; then rec PASS "open-tcp-ports" "none listening on the network (UDP seen: ${udp:-none})"
elif [ "$fw" = on ]; then rec PASS "open-tcp-ports" "listening but blocked by ufw: $(echo $tcp) (UDP seen: ${udp:-none})"
else rec FAIL "open-tcp-ports" "listening and the firewall is not active: $(echo $tcp)"; fi
else rec SKIP "open-tcp-ports" "ss missing"; fi
# SSH server is off
if have systemctl && systemctl cat sshd.service >/dev/null 2>&1; then
  [ "$(systemctl is-active sshd.service 2>/dev/null)" = active ] && rec FAIL "sshd-off" "sshd is running" || rec PASS "sshd-off" "sshd installed but not running"
else rec PASS "sshd-off" "sshd not installed"; fi
# pacman signature checks are not weakened
if grep -v '^[[:space:]]*#' /etc/pacman.conf 2>/dev/null | grep -E 'SigLevel' | grep -q -E 'Never|TrustAll'; then rec FAIL "pacman-signatures" "SigLevel weakened in /etc/pacman.conf"; else rec PASS "pacman-signatures" "SigLevel not weakened"; fi
# lockout after wrong passwords
grep -qE '^deny *= *[1-9]' /etc/security/faillock.conf 2>/dev/null && rec PASS "faillock" "$(grep -E '^deny' /etc/security/faillock.conf | head -1)" || rec FAIL "faillock" "deny is not set in /etc/security/faillock.conf (run mslm-auth-setup)"

if [ $json = 1 ]; then
  python3 - "${res[@]}" <<'PY'
import sys,json
print(json.dumps([dict(zip(("status","check","detail"),r.split("|",2))) for r in sys.argv[1:]],ensure_ascii=False))
PY
fi
[ $json = 1 ] || echo "---- $fails failed"
[ "$fails" -eq 0 ]
