# 11 — Cloud & Container Security (Command Deep-Dive)

Your droplet lives in the cloud and probably runs containers. Both add attack surface — and powerful controls. Every `doctl`, `docker`, and secret-scanning command is explained.

---

## Shared responsibility (the framing)

The provider secures the infrastructure; **you** secure your OS, apps, configs, data, and access. Most "cloud breaches" are customer misconfigurations — a public bucket, a leaked token, an open port — not provider failures. Everything below is your half.

---

## 1. `doctl` — the DigitalOcean CLI

```bash
# Authenticate once (paste an API token from the DO control panel)
doctl auth init
doctl account get                 # confirm you're authenticated
```
> Treat the API token like a root password: it can create/destroy infrastructure. Scope it read-only when you can, and never commit it (section 5 scans for exactly this).

### Cloud Firewalls — a second firewall *outside* the droplet
Even if UFW is misconfigured, this still blocks — true defense in depth.
```bash
doctl compute firewall create \
  --name web-and-ssh \
  --inbound-rules "protocol:tcp,ports:22,address:203.0.113.5/32 protocol:tcp,ports:80,address:0.0.0.0/0 protocol:tcp,ports:443,address:0.0.0.0/0" \
  --outbound-rules "protocol:tcp,ports:all,address:0.0.0.0/0 protocol:udp,ports:all,address:0.0.0.0/0"
```
Reading the inbound rules:
- `protocol:tcp,ports:22,address:203.0.113.5/32` — SSH allowed **only** from your IP (`/32` = exactly one address).
- `ports:80` and `ports:443` with `address:0.0.0.0/0` — web open to everyone.
- Anything not listed is denied inbound by default.
```bash
doctl compute firewall list
doctl compute firewall add-droplets <firewall-id> --droplet-ids <droplet-id>   # attach it
```
Then confirm from outside with nmap (Module 08) — you now have two firewall layers.

### Other DO controls to know
```bash
doctl compute droplet list                           # inventory
doctl compute snapshot list                          # your rollback points
doctl compute droplet-action snapshot <id> --snapshot-name "clean-$(date +%F)"
```
- **VPC:** keep droplet↔database traffic on a private network so the DB port is never on the public internet.
- **Spaces (object storage):** verify buckets aren't public unless intended.
- **Backups:** enable automated backups for anything you'd hate to lose.

---

## 2. Docker security — the image

```bash
docker images                     # what images you have (= what you must patch)
docker history nginx:1.24.0       # layer-by-layer: see how an image was built, spot added secrets/cruft
trivy image nginx:1.24.0          # CVE scan (Module 08)
```

### Harden a Dockerfile — annotated
```dockerfile
FROM node:20-alpine          # pin a specific, MINIMAL base (alpine = small = fewer CVEs). Never ':latest'.
RUN addgroup -S app && adduser -S app -G app   # create an unprivileged user
WORKDIR /app
COPY --chown=app:app . .      # files owned by the app user, not root
RUN npm ci --omit=dev         # reproducible install, no dev dependencies in prod
USER app                      # DROP to non-root — if the app is popped, attacker isn't root in the container
EXPOSE 3000
CMD ["node", "server.js"]
```
Why `USER app` matters: by default containers run as **root**, and a container-escape bug then hands the attacker root on the host. Running as a normal user is the single highest-value Docker hardening step.

---

## 3. Docker security — runtime

```bash
docker run -d \
  --name app \
  -p 127.0.0.1:3000:3000 \        # bind to LOCALHOST, not 0.0.0.0 — not internet-exposed (reach via tunnel/proxy)
  --read-only \                    # make the container filesystem read-only (malware can't persist)
  --cap-drop ALL \                 # drop ALL Linux capabilities...
  --cap-add NET_BIND_SERVICE \     # ...then add back only what's needed
  --security-opt no-new-privileges \   # processes can't gain privileges (blocks SUID escalation inside)
  --memory 512m --pids-limit 200 \ # resource limits (blunt a runaway/DoS)
  myimage:1.0
```
Each flag is a least-privilege control. Avoid `--privileged` (gives the container near-root on the host) and avoid mounting the Docker socket (`/var/run/docker.sock`) into a container — that's effectively host root.
```bash
docker inspect app | jq '.[0].HostConfig.Privileged'    # verify it's false
```
Remember the host still shares its kernel with every container — **keep the host patched** (Module 05); a kernel bug can mean container escape.

