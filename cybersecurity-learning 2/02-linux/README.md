# 02 — Linux for Security (Command Deep-Dive)

Most servers on the internet run Linux. You can't defend (or attack) what you don't understand. This module explains every command — what each flag does, what the output means, and how to read it like an analyst.

> How to use this module: **type every command on your droplet and read the output before moving on.** Don't copy-paste blindly — change a flag, see what happens. That's the whole point.

---

## 1. Users & Groups

### `/etc/passwd` — the account list
```bash
cat /etc/passwd
```
Every line is one account, with 7 fields separated by `:` —
```
tate:x:1000:1000:Tate Jones:/home/tate:/bin/bash
 │   │  │    │       │           │          └─ login shell
 │   │  │    │       │           └──────────── home directory
 │   │  │    │       └──────────────────────── GECOS (comment/full name)
 │   │  │    └──────────────────────────────── GID (primary group id)
 │   │  └───────────────────────────────────── UID (user id)
 │   └──────────────────────────────────────── password placeholder ('x' = it's in /etc/shadow)
 └──────────────────────────────────────────── username
```
How to read it as a defender:
- **UID 0 is root.** *Any* account with UID 0 has full power, whatever it's named. A second UID-0 account is a classic backdoor.
- **Shell tells you intent.** A human login has `/bin/bash`. Service accounts should have `/usr/sbin/nologin` or `/bin/false` so they can't be logged into. A service account with a real shell is suspicious.
- The `x` means the actual password hash lives in `/etc/shadow` (readable only by root). Historically it sat here, world-readable — a bad idea.

Find every UID-0 account (there should be exactly one):
```bash
awk -F: '$3 == 0 {print $1}' /etc/passwd
```
- `awk` — a text-processing tool that works column by column.
- `-F:` — set the field separator to `:` (so `$1` is the username, `$3` is the UID).
- `'$3 == 0 {print $1}'` — "for any line where field 3 equals 0, print field 1." This is the core awk pattern: `'CONDITION {ACTION}'`.

List only human accounts (UID ≥ 1000 on Debian/Ubuntu, below the `nobody` account):
```bash
awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3, $7}' /etc/passwd
```
- `$3 >= 1000 && $3 < 65534` — two conditions joined with `&&` (logical AND).
- `{print $1, $3, $7}` — the comma puts a space between fields in the output.

### `/etc/shadow` — password hashes
```bash
sudo cat /etc/shadow
```
Needs `sudo` because it's root-only (mode `640`, owned by root). A line looks like:
```
tate:$6$xyz...$hash...:19700:0:99999:7:::
     └─┬─┘
       └─ $6$ = SHA-512. $y$ = yescrypt (modern default). $1$ = MD5 (ancient, weak).
```
A `!` or `*` instead of a hash means the account **can't log in with a password** (locked or key-only) — that's good for service accounts.

### `id`, `whoami`, `groups` — who am I right now
```bash
id
# uid=1000(tate) gid=1000(tate) groups=1000(tate),27(sudo),999(docker)
```
- `uid` — your user id.
- `gid` — your *primary* group.
- `groups` — every group you're in. **This is the one to scrutinize:** membership in `sudo` means you can become root; membership in `docker` is effectively root too (you can mount the host filesystem into a container). Being in `docker` is a well-known local privilege-escalation path — know who's in it.

### `sudo -l` — what can I run as root
```bash
sudo -l
```
Lists the commands your account may run via sudo. Read it carefully: `(ALL : ALL) ALL` means full root. A narrow entry like `(root) NOPASSWD: /usr/bin/systemctl restart nginx` means you can run *only* that, without a password. Attackers read this first after landing on a box, looking for a sudo rule they can abuse — so you should audit it the same way.

---

## 2. File Permissions

### Reading `ls -l`
```bash
ls -l /etc/ssh/sshd_config
# -rw-r----- 1 root root 3243 Oct 20 14:01 /etc/ssh/sshd_config
```
```
-  rw-  r--  ---   1   root  root
│   │    │    │    │    │     └─ group owner
│   │    │    │    │    └─────── user owner
│   │    │    │    └──────────── hard-link count
│   │    │    └───────────────── others: no access
│   │    └────────────────────── group: read only
│   └─────────────────────────── owner: read + write
└─────────────────────────────── file type
```
**File type** (first char): `-` regular file, `d` directory, `l` symlink, `c`/`b` device, `s` socket.
**Then three triads** — owner / group / others — each `rwx`:
- `r` read (4), `w` write (2), `x` execute (1).
- On a **directory**, `x` means "can enter/traverse it" and `r` means "can list its contents" — subtle but important. A dir with `r` but no `x` lets you see names but not use them.

