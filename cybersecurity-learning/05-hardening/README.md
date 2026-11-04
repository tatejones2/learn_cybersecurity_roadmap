# 05 — System Hardening

This is where your droplet gets tough. The most practical module in the repo — you'll apply all of it to your own server.

## Concepts

Hardening = shrinking attack surface + enforcing safe defaults + adding tripwires. Priorities, in order:

1. **Patch** — most breaches exploit known, unpatched bugs.
2. **Secure remote access** — SSH is your front door.
3. **Default-deny firewall** — only open what you use.
4. **Automated ban / rate-limit** — fail2ban.
5. **Reduce services & users** — turn off what you don't need.
6. **Monitor** — you can't harden what you don't watch (Module 09).

## 1. Updates
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades    # enable auto security updates
cat /etc/apt/apt.conf.d/50unattended-upgrades
```

## 2. SSH Hardening
Edit `/etc/ssh/sshd_config` (or a file in `/etc/ssh/sshd_config.d/`):
```
PermitRootLogin no
PasswordAuthentication no        # keys only
PubkeyAuthentication yes
AuthenticationMethods publickey
MaxAuthTries 3
LoginGraceTime 20
AllowUsers tate                  # explicit allowlist
X11Forwarding no
```
Before you flip `PasswordAuthentication no`, **make sure your key works** or you'll lock yourself out:
```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub tate@droplet   # from your laptop first
sudo sshd -t                      # test config syntax
sudo systemctl reload ssh
```
Keep a second terminal connected while testing. Consider moving SSH off port 22 (reduces bot noise — not real security, but quieter logs).

## 3. Firewall (UFW)
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp           # or your chosen SSH port — do this BEFORE enabling
sudo ufw allow 80,443/tcp
sudo ufw enable
sudo ufw status numbered
```
Rate-limit SSH: `sudo ufw limit 22/tcp`.

## 4. fail2ban
You already run this — here's how to get more out of it. `/etc/fail2ban/jail.local`:
```ini
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 5
backend  = systemd

[sshd]
enabled = true

[nginx-http-auth]
enabled = true
```
```bash
sudo systemctl restart fail2ban
sudo fail2ban-client status sshd
sudo fail2ban-client status sshd | grep "Banned"
# Unban if you ban yourself:
sudo fail2ban-client set sshd unbanip <your-ip>
```
Write a custom filter for your app's failed-login log lines as a stretch goal.

## 5. Reduce Attack Surface
```bash
systemctl list-unit-files --state=enabled      # disable what you don't need
sudo systemctl disable --now <service>
awk -F: '$3>=1000 && $3<65534 {print $1}' /etc/passwd   # review human accounts
sudo passwd -l <unused-account>                 # lock unused accounts
```

## 6. Kernel / sysctl basics
`/etc/sysctl.d/99-hardening.conf`:
```
net.ipv4.conf.all.rp_filter=1
net.ipv4.icmp_echo_ignore_broadcasts=1
net.ipv4.conf.all.accept_redirects=0
net.ipv4.tcp_syncookies=1
kernel.randomize_va_space=2
```
`sudo sysctl --system` to apply.

## 7. Benchmark Yourself
```bash
sudo lynis audit system
```
Lynis gives a hardening index and specific suggestions. Record your score, fix items, re-run, watch it climb. This is your single best feedback loop.

CIS Benchmarks (https://www.cisecurity.org/cis-benchmarks) are the industry checklists — skim the Ubuntu one.

## Labs

### Lab 5.1 — Full hardening pass
Snapshot first. Apply sections 1–6 to your droplet. Keep a second SSH session open the whole time. Document each change in `notes/05-hardening.md`.

### Lab 5.2 — Lynis before/after
Run Lynis, record the hardening index, fix the top 5 warnings, re-run. Put both scores in your notes.

### Lab 5.3 — Prove it worked
```bash
# From your laptop, confirm password auth is refused:
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password tate@droplet
# Expect: Permission denied (publickey)
sudo ss -tulpn      # confirm only intended ports listen
```

### Lab 5.4 — Write a hardening script
Turn your manual steps into an idempotent `scripts/harden.sh` you could run on a fresh droplet. (This becomes Project 1.)

## Check Yourself
- [ ] Why disable password auth AND root login for SSH?
- [ ] What's the one thing to verify before setting `PasswordAuthentication no`?
- [ ] What order do you add UFW rules vs enabling it, and why?
- [ ] What does fail2ban add that UFW alone doesn't?