---

## 4. Secrets — never in the image or the repo

```
Bad:   password in code → committed to GitHub → scraped by bots within minutes
Good:  secrets injected at runtime (env/secret store), never logged, rotated
```
```bash
# Pass a secret at runtime instead of baking it in:
docker run -d --env-file ./app.env myimage      # app.env is gitignored, never committed
# Or Docker secrets (swarm) / a real secrets manager (Vault, DO App Platform secrets)
```
`.gitignore` must include `*.env`, `*.pem`, keys (this repo's `.gitignore` already does).

---

## 5. Find leaked secrets (do this on your real repos)

```bash
docker run --rm -v "$PWD:/repo" zricethezav/gitleaks:latest detect -s /repo --verbose
```
- `--rm` — delete the container when done.
- `-v "$PWD:/repo"` — mount your current directory into the container at `/repo` so the tool can read it.
- `detect -s /repo` — scan that path, **including git history** (a secret deleted in a later commit is still in history — and still compromised).
- `--verbose` — show findings with file/line/commit.

If gitleaks finds a secret: **rotate it first** (committed = compromised, no exceptions), *then* remove it from the code and history. Order matters — rotating first closes the window even if removal takes a while.
```bash
trivy fs --scanners secret .        # trivy can hunt secrets too — good second opinion
```

---

## 6. The cloud metadata service (know it exists)

Cloud instances expose a metadata endpoint at `169.254.169.254`. If one of your apps has an **SSRF** bug (Module 07, A10), an attacker can make the server fetch that URL and leak instance credentials/config. Defenses: fix SSRF (allowlist outbound URLs), and block egress to `169.254.169.254` from app containers that don't need it. Just knowing this address and why it's sensitive puts you ahead.

---

## Labs

### Lab 11.1 — Add a DO Cloud Firewall
Create and attach a firewall allowing only 22 (from your IP), 80, 443. Re-run an external `nmap` (Module 08) to confirm. You now have cloud-layer + UFW = defense in depth. Document both layers in `notes/11-cloud.md`.

### Lab 11.2 — Lock SSH to your IP, watch noise vanish
Restrict inbound 22 to your IP at the cloud-firewall level, then check `fail2ban-client status sshd` over the next day — brute-force attempts should drop toward zero because they never reach the host.

### Lab 11.3 — Private networking for a database
Put an app container and a DB container on a private Docker network; bind the DB to the private interface only. Prove from outside that the DB port is unreachable.

### Lab 11.4 — Harden a Dockerfile, measure it
Take a real Dockerfile, apply section 2 (non-root user, pinned minimal base). Scan with `trivy image` before and after and compare CVE counts. Run it with the section-3 runtime flags and verify `Privileged` is false.

### Lab 11.5 — Hunt secrets in your own repos
Run gitleaks against your actual GitHub repos (e.g. your class repos). If you find anything: rotate, then purge. Even finding nothing teaches you the tool. Add it to a GitHub Actions workflow as Project 7.

## Check Yourself
- [ ] Explain shared responsibility for a droplet with one concrete example on each side.
- [ ] Why run a DO Cloud Firewall *and* UFW? What does the cloud layer protect against that UFW can't?
- [ ] Why is `USER app` the highest-value line in a hardened Dockerfile?
- [ ] Explain `--cap-drop ALL --cap-add NET_BIND_SERVICE` and `no-new-privileges`.
- [ ] A secret got committed to git — what are the two steps, in what order, and why that order?
- [ ] What's at `169.254.169.254` and why does an SSRF bug make it dangerous?
