# 11 — Cloud & Container Security

Your droplet lives in the cloud and probably runs containers. Both add their own security surface — and their own powerful controls.

## Concepts

### Shared responsibility
The cloud provider secures the infrastructure; **you** secure what you put on it — your OS, apps, configs, data, and access. Most cloud breaches are customer misconfigurations, not provider failures.

### Cloud attack surface for a droplet
- Exposed services (Module 03/08)
- Weak/no network firewall
- Leaked API tokens / SSH keys
- Over-permissioned API access
- The **metadata service** (`169.254.169.254`) — if an app has SSRF, it can leak cloud secrets. Know it exists.

### DigitalOcean-specific controls
- **Cloud Firewalls** — network-level, *outside* the droplet. Even if UFW is misconfigured, this still blocks. Default-deny inbound, allow 22/80/443 from where you need.
- **VPC** — keep droplet-to-droplet traffic (e.g. app ↔ database) on a private network, not the public internet.
- **API tokens** — scope to read-only when possible; rotate; never commit them.
- **Reserved IPs, Spaces (object storage)** — check Spaces buckets aren't public unless intended.
- **Backups & snapshots** — enable automated backups for anything you care about.

### Container security (Docker)
- **Images:** use official/minimal base images; pin versions; scan with Trivy (Module 08).
- **Don't run as root inside containers** — add a `USER` in your Dockerfile.
- **Least privilege:** drop capabilities, avoid `--privileged`, limit volumes.
- **Secrets:** never bake them into images or commit `.env` files. Use Docker secrets / env injection / a secrets manager.
- **Network:** publish to `127.0.0.1` when only local, not `0.0.0.0` (you've done this all along).
- **Keep the host patched** — containers share the host kernel; a kernel bug can mean container escape.

### Secrets management
```
Bad:   password in code → committed to GitHub → scraped by bots in minutes
Good:  secrets in env vars / a vault, injected at runtime, rotated, never logged
```
Tools: Docker secrets, `.env` (gitignored), HashiCorp Vault, cloud secret stores. Scan your git history with **gitleaks** or **trufflehog**.

## Commands

```bash
# DigitalOcean CLI
doctl auth init
doctl compute firewall list
doctl compute firewall create --name web --inbound-rules \
  "protocol:tcp,ports:22,address:YOUR.IP.ADDR.ESS protocol:tcp,ports:80,address:0.0.0.0/0 protocol:tcp,ports:443,address:0.0.0.0/0"

# Docker hardening checks
docker run --rm --user 1000:1000 myimage        # run as non-root
trivy image myimage                              # CVE scan
docker scout quickview myimage                   # (if available)

# Secret scanning
docker run --rm -v "$PWD:/repo" zricethezav/gitleaks:latest detect -s /repo
```

## Labs

### Lab 11.1 — Add a DO Cloud Firewall
Create a cloud firewall that allows only 22 (from your IP), 80, and 443. Attach it to your droplet. Re-run an external nmap (Module 08) to confirm. Now you have two firewall layers — defense in depth.

### Lab 11.2 — Lock SSH to your IP
Restrict inbound 22 to your home/work IP (or a small range) at the cloud-firewall level. Watch your fail2ban noise drop to near zero.

### Lab 11.3 — Private networking for a DB
Put your app and a database container on a private network/VPC so the DB port is never on the public internet. Verify the DB port is unreachable from outside.

### Lab 11.4 — Harden a Dockerfile
Take a Dockerfile, add a non-root `USER`, pin the base image version, scan with Trivy, and fix the top finding. Compare the before/after scan.

### Lab 11.5 — Hunt secrets in your own repos
Run gitleaks/trufflehog against your GitHub repos. If you find a committed secret: rotate it (committed = compromised), then remove it and add to `.gitignore`.

## Check Yourself
- [ ] Explain shared responsibility for a droplet.
- [ ] Why run a DO Cloud Firewall *and* UFW?
- [ ] Why not run containers as root?
- [ ] What's the cloud metadata service and why does SSRF make it dangerous?
- [ ] A secret got committed to git — what are the two steps, in order?