### Octal notation (how `chmod` numbers work)
Add the bits per triad: `rw-` = 4+2 = 6, `r--` = 4, `---` = 0 → `640`.
```bash
chmod 640 file      # owner rw, group r, others none
chmod 600 ~/.ssh/id_ed25519   # private key: owner-only. SSH REFUSES keys that are group/world-readable.
chmod 755 script.sh # everyone can read+run, only owner can write (dirs & public scripts)
chmod 700 ~/.ssh    # the .ssh directory itself: owner-only
```
Symbolic form is often clearer for a single change:
```bash
chmod u+x deploy.sh    # add execute for the user(owner)
chmod go-rwx secret    # remove all perms for group and others
```
- `u`=user/owner, `g`=group, `o`=others, `a`=all; `+`/`-`/`=` add/remove/set.

### `chown` — change ownership
```bash
sudo chown tate:devs file     # set owner=tate, group=devs
sudo chown -R tate /srv/app   # -R = recurse into a directory tree
```

### Special permission bits (where privilege escalation hides)
```bash
find / -perm -4000 -type f 2>/dev/null
```
- `find /` — search from the root of the filesystem.
- `-perm -4000` — match files with the **SUID** bit set. The leading `-` means "at least these bits" (not exactly). `4000` is SUID, `2000` SGID, `1000` sticky.
- `-type f` — only regular files.
- `2>/dev/null` — redirect *stderr* (file descriptor 2) to the trash, hiding the "Permission denied" noise from directories you can't read. `2>&1` would instead merge stderr into stdout.

**Why SUID matters:** a SUID binary runs with the privileges of its *owner*, not the user who ran it. `passwd` is SUID-root so a normal user can update `/etc/shadow` through it. But if an attacker finds a SUID-root binary that can spawn a shell or read arbitrary files, that's a straight path to root. Your job as defender: know your SUID inventory and investigate anything non-standard. **GTFOBins** (https://gtfobins.github.io) catalogs which binaries are abusable — use it to recognize risk in your own audit.

```bash
find / -perm -4000 -type f 2>/dev/null > notes/suid-baseline.txt
```
Save this list. Re-run later and `diff` it — a *new* SUID binary appearing is a red flag.

World-writable files (anyone can modify them — dangerous for scripts/configs):
```bash
find / -xdev -type f -perm -o+w 2>/dev/null
```
- `-xdev` — don't cross into other filesystems (skips `/proc`, `/sys`, mounted drives) — keeps results relevant and fast.
- `-perm -o+w` — the "others" triad has write.

---

## 3. Processes & Services

### `ps aux` — snapshot of every process
```bash
ps aux
```
- `a` — show processes from all users (not just yours).
- `u` — user-oriented output (adds USER, %CPU, %MEM columns).
- `x` — include processes with no controlling terminal (daemons/services — exactly what you care about).

Columns to read: `USER` (who it runs as — a web server running as root is a smell), `PID` (process id), `%CPU`/`%MEM`, `STAT` (R running, S sleeping, Z zombie), `START`, and `COMMAND` (the full command line — look for weird paths like `/tmp/...` or base64 blobs, hallmarks of malware).

Add `f` for a tree showing parent/child relationships:
```bash
ps auxf
```
A shell spawned by a web server process (e.g. `nginx → sh`) is a huge red flag — it often means command injection.

### `ss` — socket statistics (what's listening / connected)
`ss` is the modern replacement for `netstat`. This is one of the most important security commands you'll run.
```bash
sudo ss -tulpn
```
- `-t` — TCP sockets.
- `-u` — UDP sockets.
- `-l` — only **listening** sockets (services waiting for connections).
- `-p` — show the **process** that owns each socket (needs `sudo` to see other users' processes).
- `-n` — **numeric**: show port numbers, not service names, and IPs, not hostnames (faster, and shows you the literal port).

Sample line and how to read it:
```
State   Recv-Q  Local Address:Port   Peer Address:Port  Process
LISTEN  0       0.0.0.0:22           0.0.0.0:*          users:(("sshd",pid=701,fd=3))
LISTEN  0       127.0.0.1:5432       0.0.0.0:*          users:(("postgres",pid=812,fd=5))
```
- **`0.0.0.0:22`** — listening on *all* interfaces, i.e. reachable from the internet. SSH here is expected; a database here would be a problem.
- **`127.0.0.1:5432`** — Postgres bound to loopback only. **Not reachable from outside** — exactly where a database belongs. This single distinction (`0.0.0.0` vs `127.0.0.1`) is one of the most important things to internalize.
- `::` is the IPv6 equivalent of `0.0.0.0`; `::1` the IPv6 loopback.

To see established connections (not just listeners):
```bash
sudo ss -tunp          # drop the 'l' — now shows active connections
sudo ss -tunp state established
```
Look for outbound connections you didn't initiate — malware "phones home" (C2). A process connecting to a random IP on a high port deserves investigation.

### `systemctl` — manage services (systemd)
```bash
systemctl status ssh          # is it running? recent log lines, PID, memory
systemctl list-units --type=service --state=running   # everything running now
systemctl list-unit-files --state=enabled             # everything set to start at boot
sudo systemctl disable --now <service>                # stop it AND prevent boot-start
```
- `status` gives you a quick health view plus the last few journal lines — often enough to diagnose without opening logs separately.
- `--state=enabled` is your **attack-surface audit**: every enabled service is something that starts automatically and could be exposed. Disable what you don't use. `--now` combines `disable` (don't start at boot) with `stop` (stop it immediately).

