# Scripts

Working, commented helper scripts referenced by the modules. **Read each one before running it** — they're meant to be learned from, not treated as black boxes. Every non-obvious line has a comment explaining the command and flags.

| Script | Module | What it does | Run as |
|--------|--------|--------------|--------|
| `persistence-check.sh` | 02 / 10 | Read-only sweep of common persistence spots (UID-0 accounts, crontabs, authorized_keys, SUID, recent /etc changes). Baseline it, then diff later runs. | `sudo` |
| `recon.sh <target>` | 08 | Timestamped `nmap` scan of a host **you own**, diffed against the previous scan so new ports jump out. | normal (or `sudo` for SYN scan) |
| `daily-report.sh` | 09 | 24-hour security summary: SSH auth, top attacker IPs, fail2ban bans, sudo use, accounts, ports, disk, pending updates. Schedule via cron/systemd-timer. | `sudo` |
| `ir-collect.sh` | 10 | Incident-response live evidence collection (processes → network → logins → persistence → recent files), hashed for chain of custody, into a locked `ir-<timestamp>/` folder. Run **before** containing/rebooting. | `sudo` |
| `harden.sh` | 05 | Idempotent baseline hardening: updates, SSH keys-only, UFW default-deny, fail2ban, sysctl, Lynis score. Supports `--dry-run`. This is **Project 1**. | `sudo` |

## Safety first
- **`harden.sh` changes SSH and the firewall.** Before running it for real: snapshot the droplet, confirm your SSH key works, and keep a second SSH session open. Use `--dry-run` first to see exactly what it will do.
- The other four are **read-only** toward the system (they only write into their own output files/folders).

## Typical first run
```bash
chmod +x *.sh                     # if needed

# See what hardening would do, change nothing:
sudo ./harden.sh --user tate --ssh-port 22 --allow-ip YOUR.IP.HERE --dry-run

# Capture a known-good baseline to diff against later:
sudo ./persistence-check.sh > baseline-$(date +%F).txt

# Scan your own droplet (run twice to see the diff feature):
./recon.sh YOUR.DROPLET.IP
```
