# 09 — Logging, Monitoring & Detection

If you can't see an attack, you can't stop it or learn from it. This is the heart of "blue team" work.

## Concepts

- **Logging** — recording what happened.
- **Monitoring** — watching logs/metrics over time.
- **Detection** — turning signals into alerts ("someone logged in as root at 3am from a new country").
- **SIEM** — a system that centralizes logs and runs detection rules (Wazuh, Elastic, Splunk).
- **Signatures vs anomalies** — known-bad patterns vs "different from normal."
- **IOC** (Indicator of Compromise) — an artifact that suggests a breach (bad IP, hash, filename).

### What's worth logging
Auth events, sudo use, new users, service restarts, firewall drops, web 4xx/5xx spikes, file changes in `/etc`, outbound connections to odd places.

### The detection mindset
1. Know **normal** (your Module 00 baseline).
2. Collect signals.
3. Write rules for **deviations from normal**.
4. Alert, triage, tune out noise, repeat.

## Tools on your droplet

### journald
```bash
sudo journalctl -u ssh --since "1 hour ago"
sudo journalctl -p err --since today        # errors only
sudo journalctl -f                           # live follow
journalctl --disk-usage
```

### auditd — kernel-level audit trail
```bash
sudo apt install auditd
# Watch a sensitive file:
sudo auditctl -w /etc/passwd -p wa -k passwd_changes
sudo auditctl -w /etc/ssh/sshd_config -p wa -k sshd_config
# Later, review:
sudo ausearch -k passwd_changes
sudo aureport --auth
```
Persist rules in `/etc/audit/rules.d/`.

### File Integrity Monitoring (AIDE)
```bash
sudo apt install aide
sudo aideinit                       # build baseline DB
sudo aide --check                   # detect changes since baseline
```

### Wazuh (full SIEM/HIDS) — stretch goal
A single-node Wazuh install turns your droplet into a real detection platform: log analysis, FIM, rootkit checks, a dashboard, and alerting. Run it in Docker on a lab droplet with enough RAM (≥ 4 GB). https://documentation.wazuh.com

## Detection recipes

```bash
# Top SSH attackers today
sudo journalctl -u ssh --since today | grep "Failed password" \
  | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c | sort -rn | head

# Successful logins (did any succeed that shouldn't have?)
sudo journalctl -u ssh | grep "Accepted"

# Sudo usage
sudo grep "sudo:.*COMMAND" /var/log/auth.log | tail

# nginx: sudden spike of 404s (possible scanning)
sudo awk '$9==404' /var/log/nginx/access.log | wc -l
```

## Labs

### Lab 9.1 — Set up auditd watches
Add watches for `/etc/passwd`, `/etc/sudoers`, `/etc/ssh/sshd_config`. Then make a benign change and confirm `ausearch` catches it. Save rules persistently.

### Lab 9.2 — Baseline with AIDE, then detect tampering
Build the AIDE DB, add a file to `/etc`, run `aide --check`, confirm it's flagged. This is how you'd catch a backdoor.

### Lab 9.3 — Write a daily detection script
`scripts/daily-report.sh`: counts failed/accepted SSH logins, lists new sudo commands, flags any new UID-0 account, and emails or prints a summary. Schedule it with cron/systemd-timer.

### Lab 9.4 — Simulate and detect
From your laptop, generate a burst of failed SSH logins against your lab droplet (wrong password a few times). Confirm it shows in journald, triggers fail2ban, and appears in your Lab 9.3 report. You just closed the loop: attack → log → detect → respond.

### Lab 9.5 — Stand up Wazuh (optional)
Deploy single-node Wazuh, enroll your droplet as an agent, and watch real alerts populate the dashboard.

## Check Yourself
- [ ] Why is a baseline of "normal" a prerequisite for detection?
- [ ] What does auditd give you that journald doesn't?
- [ ] How would you detect a newly added backdoor user?
- [ ] What's a SIEM and what problem does it solve?
