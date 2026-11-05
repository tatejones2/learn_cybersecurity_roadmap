#!/usr/bin/env bash
#
# daily-report.sh — morning security summary for your droplet (Module 09)
#
# Usage:   sudo ./daily-report.sh
# Schedule (runs 07:00 daily) with a systemd timer or cron, e.g. crontab -e:
#   0 7 * * * /path/to/daily-report.sh | mail -s "Droplet security report" you@example.com
#
# READ-ONLY. Summarizes the last 24h: SSH auth, sudo use, bans, new accounts,
# listening ports, and disk. The goal is a glance that tells you "normal" or "look closer".

set -uo pipefail
section() { printf '\n\033[1;36m== %s ==\033[0m\n' "$1"; }

if [[ $EUID -ne 0 ]]; then echo "Run with sudo: sudo $0" >&2; exit 1; fi

since="24 hours ago"
echo "Daily security report  $(date -u +%FT%TZ)  host=$(hostname)  window: last 24h"

section "SSH: failed vs accepted logins"
# Count the two outcomes. A pile of 'Failed' is normal bot noise; any unexpected
# 'Accepted' is what you actually scrutinize.
failed=$(journalctl -u ssh --since "$since" 2>/dev/null | grep -c "Failed password")
accepted=$(journalctl -u ssh --since "$since" 2>/dev/null | grep -c "Accepted")
echo "  Failed password attempts : $failed"
echo "  Accepted logins          : $accepted"

section "SSH: who logged in successfully (verify you recognize these)"
journalctl -u ssh --since "$since" 2>/dev/null \
  | grep "Accepted" \
  | sed -E 's/.*Accepted (\S+) for (\S+) from (\S+).*/  \2 via \1 from \3/' \
  | sort | uniq -c | sort -rn

section "Top 10 source IPs by failed attempts (the Module 02 pipeline)"
# grep extract IPs -> sort -> count -> sort by count desc -> top 10
journalctl -u ssh --since "$since" 2>/dev/null | grep "Failed password" \
  | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' \
  | sort | uniq -c | sort -rn | head | sed 's/^/  /'

section "fail2ban: currently banned"
if command -v fail2ban-client >/dev/null; then
  for jail in $(fail2ban-client status 2>/dev/null | sed -n 's/.*Jail list:\s*//p' | tr ',' ' '); do
    banned=$(fail2ban-client status "$jail" 2>/dev/null | sed -n 's/.*Currently banned:\s*//p')
    echo "  $jail: ${banned:-0} banned"
  done
else
  echo "  fail2ban not installed"
fi

section "sudo commands run in the window"
# Prefer auditd if present (richer); fall back to the auth log.
if command -v ausearch >/dev/null; then
  ausearch -m USER_CMD -i --start recent 2>/dev/null | grep -i "cmd=" | sed 's/^/  /' | tail -20
else
  grep "sudo:.*COMMAND" /var/log/auth.log 2>/dev/null | tail -20 | sed 's/^/  /'
fi

section "Accounts & integrity"
echo "  UID-0 accounts (expect only root):"
awk -F: '$3==0{print "    "$1}' /etc/passwd
echo "  Human accounts (UID>=1000):"
awk -F: '$3>=1000 && $3<65534 {print "    "$1}' /etc/passwd

section "Listening sockets right now"
ss -tulpn 2>/dev/null | sed 's/^/  /'

section "Disk & pending updates"
df -h / | sed 's/^/  /'
updates=$(apt list --upgradable 2>/dev/null | grep -c upgradable || true)
echo "  Packages upgradable: $updates   (run: sudo apt update && sudo apt upgrade)"

echo
echo "Report complete. Baseline these numbers so deviations stand out tomorrow."
