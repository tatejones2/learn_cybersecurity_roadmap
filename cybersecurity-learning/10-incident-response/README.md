# 10 — Incident Response & Forensics

What to do when (not if) something goes wrong. Having a plan beats improvising at 3am.

## Concepts

### The IR lifecycle (NIST SP 800-61)
1. **Preparation** — tooling, logging, backups, contacts, runbooks (do this *now*).
2. **Detection & Analysis** — is this real? How bad? What's affected?
3. **Containment** — stop the bleeding (isolate the host, block the IP, disable the account).
4. **Eradication** — remove the cause (malware, backdoor, vuln).
5. **Recovery** — restore from known-good, verify, monitor closely.
6. **Lessons Learned** — a blameless postmortem; fix what let it happen.

### Short-term vs long-term containment
Short-term: pull the host off the network. Long-term: patch/rebuild while preserving evidence.

### Order of volatility (collect most-fleeting first)
RAM & running processes → network connections → disk → logs/backups. Powering off destroys memory evidence.

### Evidence handling
- Preserve originals; work on copies.
- Record **timestamps, who did what, and hashes** of collected files (chain of custody).
- Don't tamper with the system before you've captured what you need.

### Rebuild vs clean
For a real compromise with root access, **rebuild from a known-good image**. You can rarely be sure you removed everything. This is why snapshots and infrastructure-as-code matter.

## Triage commands (first 10 minutes)
```bash
w; who                      # who's logged in right now
last -n 30                  # recent logins
sudo ss -tunp               # current network connections
ps auxf                     # process tree — anything weird?
sudo lsof -i                # what's talking to the network
ls -lat /etc | head         # recently changed configs
cat ~/.ssh/authorized_keys  # unexpected keys? (check every user)
sudo journalctl --since "2 hours ago" | less
crontab -l; sudo ls -la /etc/cron.*    # persistence?
awk -F: '$3==0' /etc/passwd            # rogue root accounts
```

## Containment commands
```bash
sudo ufw deny from <bad-ip>
sudo fail2ban-client set sshd banip <bad-ip>
sudo pkill -u <compromised-user>
sudo usermod -L <compromised-user>      # lock account
# Nuclear: snapshot for evidence, then isolate via DO firewall (Module 11)
```

## Labs

### Lab 10.1 — Write your IR runbook
Create `notes/10-ir-runbook.md`: your contacts, where backups live, how to snapshot, the triage commands above, and a decision tree (when do you rebuild vs clean?). A runbook written calmly now is worth 10x one written in a panic.

### Lab 10.2 — Tabletop exercise
Pick a scenario: "fail2ban stopped logging and you see an SSH 'Accepted' from an unknown IP, plus a new cron job." Walk through all six IR phases in writing. What do you check, in what order, and why?

### Lab 10.3 — Practice collection (safe)
On a lab droplet, capture a "snapshot" of state: processes, connections, logins, listening ports, and hashes of key configs, all into a timestamped folder. This is your evidence-collection script — `scripts/ir-collect.sh`.

### Lab 10.4 — Break and restore
Make a deliberate mess on your lab droplet (add a fake backdoor user + cron job). Detect it with your Module 09 tooling, work the IR steps, then restore from a clean snapshot. Time yourself.

### Lab 10.5 — Blameless postmortem
After Lab 10.4, write a one-page postmortem: timeline, what happened, how you detected it, what you'd change. This is a real, hireable deliverable.

## Check Yourself
- [ ] Name the six IR phases in order.
- [ ] Why collect RAM before powering off?
- [ ] When should you rebuild instead of clean?
- [ ] What goes in a chain-of-custody record?
- [ ] Why are postmortems blameless?
