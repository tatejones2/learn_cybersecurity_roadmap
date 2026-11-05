# 09 — Logging, Monitoring & Detection (Command Deep-Dive)

If you can't see an attack, you can't stop it or learn from it. This is the heart of blue-team work. Every `journalctl`, `auditd`, and `aide` command is explained with output you'll actually see.

---

## The detection mindset

1. **Know normal** (your Module 00 baseline).
2. **Collect** signals (logs, audit events, file hashes).
3. **Write rules** for deviations from normal.
4. **Alert, triage, tune out noise, repeat.**

Terms: **logging** = recording events; **monitoring** = watching over time; **detection** = turning signals into alerts; **SIEM** = a system that centralizes logs and runs detection rules (Wazuh, Elastic, Splunk); **IOC** = an artifact suggesting compromise (bad IP, file hash, filename).

---

## 1. `journalctl` — query the systemd journal

The journal is a structured, indexed store — you *query* it, you don't just `grep` a file.
```bash
sudo journalctl -u ssh --since today
```
- `-u ssh` — filter to one unit.
- `--since` / `--until` — time windows: `"today"`, `"1 hour ago"`, `"2026-11-05 08:00"`.
```bash
sudo journalctl -f                         # -f follow (live tail)
sudo journalctl -p err..emerg              # -p priority range (err and worse)
sudo journalctl -k                         # -k kernel messages (dmesg)
sudo journalctl _UID=1000                  # filter by a structured field (this user's events)
sudo journalctl -u ssh -g "Failed|Accepted" -o short-iso   # -g grep within journal; -o ISO timestamps
sudo journalctl --since today -o json | jq 'select(.MESSAGE|test("Failed"))'   # structured querying
```
The win over plain log files: you can filter by unit, user, boot, priority, and time **without regex gymnastics**, because every field is indexed.

---

## 2. `auditd` — kernel-level audit trail (catches what journald doesn't)

`auditd` records syscalls and file access at the kernel level — it sees a file being *read* or *modified* even by root, which service logs won't show.

```bash
sudo apt install auditd audispd-plugins
```
Add watches (rules) — persistently in `/etc/audit/rules.d/hardening.rules`:
```
-w /etc/passwd -p wa -k passwd_changes
-w /etc/shadow -p wa -k shadow_changes
-w /etc/ssh/sshd_config -p wa -k sshd_config
-w /etc/sudoers -p wa -k sudoers_changes
-w /var/www -p wa -k webroot_changes
```
Each rule explained:
- `-w <path>` — **watch** this file/dir.
- `-p wa` — on which permissions: `w` write, `a` attribute change (also `r` read, `x` execute). `wa` = "tell me if it's modified."
- `-k <key>` — a label you'll search by later.

Load and query:
```bash
sudo augenrules --load            # compile rules.d files and load them
sudo auditctl -l                  # list active rules
sudo ausearch -k passwd_changes   # -k = find events with this key
sudo ausearch -k passwd_changes -i # -i = interpret (UIDs→names, syscalls→names) — readable
sudo aureport --auth              # summary report of auth events
sudo aureport -f                  # report of file-access events
```
`ausearch -i -k sshd_config` after you edit sshd_config shows you *who* changed it, *when*, and with *which* process — exactly the evidence you want in an investigation.

---

## 3. `AIDE` — file integrity monitoring (tripwire)

AIDE records a cryptographic baseline of your files, then detects any change.
```bash
sudo apt install aide
sudo aideinit                     # build the baseline DB (hashes every watched file) — takes a while
sudo mv /var/lib/aide/aide.db.new /var/lib/aide/aide.db   # promote the new DB to "the baseline"
sudo aide --check                 # compare current filesystem to the baseline
```
Reading `--check` output:
```
Added entries:            f++++++++++++++++: /etc/cron.d/suspicious
Changed entries:          /etc/passwd
  Size     : 2201  | 2256
  SHA256   : aBc... | XyZ...
```
- **Added** — a new file appeared (a dropped backdoor/cron would show here).
- **Changed** — a watched file's size/hash differs from baseline.
After *legitimate* changes (you patched, you edited a config), re-baseline with `aide --update` and promote the new DB. Otherwise every check is noise.

---

## 4. Detection recipes (apply the Module 02 pipeline)

```bash
# Top SSH attackers today
sudo journalctl -u ssh --since today | grep "Failed password" \
  | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort | uniq -c | sort -rn | head

# Successful logins — did any succeed that SHOULDN'T have?
sudo journalctl -u ssh --since today | grep "Accepted"

# New sudo commands run
sudo ausearch -m USER_CMD -i --start today 2>/dev/null | grep -i "cmd="

# nginx: spike of 404s (scanning signature)
sudo awk '$9==404{c++} END{print c" four-oh-fours"}' /var/log/nginx/access.log

# Outbound connections to odd places (possible C2)
sudo ss -tunp state established
```
Each is "define normal, surface the deviation." The SSH pipeline is the Module 02 pattern (`grep -oE | sort | uniq -c | sort -rn`) — reuse it everywhere.

---

## 5. Wazuh — a real SIEM/HIDS (stretch goal)

A single-node Wazuh turns your droplet into a detection platform: centralized log analysis, file-integrity monitoring, rootkit checks, a dashboard, and alerting with prebuilt rules mapped to MITRE ATT&CK. Run it in Docker on a lab droplet with ≥ 4 GB RAM; enroll your main droplet as an agent. Docs: https://documentation.wazuh.com. This is Project 2's stretch target.

---

## Labs

### Lab 9.1 — auditd watches
Add the section-2 rules, `augenrules --load`, make a benign change (`sudo touch -c /etc/passwd` or edit sshd_config), then prove `ausearch -i -k ...` catches it with who/when/what. Save rules persistently and confirm they survive `sudo systemctl restart auditd`.

### Lab 9.2 — AIDE baseline → detect tampering
Build and promote the baseline, drop a fake file in `/etc/cron.d/`, run `aide --check`, and confirm it's flagged as **Added**. This is literally how you'd catch a persistence backdoor.

### Lab 9.3 — Daily detection report
This repo ships `scripts/daily-report.sh`: it counts failed/accepted SSH logins, lists new sudo commands, flags any new UID-0 account, and prints a summary. Read it line by line, run it, then schedule it with a systemd timer or cron so it runs every morning.

### Lab 9.4 — Close the loop: attack → log → detect → respond
From your laptop, fire a burst of failed SSH logins at your **lab** droplet. Confirm the chain: it appears in `journalctl` → fail2ban counts and bans it (`fail2ban-client status sshd`) → it shows in your Lab 9.3 report. You've now built and verified a full detection loop.

### Lab 9.5 — Wazuh (optional)
Stand up single-node Wazuh, enroll the droplet, and watch real alerts populate. Note which map to ATT&CK techniques you saw in Module 01.

## Check Yourself
- [ ] Why is a baseline of "normal" a prerequisite for detection?
- [ ] What does auditd capture that journald/service logs don't? Give the rule to watch `/etc/sudoers` for writes.
- [ ] In `-w /etc/passwd -p wa -k passwd_changes`, explain each flag.
- [ ] How does AIDE detect a dropped backdoor file, and why must you re-baseline after legit changes?
- [ ] Rebuild the "top SSH attackers" pipeline from memory and explain each stage.
- [ ] What problem does a SIEM solve that individual host logs don't?
