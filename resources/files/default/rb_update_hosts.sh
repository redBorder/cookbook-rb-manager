#!/bin/bash
#
# rb_update_hosts.sh: keeps the cluster names block of /etc/hosts up to date
#
# The names (<service>.service[.<cdomain>] and <node>.node[.<cdomain>]) and their
# addresses come from /etc/redborder/cluster_hosts.json, written by chef-client
# (cookbook rb-manager). Managers that serf reports as not alive are left out of
# the service names, so this script also runs as a serf event handler
# (member-join, member-leave, member-failed, member-reap).
#
# Usage: rb_update_hosts.sh [--check]
#   --check  only check: exit 0 if /etc/hosts is up to date, 1 otherwise
#
# Before each change the previous /etc/hosts is saved in
# /var/lib/redborder/hosts_backup (hosts.1 is the newest, 3 copies are kept)
#
# Managed by chef-client (cookbook rb-manager). Do not edit.
#

MAP_FILE=${RB_CLUSTER_HOSTS:-/etc/redborder/cluster_hosts.json}
HOSTS_FILE=${RB_HOSTS_FILE:-/etc/hosts}
LOCK_FILE=/run/lock/rb_update_hosts.lock
BACKUP_DIR=${RB_HOSTS_BACKUP_DIR:-/var/lib/redborder/hosts_backup}
BACKUP_COPIES=3
BEGIN_MARK='# BEGIN redborder cluster names (managed by rb_update_hosts.sh, do not edit)'
END_MARK='# END redborder cluster names'

check_only=0
[ "x$1" == "x--check" ] && check_only=1

# As a serf handler, the event data comes on stdin: it is not needed
[ -n "$SERF_EVENT" ] && cat > /dev/null

[ -s "$MAP_FILE" ] || exit 0

# Names of the alive members ("null" when serf is not available: no filter)
alive=$(serf members -status alive -format json 2>/dev/null | jq -c '[.members[].name]' 2>/dev/null)
[ -z "$alive" -o "x$alive" == "x[]" ] && alive=null

block=$(jq -r --argjson alive "$alive" --arg bmark "$BEGIN_MARK" --arg emark "$END_MARK" '
  .cdomain as $d | .hostname as $me |
  $bmark,
  (.nodes[] | "\(.ip) \(.name).node \(.name).node.\($d)" + (if .name == $me then "" else " \(.name)" end)),
  (.services | to_entries[] | .key as $svc | .value as $all |
    (if $alive == null then $all
     else [$all[] | select(.node as $n | any($alive[]; . == $n))] end) as $up |
    (if ($up | length) > 0 then $up else $all end)[] |
    "\(.ip) \($svc).service \($svc).service.\($d)"),
  $emark' "$MAP_FILE") || { echo "ERROR: cannot read $MAP_FILE" >&2; exit 2; }

exec 9> "$LOCK_FILE"
flock -w 60 9 || { echo "ERROR: cannot lock $LOCK_FILE" >&2; exit 2; }

tmp_file=$(mktemp "$(dirname "$HOSTS_FILE")/.hosts.XXXXXX") || exit 2
trap 'rm -f "$tmp_file"' EXIT

# Copy /etc/hosts without the previous block and without the names that the
# block defines (as the erchef, s3... lines added during the installation),
# then append the new block
awk -v begin="$BEGIN_MARK" -v end="$END_MARK" -v block="$block" '
  BEGIN {
    n = split(block, lines, "\n")
    for (i = 1; i <= n; i++) {
      if (lines[i] ~ /^#/) continue
      m = split(lines[i], f, /[ \t]+/)
      for (j = 2; j <= m; j++) managed[f[j]] = 1
    }
  }
  $0 == begin { skip = 1; next }
  $0 == end   { skip = 0; next }
  skip        { next }
  /^[ \t]*(#|$)/ { print; next }
  {
    line = $0; comment = ""
    if ((p = index(line, "#")) > 0) { comment = " " substr(line, p); line = substr(line, 1, p - 1) }
    m = split(line, f, /[ \t]+/)
    k = (f[1] == "") ? 2 : 1
    out = f[k]; total = 0; kept = 0
    for (j = k + 1; j <= m; j++) {
      if (f[j] == "") continue
      total++
      if (f[j] in managed) continue
      out = out " " f[j]; kept++
    }
    if (kept == total) { print $0; next }
    if (kept > 0) print out comment
  }
  END { print block }
' "$HOSTS_FILE" > "$tmp_file" || exit 2

if cmp -s "$tmp_file" "$HOSTS_FILE"; then
  exit 0
elif [ $check_only -eq 1 ]; then
  exit 1
fi

# Never write a broken file: the localhost line must still be there
if ! grep -qE '^[[:space:]]*127\.0\.0\.1[[:space:]].*\blocalhost\b' "$tmp_file"; then
  msg="ERROR: the new $HOSTS_FILE has no localhost line, not written (previous copies in $BACKUP_DIR)"
  echo "$msg" >&2
  logger -t rb_update_hosts "$msg" &>/dev/null
  exit 2
fi

# Keep the last copies of the previous file (an empty one is not saved, so that
# it does not push out the good copies)
if [ -s "$HOSTS_FILE" ] && mkdir -p "$BACKUP_DIR"; then
  for ((i = BACKUP_COPIES - 1; i >= 1; i--)); do
    [ -f "$BACKUP_DIR/hosts.$i" ] && mv -f "$BACKUP_DIR/hosts.$i" "$BACKUP_DIR/hosts.$((i + 1))"
  done
  cp -p "$HOSTS_FILE" "$BACKUP_DIR/hosts.1"
fi

chmod 0644 "$tmp_file"
mv -f "$tmp_file" "$HOSTS_FILE" || exit 2
command -v restorecon &>/dev/null && restorecon -F "$HOSTS_FILE" &>/dev/null
logger -t rb_update_hosts "$HOSTS_FILE updated (alive members: $alive)" &>/dev/null
exit 0
