# 10 — Incident Response & Forensics (Command Deep-Dive)

What to do when (not if) something goes wrong. A plan written calmly now beats improvising at 3am. Every triage and containment command is explained, in the order you'd actually run them.

---

## The IR lifecycle (NIST SP 800-61)

1. **Preparation** — tooling, logging, backups, contacts, runbooks (do this *now*).
2. **Detection & Analysis** — is it real? how bad? what's affected?
3. **Containment** — stop the bleeding (isolate host, block IP, disable account).
4. **Eradication** — remove the cause (malware, backdoor, the vuln).
5. **Recovery** — restore from known-good, verify, monitor closely.
6. **Lessons Learned** — a blameless postmortem; fix what allowed it.

**Order of volatility** — collect most-fleeting evidence first: RAM & processes → network connections → disk → logs/backups. Powering off destroys memory evidence, so capture live state *before* you reboot or rebuild.

**Golden rule for a confirmed root compromise:** you can rarely be certain you removed everything, so **rebuild from a known-good image** (this is why snapshots and infrastructure-as-code matter). Clean-in-place only for low-confidence, low-impact cases.

---

## 1. Triage — the first 10 minutes (read live state before touching anything)

Run these in order; they go from most-volatile to least. Capture output to a file as you go (see `scripts/ir-collect.sh`).

```bash
w                       # who's logged in RIGHT NOW + what they're running
who -a                  # logins with more detail
last -n 30              # recent login history (who/where/when) — spot unfamiliar IPs
lastb -n 30             # recent FAILED logins (b = bad) — brute-force context
```
```bash
sudo ss -tunp           # current network connections + owning process
     # look for: established connections to unknown IPs, listeners you didn't start (a bind shell)
sudo lsof -i            # same idea, file-centric: every process touching the network
```
```bash
ps auxf                 # full process tree — anything running from /tmp, /dev/shm, odd names, or as the wrong user?
     # a shell whose PARENT is a web server (nginx→bash) screams command injection
sudo ls -lat /proc/<pid>/exe   # for a suspect PID, where's its binary really? (deleted binary = very suspicious)
sudo cat /proc/<pid>/cmdline | tr '\0' ' '   # the exact command line (null-separated, so translate to spaces)
```
```bash
# Persistence & accounts
awk -F: '$3==0{print $1}' /etc/passwd          # rogue UID-0 accounts
sudo find /etc/cron* /var/spool/cron -type f -mmin -1440   # cron files changed in last 24h (-mmin minutes)
for u in $(cut -d: -f1 /etc/passwd); do sudo crontab -u "$u" -l 2>/dev/null && echo "^ $u"; done
for h in /home/* /root; do echo "== $h =="; sudo cat "$h/.ssh/authorized_keys" 2>/dev/null; done  # planted keys?
sudo ls -lat /etc | head        # most-recently-changed configs (-t sort by time)
```
```bash
# Recent file activity across the system
sudo find / -xdev -mmin -120 -type f 2>/dev/null | grep -vE '^/(proc|sys|run)'   # files modified in last 2h
```
Read everything asking one question: **"is this part of my baseline (Module 00), or new?"** That's why the baseline mattered.

---

## 2. Containment — stop the bleeding (after you've captured evidence)

```bash
sudo ufw deny from 198.51.100.9                 # block an attacker IP at the host firewall
sudo fail2ban-client set sshd banip 198.51.100.9
sudo usermod -L compromised_user                # -L lock the account's password (can't authenticate)
sudo pkill -u compromised_user                  # kill all their running processes
sudo ss -K dst 198.51.100.9                     # -K kill existing sockets to that IP (drops a live C2 session)
```
For a serious incident, the cleanest containment is at the **cloud** layer: snapshot the droplet for evidence, then apply a DigitalOcean Cloud Firewall that denies all inbound except your IP (Module 11) — the host is isolated but still alive for investigation.

**Don't** immediately `rm` malware or power off: you destroy evidence and tip off the attacker. Capture first (section 1 + `ir-collect.sh`), then contain.

---

## 3. Evidence handling (chain of custody)

```bash
# Hash anything you collect so you can prove it wasn't altered later
sha256sum suspicious_binary >> evidence/hashes.txt
# Record WHO did WHAT and WHEN
echo "$(date -u +%FT%TZ) tate: collected process list" >> evidence/log.txt
cp -a /var/log/ evidence/logs/        # -a = archive: preserve timestamps/permissions/ownership
```
- `date -u +%FT%TZ` — UTC ISO-8601 timestamp (unambiguous across timezones).
- `-a` on `cp` preserves metadata, which is itself evidence (mtimes tell a story).
Work on **copies**; never analyze on the live original if you can avoid it.

---

## 4. Recovery

- Rebuild from a pre-incident snapshot or a fresh image + your `harden.sh`.
- **Rotate every credential** the box could have touched: SSH keys, API tokens, DB passwords, app secrets (compromised = assume leaked).
- Patch the vulnerability that allowed entry *before* going back online, or you'll be reinfected.
- Watch the rebuilt host closely with your Module 09 tooling for a while.

---

## Labs

### Lab 10.1 — Write your IR runbook
Create `notes/10-ir-runbook.md`: your contacts, where backups/snapshots live, how to snapshot, the section-1 triage commands in order, and a decision tree (when do you rebuild vs clean?). A runbook written calmly is worth 10× one written mid-panic.

### Lab 10.2 — Tabletop exercise (no commands, pure reasoning)
Scenario: "fail2ban stopped logging; you see an SSH `Accepted` from an unknown country and a new `/etc/cron.d/` file." Walk all six IR phases in writing — what you check, in what order, and why. This is exactly how real IR interviews probe you.

### Lab 10.3 — Evidence-collection script
This repo ships `scripts/ir-collect.sh`: it captures processes, connections, logins, listening ports, cron, recent file changes, and hashes of key configs into a timestamped folder. Read it, run it on a lab droplet, and inspect the output folder.

### Lab 10.4 — Break and restore (the capstone drill)
On a **lab** droplet: snapshot, then plant a benign "compromise" (add a UID-0 user, a `/etc/cron.d/` job that curls a URL, an extra authorized_key). Detect it with Module 09 tooling, run `ir-collect.sh`, work all six phases, then restore from the clean snapshot. **Time yourself** and write it up.

### Lab 10.5 — Blameless postmortem
After 10.4, write a one-page postmortem in `notes/`: timeline, what happened, how you detected it, root cause, and what you'd change so it can't recur. "Blameless" = focus on the system/process, not fault — it's how good teams actually learn. This is a genuinely hireable deliverable.

## Check Yourself
- [ ] Name the six IR phases in order.
- [ ] Why collect RAM/process/network state before powering off? What's "order of volatility"?
- [ ] Give three triage commands and exactly what you're looking for in each.
- [ ] Why capture evidence before containing/removing malware?
- [ ] When do you rebuild vs clean-in-place, and why rotate credentials either way?
- [ ] What makes a postmortem "blameless," and why does that produce better security?
