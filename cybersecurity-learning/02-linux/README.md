# 02 — Linux for Security

Most servers on the internet run Linux. You can't defend (or attack) what you don't understand.

## Concepts

### Users & Groups
```bash
cat /etc/passwd          # user accounts (name:x:UID:GID:comment:home:shell)
sudo cat /etc/shadow     # password hashes — root-only for a reason
cat /etc/group
id; groups
sudo -l                  # what can I run with sudo?
```
- UID 0 = root. Any account with UID 0 is root. (`awk -F: '$3==0' /etc/passwd` should show only root.)
- Service accounts use `/usr/sbin/nologin` as their shell.

### File Permissions
```
-rwxr-x---  1 tate devs  4096  script.sh
 │└┬┘└┬┘└┬┘
 │ │  │  └─ others
 │ │  └──── group
 │ └─────── owner
 └───────── type (- file, d dir, l link)
```
| Octal | Perms | Common use |
|-------|-------|-----------|
| 600 | rw------- | SSH private keys, secrets |
| 644 | rw-r--r-- | normal files |
| 700 | rwx------ | `~/.ssh` directory |
| 755 | rwxr-xr-x | scripts, directories |

**Special bits** (attackers love these):
- **SUID** (`chmod u+s`) — runs as the file's *owner* (often root). Misused SUID binaries = privilege escalation.
- **SGID** — runs as the group
- **Sticky bit** on `/tmp` — only owners can delete their files

```bash
find / -perm -4000 -type f 2>/dev/null     # all SUID files
find / -perm -o+w -type f 2>/dev/null | grep -v proc   # world-writable files
```

### Processes & Services
```bash
ps auxf                    # process tree
top / htop
sudo ss -tulpn             # what's listening, and which process owns it
systemctl status ssh
systemctl list-unit-files --state=enabled
sudo lsof -i               # open network connections
```

### Scheduled Tasks (a favorite persistence spot)
```bash
crontab -l; sudo crontab -l
ls -la /etc/cron.* /etc/crontab
systemctl list-timers
```

### Logs
| Location | What |
|----------|------|
| `journalctl` | systemd journal (most things) |
| `/var/log/auth.log` | logins, sudo, SSH |
| `/var/log/syslog` | general system messages |
| `/var/log/nginx/` | web server access/errors |
| `/var/log/fail2ban.log` | bans |

```bash
sudo journalctl -f                       # follow live
sudo journalctl -u ssh --since today
sudo grep "sudo:" /var/log/auth.log | tail
```

### Packages
```bash
apt list --upgradable
sudo apt install unattended-upgrades
dpkg -l | wc -l                          # how many packages = attack surface
```

### Text-fu for security work
`grep`, `awk`, `sort`, `uniq -c`, `cut`, `wc`, `head/tail`, `jq` — logs are just text.

```bash
# Top 10 IPs attacking SSH
sudo journalctl -u ssh | grep "Failed password" \
  | grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' | sort | uniq -c | sort -rn | head
```

## Labs

### Lab 2.1 — Permissions playground
```bash
sudo adduser alice; sudo adduser bob
sudo groupadd project
sudo usermod -aG project alice
sudo mkdir /srv/project && sudo chown root:project /srv/project && sudo chmod 770 /srv/project
sudo -u alice touch /srv/project/a.txt   # works
sudo -u bob touch /srv/project/b.txt     # Permission denied — why?
```
Clean up: `sudo deluser --remove-home alice bob` (and the group/dir).

### Lab 2.2 — SUID privilege escalation (on your LAB droplet)
```bash
sudo cp /usr/bin/find /usr/local/bin/find-suid
sudo chmod u+s /usr/local/bin/find-suid
sudo -u bob /usr/local/bin/find-suid . -exec /bin/sh -p \; -quit
whoami   # root?!
```
Look up `find` on **GTFOBins** (https://gtfobins.github.io) to see why. Then remove it: `sudo rm /usr/local/bin/find-suid`.
**Lesson:** audit SUID binaries regularly.

### Lab 2.3 — Hunt for persistence
Pretend you were compromised. Check: new users, UID 0 accounts, unusual crontabs, unknown systemd services, `~/.ssh/authorized_keys` for every user, recently modified files in `/etc`:
```bash
sudo find /etc -mtime -7 -type f
for u in $(cut -d: -f1 /etc/passwd); do sudo crontab -u $u -l 2>/dev/null && echo "^^ $u"; done
```
Turn this into a script: `scripts/persistence-check.sh`.

### Lab 2.4 — OverTheWire Bandit
Do levels 0–15 at https://overthewire.org/wargames/bandit/ — the best free Linux security practice there is.

## Check Yourself
- [ ] What does `chmod 640` mean?
- [ ] Why is a SUID-root `vim` dangerous?
- [ ] Where would you look for signs someone added a backdoor user?
- [ ] How do you find which process is listening on port 443?
