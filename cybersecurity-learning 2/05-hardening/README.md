# 05 — System Hardening (Command Deep-Dive)

This is where your droplet gets tough — and the most practical module in the repo. Every directive and flag is explained so you understand *why*, not just *what*.

> **Snapshot your droplet before this module.** You'll change SSH and firewall config; a mistake can lock you out. With a snapshot, a lockout is a 2-minute restore instead of a disaster. Also: **keep a second SSH session open** the entire time you edit SSH — if you break the config, the open session lets you fix it.

Priorities, in order (do them in this order): **patch → secure SSH → default-deny firewall → fail2ban → reduce services → monitor.**

---

## 1. Updates (the highest-value, lowest-effort control)

Most breaches exploit *known* bugs that a patch already fixed.
```bash
sudo apt update          # refresh the list of available package versions (changes nothing installed)
sudo apt upgrade -y      # install available upgrades; -y auto-confirms
sudo apt full-upgrade -y # also allows removing packages when needed to upgrade (e.g. kernel transitions)
```
`apt update` vs `apt upgrade` is the #1 beginner confusion: `update` just refreshes metadata; `upgrade` actually installs. You need both, in that order.

### Automate security updates
```bash
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades    # -plow = prompt priority 'low' → shows the enable dialog
```
- `dpkg-reconfigure` re-runs a package's setup. Choosing "Yes" writes `/etc/apt/apt.conf.d/20auto-upgrades`. Verify:
```bash
cat /etc/apt/apt.conf.d/20auto-upgrades
# APT::Periodic::Update-Package-Lists "1";
# APT::Periodic::Unattended-Upgrade "1";       ← 1 = enabled
```
Does a reboot need to happen for a kernel update? Check:
```bash
ls /var/run/reboot-required 2>/dev/null && echo "REBOOT NEEDED"
```

---

## 2. SSH Hardening (your front door)

Edit config in a drop-in file (cleaner than the main file, survives package updates):
```bash
sudo nano /etc/ssh/sshd_config.d/99-hardening.conf
```
Directives, each explained:
```
PermitRootLogin no
        # Never allow logging in directly as root. Forces attackers to guess BOTH a
        # username and its auth — and you get accountability (who sudo'd, not "root did it").

PasswordAuthentication no
        # Disable passwords entirely; keys only. Kills brute-force against your SSH outright.
        # DO NOT set this until you've confirmed your key works (see below) or you WILL lock yourself out.

PubkeyAuthentication yes
        # Allow public-key auth (the thing you're switching to).

KbdInteractiveAuthentication no
        # Disable keyboard-interactive (another password-style path). Leave this 'yes' ONLY if
        # you're doing TOTP MFA in Module 06.

MaxAuthTries 3
        # Drop the connection after 3 failed attempts — less brute-force room per connection.

LoginGraceTime 20
        # Disconnect if login isn't completed within 20s — starves slow/hung attack attempts.

AllowUsers tate
        # Explicit allowlist: ONLY these users may SSH in, regardless of other config. Very strong.

X11Forwarding no
        # Turn off GUI forwarding you almost certainly don't use on a server (reduces surface).

ClientAliveInterval 300
ClientAliveCountMax 2
        # Kill idle/dead sessions after ~10 min (300s × 2). Tidies up abandoned sessions.
```

### The safe rollout (do NOT skip)
```bash
# 1) From your LAPTOP, install your public key on the droplet FIRST:
ssh-copy-id -i ~/.ssh/id_ed25519.pub tate@your-droplet-ip

# 2) Confirm key login works in a NEW terminal (don't close your current one):
ssh tate@your-droplet-ip

# 3) On the droplet, TEST the config syntax before applying:
sudo sshd -t        # prints nothing = OK; prints errors = DO NOT reload yet
     # -t = test mode: parse the config and report errors without restarting the service.

# 4) Apply without dropping existing sessions:
sudo systemctl reload ssh
     # reload re-reads config; it does NOT kill your current connection (restart would).

# 5) In a THIRD terminal, prove password auth is now refused:
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password tate@your-droplet-ip
     # Expect: "Permission denied (publickey)." That failure is success.
```
Moving SSH off port 22 (`Port 2222`) mainly reduces log noise from dumb bots — it's not real security, but quieter logs are easier to read. If you do, update your firewall rule *first*.

---

## 3. Firewall — UFW (default-deny inbound)

UFW ("Uncomplicated Firewall") is a friendly front-end to iptables/nftables.

**Order matters:** add your allow rules *before* enabling, or you'll cut your own SSH.
```bash
sudo ufw default deny incoming     # baseline: block all inbound not explicitly allowed
sudo ufw default allow outgoing    # let the server reach out (updates, DNS, etc.)
sudo ufw allow 22/tcp              # allow SSH — DO THIS BEFORE 'enable'
sudo ufw allow 80,443/tcp          # allow web
sudo ufw enable                    # turn it on (warns it may disrupt SSH — you're safe, you allowed 22)
```
Each piece:
- `default deny incoming` / `default allow outgoing` — the two baseline policies. "Deny inbound, allow outbound" is the standard server posture.
- `allow 22/tcp` — open a port. `/tcp` scopes it to TCP (omit to cover TCP+UDP).
- `allow 80,443/tcp` — comma lists multiple ports in one rule.

Lock SSH to your own IP for a big risk reduction:
```bash
sudo ufw allow from 203.0.113.5 to any port 22 proto tcp
     # from <ip>  — source restriction; only this IP may reach port 22.
```
Rate-limit instead if your IP changes:
```bash
sudo ufw limit 22/tcp    # auto-deny a source with 6+ connections in 30s — throttles brute-force
```
Inspect and manage:
```bash
sudo ufw status verbose     # policies + rules + logging level
sudo ufw status numbered     # rules with index numbers
sudo ufw delete 3            # delete rule #3 (by the number shown above)
```

