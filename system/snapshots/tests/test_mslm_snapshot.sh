#!/usr/bin/env bash
# Offline tests with fake stat, snapper and findmnt. Needs bash, python3. Does not test a real rollback (needs a VM).
set -u; H=$(cd "$(dirname "$0")/.." && pwd); S="$H/mslm-snapshot"; fail=0; T=$(mktemp -d)
ok(){ echo "PASS $1"; }; bad(){ echo "FAIL $1"; fail=1; }
mkdir -p "$T/bin" "$T/nobin"
cat > "$T/bin/stat" <<'P'
#!/bin/sh
echo "${FAKE_FS:-btrfs}"
P
cat > "$T/bin/snapper" <<'P'
#!/bin/sh
case "$*" in
 *"list --columns number"*) printf 'Number\n------\n0\n1\n2\n' ;;
 *create*) [ "${FAKE_SNAPPER_FAIL:-0}" = 1 ] && exit 1; echo 3 ;;
 *) exit 0 ;;
esac
P
chmod +x "$T/bin/"*
export MSLM_SNAPSHOT_FAILMARK="$T/failed"
touch "$T/conf"; export MSLM_SNAPPER_CONF="$T/conf"
run(){ PATH="$T/bin:/usr/bin:/bin" "$@"; }
# no registered snapper config (unsupported by design): exit 0 and NO marker
rm -f "$T/failed"; MSLM_SNAPPER_CONF="$T/no-such-conf" run bash "$S" pre-update; [ $? -eq 0 ] && [ ! -e "$T/failed" ] && ok "no snapper config: exit 0, no marker" || bad "no snapper config"
# pre-update: always exit 0
run bash "$S" pre-update; [ $? -eq 0 ] && [ ! -e "$T/failed" ] && ok "pre-update ok: exit 0, no marker" || bad "pre-update ok"
FAKE_SNAPPER_FAIL=1 run bash "$S" pre-update; [ $? -eq 0 ] && [ -e "$T/failed" ] && ok "snapper fails: still exit 0, marker set" || bad "snapper fails"
# snapper missing: no snapper in PATH (only stat)
mkdir -p "$T/only"; cp "$T/bin/stat" "$T/only/stat"; rm -f "$T/failed"
PATH="$T/only:/usr/bin:/bin" bash -c "command -v snapper >/dev/null" && echo "(host has snapper; skipping missing-snapper test)" || { PATH="$T/only:/usr/bin:/bin" bash "$S" pre-update; [ $? -eq 0 ] && [ -e "$T/failed" ] && ok "no snapper: exit 0, marker set" || bad "no snapper"; }
FAKE_FS=ext2/ext3 run bash "$S" pre-update; [ $? -eq 0 ] && ok "not btrfs: pre-update exits 0" || bad "pre-update not btrfs"
# status
o=$(FAKE_FS=ext2/ext3 run bash "$S" status); echo "$o" | grep -q '"supported":false' && ok "status not btrfs: $o" || bad "status not btrfs: $o"
rm -f "$T/failed"; o=$(run bash "$S" status); [ "$o" = '{"supported":true,"last_failed":false,"count":3}' ] && ok "status btrfs: $o" || bad "status btrfs: $o"
touch "$T/failed"; o=$(run bash "$S" status); echo "$o" | grep -q '"last_failed":true' && ok "status shows last_failed" || bad "status last_failed: $o"
# rollback refuses bad input
for a in "abc" "0" "1 2" "" "-1" "1;ls" "5"; do
  out=$(run bash "$S" rollback $a 2>&1); rc=$?
  [ $rc -ne 0 ] && ok "rollback '$a' refused" || bad "rollback '$a' not refused: $out"
done
out=$(run bash "$S" rollback 5 2>&1); echo "$out" | grep -q "must run as root" && ok "rollback needs root" || bad "root check: $out"
FAKE_FS=ext2/ext3 run bash "$S" rollback 1 >/dev/null 2>&1; [ $? -ne 0 ] && ok "rollback on non-btrfs refused" || bad "rollback non-btrfs"
# setup script skips on non-btrfs
FAKE_FS=ext2/ext3 run bash "$H/mslm-snapshot-setup" | grep -q skipping && ok "setup skips on non-btrfs" || bad "setup skip"
# static checks
python3 -c "import xml.dom.minidom,sys;xml.dom.minidom.parse('$H/org.mslm.snapshot.policy')" && ok "polkit policy is valid XML" || bad "polkit xml"
grep -q 'auth_admin' "$H/org.mslm.snapshot.policy" && ! grep -q 'allow_active>yes' "$H/org.mslm.snapshot.policy" && ok "polkit asks for the admin password" || bad "polkit auth"
grep -q 'AbortOnFail' "$H/00-mslm-snapshot.hook" && bad "hook can block updates" || ok "hook does not abort updates"
grep -q 'NUMBER_LIMIT="10"' "$H/root.snapper-config" && grep -q 'TIMELINE_CREATE="no"' "$H/root.snapper-config" && ok "snapper config: 10 numbered, no timeline" || bad "snapper config"
bash -n "$S" && bash -n "$H/mslm-snapshot-setup" && ok "bash syntax" || bad "bash syntax"
rm -rf "$T"; exit $fail
