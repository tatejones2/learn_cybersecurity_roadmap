# 00 — Lab Setup

Before you break anything, build a lab you can safely break.

## Rules of Engagement

1. **Only attack what you own.** Scanning or exploiting systems you don't own is illegal in most countries (in the US: the Computer Fraud and Abuse Act).
2. **DigitalOcean's Acceptable Use Policy** forbids using droplets to scan or attack *other people's* systems. Scanning your **own** droplets is fine.
3. **Never expose deliberately vulnerable apps to the internet.** Bind them to `127.0.0.1` and reach them through an SSH tunnel (shown below). Bots find open ports within minutes.
4. **Snapshot before risky labs.** If something goes wrong, restore and move on.
5. **Keep production separate.** If your main droplet hosts real stuff, create a second cheap "lab" droplet for destructive work.

## Recommended Setup

```
 Your laptop  ──SSH──▶  Droplet A: "prod"   (things you actually run; practice hardening here)
     │
     └──SSH──▶  Droplet B: "lab"    (vulnerable apps, attack practice; destroy & rebuild freely)
```

A $4–6/month droplet is enough for most labs. Destroy it when you're not using it — snapshots are cheaper than running droplets.

### Snapshot workflow
- DO Control Panel → Droplet → **Snapshots** → Take Snapshot (power off first for a consistent image)
- Or with `doctl`:
  ```bash
  doctl compute droplet-action snapshot <droplet-id> --snapshot-name "lab-clean-$(date +%F)"
  ```

## Lab 0.1 — Baseline Your Droplet

Record what "normal" looks like. You'll compare against this later.

```bash
uname -a                         # kernel & OS
cat /etc/os-release              # distro version
whoami; id                       # who you are
sudo ss -tulpn                   # listening ports + owning process
systemctl list-units --type=service --state=running
sudo ufw status verbose          # firewall state
sudo fail2ban-client status      # jails running
df -h; free -h                   # disk / memory
last -n 20                       # recent logins
```

Save the output to `notes/00-baseline.md`.

## Lab 0.2 — Install Core Tooling

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y nmap tcpdump net-tools dnsutils curl wget git jq \
  lynis auditd tree htop whois traceroute netcat-openbsd
# Docker (for vulnerable-app labs)
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER   # log out/in after
```

## Lab 0.3 — SSH Tunneling (you'll use this constantly)

Run a service on the droplet bound to localhost only, then view it from your laptop:

```bash
# On the droplet
docker run -d --name hello -p 127.0.0.1:8080:80 nginx

# On your laptop
ssh -L 8080:127.0.0.1:8080 you@your-droplet-ip
# Now open http://localhost:8080 in your browser
```

Verify it is **not** reachable publicly: from your laptop, `curl http://your-droplet-ip:8080` should fail.

## Lab 0.4 — Local Attacker Box (optional but great)

Install **Kali Linux** or **Parrot OS** in VirtualBox/UTM on your laptop. This gives you a full toolkit (Burp Suite, Metasploit, wordlists) to point at your lab droplet.

## Check Yourself
- [ ] Why should vulnerable apps bind to `127.0.0.1` instead of `0.0.0.0`?
- [ ] How do you roll back a droplet you broke?
- [ ] What's the difference between your prod and lab droplet, and why separate them?
