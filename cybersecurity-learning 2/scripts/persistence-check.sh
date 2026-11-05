#!/usr/bin/env bash
#
# persistence-check.sh — compromise-assessment sweep (Module 02/10)
# Looks in the common places attackers hide persistence and prints anything
# worth a human's attention. READ-ONLY: it changes nothing on the system.
#
# Usage:   sudo ./persistence-check.sh
# Why sudo: reading other users' crontabs, authorized_keys, and /etc needs root.
#
# This is a LEARNING tool: each section says what it checks and why it matters.
# Run it once to capture "normal", then re-run later and compare.

set -uo pipefail         # -u: error on unset vars  -o pipefail: a pipe fails if any stage fails
                         # (no -e here: we WANT to continue past individual failing checks)

# --- pretty section headers ---------------------------------------------------
section() { printf '\n\033[1;36m== %s ==\033[0m\n' "$1"; }   # cyan bold header

# --- require root so results are complete ------------------------------------
if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo for complete results: sudo $0" >&2
  exit 1
fi

echo "persistence-check  $(date -u +%FT%TZ)  host=$(hostname)"

section "UID 0 accounts (should be ONLY 'root')"
# Field 3 of /etc/passwd is the UID; anything with 0 has full root power.
awk -F: '$3==0 {print " ", $1}' /etc/passwd

section "Accounts with a real login shell"
# Service accounts should use nologin/false. A daemon account with bash is suspicious.
getent passwd | awk -F: '$7 ~ /(bash|sh|zsh)$/ {printf "  %-20s %s\n", $1, $7}'

section "Accounts with EMPTY passwords (fix immediately if any)"
# Field 2 of /etc/shadow empty = no password required to authenticate.
awk -F: '($2==""){print "  "$1}' /etc/shadow || true

section "Per-user cron jobs"
# Cron is the classic persistence spot: a job that re-opens a backdoor every N minutes.
while IFS=: read -r user _; do
  jobs=$(crontab -u "$user" -l 2>/dev/null)
  [[ -n "$jobs" ]] && { echo "  --- $user ---"; echo "$jobs" | sed 's/^/    /'; }
done < /etc/passwd

section "System cron locations (recently modified first)"
ls -lat /etc/crontab /etc/cron.d/ /etc/cron.*/ 2>/dev/null | sed 's/^/  /'

section "systemd timers (scheduled units)"
systemctl list-timers --all --no-pager 2>/dev/null | sed 's/^/  /'

section "Enabled systemd services (attack surface at boot)"
systemctl list-unit-files --state=enabled --no-pager 2>/dev/null | sed 's/^/  /'

section "SSH authorized_keys for every user (planted keys = backdoor access)"
for home in /root /home/*; do
  akf="$home/.ssh/authorized_keys"
  if [[ -f "$akf" ]]; then
    echo "  --- $akf ---"
    sed 's/^/    /' "$akf"
  fi
done

section "/etc config files changed in the last 7 days"
# A modified sshd_config, passwd, or sudoers you didn't touch is a red flag.
find /etc -mtime -7 -type f 2>/dev/null | sed 's/^/  /'

section "SUID binaries (privilege-escalation surface)"
# Compare this list to scripts' saved baseline; a NEW SUID file is highly suspicious.
find / -xdev -perm -4000 -type f 2>/dev/null | sed 's/^/  /'

section "Listening sockets (what's exposed right now)"
ss -tulpn 2>/dev/null | sed 's/^/  /'

echo
echo "Done. Tip: save a baseline the first time, then diff later runs:"
echo "    sudo $0 > baseline.txt        # once, on a known-good system"
echo "    sudo $0 > today.txt && diff baseline.txt today.txt"