### `lsof` — list open files (and sockets)
In Linux "everything is a file," so `lsof` sees open files *and* network connections.
```bash
sudo lsof -i          # all network connections
sudo lsof -i :443     # who's using port 443
sudo lsof -p 812      # everything open by PID 812
sudo lsof /var/log/syslog   # which processes have this file open
```
`-i` filters to network ("internet") sockets. Great for answering "what is actually using this port right now" when `ss` isn't enough.

---

## 4. Scheduled Tasks (a favorite persistence spot)

Attackers love cron/timers because they survive reboots and re-establish access. Audit all of them.
```bash
crontab -l                 # YOUR user's cron jobs
sudo crontab -l            # root's cron jobs
ls -la /etc/cron.d/ /etc/cron.daily/ /etc/cron.hourly/ /etc/cron.weekly/
cat /etc/crontab           # system-wide cron table
```
A crontab line's five time fields are: `minute hour day-of-month month day-of-week command`.
```
*/5 * * * * /usr/local/bin/backup.sh
 │   │ │ │ │
 │   │ │ │ └─ day of week (0–7, 0 & 7 = Sunday)
 │   │ │ └─── month (1–12)
 │   │ └───── day of month (1–31)
 │   └─────── hour (0–23)
 └─────────── minute (0–59)   -- */5 means "every 5 minutes"
```
Modern systems also use **systemd timers**:
```bash
systemctl list-timers --all
```
Shows NEXT run, LAST run, and the unit it triggers. Check every user's crontab in one sweep:
```bash
for u in $(cut -d: -f1 /etc/passwd); do
  echo "=== $u ==="
  sudo crontab -u "$u" -l 2>/dev/null
done
```
- `cut -d: -f1 /etc/passwd` — `cut` splits each line on the delimiter `-d:` and takes field `-f1` (the username). This feeds every username into the loop.

---

## 5. Logs — the system's memory

### `journalctl` — the systemd journal (start here)
```bash
sudo journalctl -u ssh --since today
```
- `-u ssh` — filter to the `ssh` unit only.
- `--since today` — time filter. Also accepts `"1 hour ago"`, `"2026-11-04 08:00"`, `--until`.
```bash
sudo journalctl -f             # -f = follow, live tail (Ctrl-C to stop)
sudo journalctl -p err         # -p = priority: err and worse (emerg,alert,crit,err)
sudo journalctl -k             # -k = kernel messages only (dmesg)
sudo journalctl -u ssh -o verbose   # -o = output format; verbose shows all fields
sudo journalctl --disk-usage   # how big the journal is
```

### Classic log files (still used by many services)
| File | What's in it |
|------|--------------|
| `/var/log/auth.log` | logins, sudo, SSH auth (Debian/Ubuntu) |
| `/var/log/syslog` | general system messages |
| `/var/log/nginx/access.log` | every web request |
| `/var/log/nginx/error.log` | web server errors |
| `/var/log/fail2ban.log` | bans and unbans |

```bash
sudo tail -f /var/log/auth.log       # follow live
sudo grep "sudo:" /var/log/auth.log  # every sudo invocation
```

---

## 6. Text-processing for log analysis (the real skill)

Logs are just text. These tools, chained with pipes `|`, are how you turn thousands of lines into an answer. Here's a full pipeline, explained piece by piece:

```bash
sudo journalctl -u ssh | grep "Failed password" \
  | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' \
  | sort | uniq -c | sort -rn | head
```
Read it left to right — each `|` feeds one command's output into the next:
1. `journalctl -u ssh` — dump all SSH log lines.
2. `grep "Failed password"` — keep only lines containing that phrase. `grep` prints lines matching a pattern.
3. `grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}'` — extract just the IP addresses.
   - `-o` — print **only** the matched part, not the whole line.
   - `-E` — extended regex (lets you use `{}`, `()`, `+` without backslashes).
   - `([0-9]{1,3}\.){3}[0-9]{1,3}` — "1–3 digits then a dot, three times, then 1–3 more digits" = an IPv4 address.
