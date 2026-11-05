#!/usr/bin/env bash
#
# ir-collect.sh — incident-response live evidence collection (Module 10)
#
# Usage:   sudo ./ir-collect.sh
# Captures volatile + persistence state into a timestamped folder, most-volatile
# first (order of volatility), and hashes everything collected for chain-of-custody.
#
# IMPORTANT: run this BEFORE you contain/clean/reboot — rebooting destroys RAM and
# live network state. It is READ-ONLY toward the system; it only writes into ./ir-<stamp>/.

set -uo pipefail
if [[ $EUID -ne 0 ]]; then echo "Run with sudo: sudo $0" >&2; exit 1; fi

stamp=$(date -u +%Y%m%dT%H%M%SZ)
dir="ir-${stamp}"
mkdir -p "$dir"
log() { echo "$(date -u +%FT%TZ) $*" >> "$dir/collection.log"; }   # audit trail of what WE did

echo "Collecting incident evidence into $dir/ ..."
log "collection started by $(whoami) on $(hostname)"

# --- 1. most volatile: processes & memory-ish state ---------------------------
ps auxf                        > "$dir/01-processes.txt"      2>&1   # full process tree
ps -eo pid,ppid,user,etime,cmd > "$dir/01-processes-wide.txt" 2>&1   # start times & parents
log "captured process list"

# --- 2. network state (connections drop the moment you reboot) ----------------
ss -tunap                      > "$dir/02-sockets.txt"        2>&1   # all sockets + process
ss -tunap state established    > "$dir/02-established.txt"    2>&1   # live connections (C2?)
lsof -i                        > "$dir/02-lsof-net.txt"       2>&1 || true
ip addr                        > "$dir/02-ip-addr.txt"        2>&1
ip route                       > "$dir/02-ip-route.txt"       2>&1
ip neigh                       > "$dir/02-arp.txt"            2>&1
log "captured network state"

# --- 3. sessions & login history ----------------------------------------------
{ echo "### w";    w;        echo; echo "### who -a"; who -a;
  echo "### last"; last -n 50; echo; echo "### lastb (failed)"; lastb -n 50; } \
  > "$dir/03-logins.txt" 2>&1
log "captured login/session state"

# --- 4. persistence & accounts ------------------------------------------------
cp -a /etc/passwd /etc/group "$dir/" 2>/dev/null
cp -a /etc/shadow "$dir/04-shadow.txt" 2>/dev/null          # root-only; sensitive — keep evidence dir locked down
awk -F: '$3==0{print $1}' /etc/passwd > "$dir/04-uid0-accounts.txt"
{ for u in $(cut -d: -f1 /etc/passwd); do
    j=$(crontab -u "$u" -l 2>/dev/null) && { echo "### $u"; echo "$j"; }
  done; } > "$dir/04-user-crontabs.txt" 2>&1
cp -a /etc/crontab "$dir/04-etc-crontab.txt" 2>/dev/null
ls -la /etc/cron.d/ /etc/cron.*/ > "$dir/04-cron-dirs.txt" 2>&1
systemctl list-timers --all --no-pager > "$dir/04-timers.txt" 2>&1
systemctl list-unit-files --state=enabled --no-pager > "$dir/04-enabled-services.txt" 2>&1
{ for home in /root /home/*; do
    f="$home/.ssh/authorized_keys"; [[ -f "$f" ]] && { echo "### $f"; cat "$f"; }
  done; } > "$dir/04-authorized-keys.txt" 2>&1
find / -xdev -perm -4000 -type f 2>/dev/null > "$dir/04-suid-binaries.txt"
log "captured persistence & account state"

# --- 5. recent file changes & logs (least volatile) ---------------------------
find / -xdev -mmin -240 -type f 2>/dev/null | grep -vE '^/(proc|sys|run)' \
  > "$dir/05-recent-files-4h.txt"                       # files changed in last 4 hours
journalctl --since "6 hours ago" > "$dir/05-journal-6h.txt" 2>&1
cp -a /var/log/auth.log "$dir/05-auth.log" 2>/dev/null || true
cp -a /var/log/syslog   "$dir/05-syslog"   2>/dev/null || true
log "captured recent file changes & logs"

# --- 6. hash everything for chain of custody ----------------------------------
# A verifiable record that the evidence hasn't changed since collection.
( cd "$dir" && find . -type f ! -name 'hashes.sha256' -exec sha256sum {} \; > hashes.sha256 )
log "hashed all collected files (hashes.sha256)"

chmod -R go-rwx "$dir"        # lock the evidence dir to owner only (it contains shadow, keys)
echo "Done. Evidence in: $dir/"
echo "Verify later with:  ( cd $dir && sha256sum -c hashes.sha256 )"
echo "Next: hash any suspicious binaries you find, THEN contain (block IP / lock account)."