---

## 4. fail2ban (you already run this — go deeper)

fail2ban reads logs, matches failure patterns, and temporarily firewalls offending IPs.

Never edit `jail.conf` (overwritten on update). Create `jail.local`:
```bash
sudo nano /etc/fail2ban/jail.local
```
```ini
[DEFAULT]
bantime  = 1h        # how long an IP stays banned (supports 10m, 1h, 1d, or -1 for permanent)
findtime = 10m       # the sliding window in which failures are counted
maxretry = 5         # failures within findtime that trigger a ban
backend  = systemd   # read logs from the systemd journal (modern Ubuntu) instead of a log file
ignoreip = 127.0.0.1/8 203.0.113.5    # never ban yourself or localhost (put YOUR ip here)

[sshd]
enabled = true       # turn on the SSH jail

[nginx-http-auth]
enabled = true       # ban repeated failed HTTP basic-auth (if you run nginx)
```
The logic reads as: "if an IP fails **maxretry** times within **findtime**, ban it for **bantime**."

Apply and operate:
```bash
sudo systemctl restart fail2ban
sudo fail2ban-client status              # list active jails
sudo fail2ban-client status sshd         # stats for one jail: currently/total banned, failed counts
sudo fail2ban-client set sshd unbanip 203.0.113.5   # unban yourself if you get caught
sudo fail2ban-client set sshd banip 198.51.100.9    # manually ban an IP
```
Read `status sshd` like a dashboard: a high "Total banned" is bots bouncing off your door — exactly what you want.

---

## 5. Reduce attack surface

```bash
systemctl list-unit-files --state=enabled    # everything that auto-starts — your surface
sudo systemctl disable --now <service>        # stop now AND prevent boot-start
awk -F: '$3>=1000 && $3<65534 {print $1}' /etc/passwd   # human accounts — any you don't recognize?
sudo passwd -l <unused-account>               # -l = lock the password (can't log in with it)
sudo ss -tulpn                                # re-check: did disabling a service close a port?
```
The loop: list enabled units → disable what you don't use → re-run `ss` to confirm the port is gone. Every closed port is one fewer thing to defend.

---

## 6. Kernel hardening (sysctl)

`sysctl` tunes kernel parameters at runtime. Put persistent settings in a file:
```bash
sudo nano /etc/sysctl.d/99-hardening.conf
```
```
net.ipv4.tcp_syncookies = 1              # defend against SYN-flood DoS
net.ipv4.conf.all.rp_filter = 1          # reverse-path filter: drop spoofed source IPs
net.ipv4.conf.all.accept_redirects = 0   # ignore ICMP redirects (can be used to reroute your traffic)
net.ipv4.conf.all.send_redirects = 0     # don't send them either (you're not a router)
net.ipv4.icmp_echo_ignore_broadcasts = 1 # don't answer broadcast pings (anti-amplification)
kernel.randomize_va_space = 2            # full ASLR — makes memory-corruption exploits harder
```
Apply and verify:
```bash
sudo sysctl --system            # reload all sysctl.d files
sysctl net.ipv4.tcp_syncookies  # read back one value to confirm it took
```

---

## 7. Benchmark yourself — Lynis (your main feedback loop)

```bash
sudo lynis audit system
```
- `audit system` — run the full local audit. It checks hundreds of settings and prints:
  - **Warnings** (fix these) and **Suggestions** (consider these), each with a `TEST-ID` you can look up.
  - A **Hardening index** (0–100) at the end — your score.
Work the loop: run → record score → fix the top warnings → re-run → watch it climb. That measurable progress is the best motivator in this whole path.
```bash
sudo lynis audit system --quick       # skip the "press enter" pauses
sudo grep -i "warning\|suggestion" /var/log/lynis.log   # pull findings from the log afterward
```
The industry checklists behind this are the **CIS Benchmarks** (https://www.cisecurity.org/cis-benchmarks) — skim the Ubuntu one and you'll recognize most Lynis findings.

---

## Labs

### Lab 5.1 — Full hardening pass
Snapshot first. Keep a second SSH session open. Apply sections 1–6 to your droplet, documenting each change and *why* in `notes/05-hardening.md`. Don't rush section 2 — do the safe-rollout steps exactly.

### Lab 5.2 — Lynis before/after
Run `sudo lynis audit system`, record the hardening index. Fix the top 5 warnings. Re-run. Put both scores and what you changed in your notes. Target: break 75.

### Lab 5.3 — Prove each control works
- SSH: confirm password auth is refused (the section-2 test command).
- Firewall: `sudo ss -tulpn` shows only intended ports; an external `nc -zv droplet <closed-port>` fails.
- fail2ban: trigger a few failed logins from elsewhere and watch `fail2ban-client status sshd` count them, then ban.

### Lab 5.4 — Turn it into `harden.sh`
Capture your manual steps as an idempotent script (this repo ships a starter — see `scripts/harden.sh`). "Idempotent" = safe to run twice; it checks before changing. This becomes Project 1.

## Check Yourself
- [ ] Why disable *both* root login and password auth for SSH? What's the one thing to verify before `PasswordAuthentication no`?
- [ ] Why must UFW allow rules come before `ufw enable`?
- [ ] In `jail.local`, explain how `maxretry`, `findtime`, and `bantime` interact.
- [ ] What does `sshd -t` do and when do you run it?
- [ ] Pick two sysctl settings and explain the attack each one blunts.
- [ ] What's the Lynis hardening index and how do you use it as a feedback loop?