4. `sort` — sort the IPs so identical ones are adjacent (required before `uniq`).
5. `uniq -c` — collapse adjacent duplicates and **count** them (`-c` prefixes each line with its count).
6. `sort -rn` — sort again, `-n` numerically, `-r` reversed (highest count first).
7. `head` — show the first 10 lines (the top attackers).

Result: your top 10 SSH-brute-force source IPs, ranked. **Master this pattern — `grep | sort | uniq -c | sort -rn` — and you can analyze almost any log.**

Other building blocks:
```bash
wc -l file            # count lines (how many events?)
cut -d' ' -f1 file    # grab a column by delimiter
awk '{print $1}' file # grab a whitespace-separated column (awk auto-splits on spaces)
awk '$9 == 404'  access.log   # nginx lines where the status code (field 9) is 404
sudo cat /var/log/nginx/access.log | jq .   # pretty-print JSON logs (if JSON-formatted)
```

---

## 7. Packages & updates (attack surface over time)
```bash
apt list --upgradable           # what has pending updates (unpatched = vulnerable)
sudo apt update && sudo apt upgrade -y   # refresh package lists, then install upgrades
dpkg -l | wc -l                 # how many packages installed = how much to patch/defend
apt-cache policy nginx          # installed vs available version of a package
```
- `apt update` refreshes the *list* of available packages; `apt upgrade` installs them. Running `update` alone changes nothing on disk — a common beginner confusion.
- Fewer packages = smaller attack surface. Removing something you don't use is a legitimate hardening step.

---

## Labs

### Lab 2.1 — Permissions playground
Create two users and a shared group, and prove how group permissions gate access.
```bash
sudo adduser alice
sudo adduser bob
sudo groupadd project
sudo usermod -aG project alice        # -a append, -G supplementary group. WITHOUT -a you'd REPLACE all their groups — a classic footgun.
sudo mkdir /srv/project
sudo chown root:project /srv/project  # group-owned by 'project'
sudo chmod 770 /srv/project           # owner+group full, others nothing
sudo -u alice touch /srv/project/a.txt   # works — alice is in 'project'
sudo -u bob   touch /srv/project/b.txt   # Permission denied — bob isn't
```
Explain to yourself *exactly* why bob failed (walk the triads). Clean up: `sudo deluser --remove-home alice; sudo deluser --remove-home bob; sudo groupdel project; sudo rm -rf /srv/project`.

### Lab 2.2 — Audit your SUID inventory
```bash
find / -perm -4000 -type f 2>/dev/null | tee notes/suid-baseline.txt
```
- `tee` writes to the file *and* to your screen at once. For each binary, decide: is this standard (`passwd`, `sudo`, `mount`, `ping`)? Look up anything unfamiliar on GTFOBins and note whether it *could* be abused if misconfigured. The goal is recognition — if this list ever grows, you'll know.

### Lab 2.3 — Hunt for persistence (compromise-assessment drill)
Walk your droplet as if investigating a breach. For each, write what "normal" looks like in `notes/02-persistence.md`:
```bash
awk -F: '$3==0{print $1}' /etc/passwd                 # rogue root accounts?
getent passwd | awk -F: '$7 ~ /sh$/'                  # which accounts have real shells?
for u in $(cut -d: -f1 /etc/passwd); do sudo crontab -u "$u" -l 2>/dev/null && echo "^ $u"; done
sudo find /etc -mtime -7 -type f                      # configs changed in last 7 days (-mtime -7)
for h in /home/*; do echo "$h:"; sudo cat "$h/.ssh/authorized_keys" 2>/dev/null; done   # unexpected SSH keys?
systemctl list-unit-files --state=enabled             # unknown enabled services?
```
Then turn it into `scripts/persistence-check.sh` so you can run it in one command.

### Lab 2.4 — OverTheWire Bandit
Do levels 0–15 at https://overthewire.org/wargames/bandit/. It drills exactly these commands (`find`, `grep`, `cat`, permissions, `ss`) in a puzzle format. The single best free Linux-for-security practice.

## Check Yourself (explain out loud, don't just recall)
- [ ] Walk every field of a `/etc/passwd` line. Which fields would a backdoor account abuse?
- [ ] What does `chmod 640` grant, bit by bit? Why does SSH reject a `644` private key?
- [ ] In `ss -tulpn`, what does each letter do, and why does `0.0.0.0:5432` worry you more than `127.0.0.1:5432`?
- [ ] Explain the `grep -oE | sort | uniq -c | sort -rn` pipeline stage by stage.
- [ ] Why is a SUID-root binary a privilege-escalation risk, and how do you inventory them?
- [ ] Name three places persistence could hide and the command to inspect each.
