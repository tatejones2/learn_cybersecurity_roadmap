# 08 — Recon & Vulnerability Scanning (Command Deep-Dive)

To secure a system you need an honest inventory of what's exposed and what's weak — the same outside-in view an attacker builds. Every `nmap` flag and output field is explained here. **Targets = your own droplets, localhost, or authorized platforms only.** Scanning hosts you don't own breaks DO's AUP and likely the law.

---

## Recon vs scanning vs exploiting

- **Recon** — discover hosts, ports, services, versions (nmap).
- **Vulnerability scanning** — match findings against known-weakness databases (nikto, trivy, Lynis).
- **Exploiting** — confirming a weakness is real. Stays strictly on systems you own.
A scan finds *potential* issues and produces **false positives** — always verify before acting.

---

## 1. `nmap` — the core discovery tool

### Anatomy
```bash
nmap [scan type] [options] <target>
```

### Service/version detection (your everyday scan)
```bash
nmap -sV your-droplet-ip
```
- `-sV` — **version detection**: after finding open ports, probe each to identify the service *and its version* (e.g. `OpenSSH 9.6`). Version is what you cross-reference against CVEs.

Output anatomy:
```
PORT    STATE  SERVICE  VERSION
22/tcp  open   ssh      OpenSSH 9.6p1 Ubuntu
80/tcp  open   http     nginx 1.24.0
443/tcp open   http     nginx 1.24.0
       │       │        └─ the software + version (-sV gives you this)
       │       └─ nmap's guess at the service
       └─ open / closed / filtered
```
- **open** — something is listening and reachable.
- **closed** — reachable host, but nothing on that port.
- **filtered** — nmap can't tell; a firewall is dropping the probe (no reply). "filtered" vs "closed" tells you a firewall is doing its job.

### Useful scan types & options
```bash
nmap -sC -sV your-ip          # -sC = run default safe NSE scripts (banner, basic checks) + versions
nmap -p-  your-ip             # -p- = ALL 65535 ports (default scans only ~1000 common ones)
nmap -p 22,80,443 your-ip     # -p = specific ports
nmap -sS your-ip              # -sS = SYN "half-open" scan (needs sudo; faster, stealthier)
nmap -sU --top-ports 20 your-ip   # -sU = UDP scan (slow; DNS/NTP/SNMP live here) ; top 20 only
nmap -Pn your-ip              # -Pn = skip host-discovery ping (use when host drops ICMP but is up)
nmap -A your-ip               # -A = aggressive: -sV + -sC + OS detection + traceroute (noisy)
nmap -oN scan.txt your-ip     # -oN = save normal output to a file ( -oA saves all 3 formats )
nmap -T4 your-ip              # -T0..5 = timing; T4 is fast on good links, T1 is slow/stealthy
```
Why `-sS` needs root: it crafts raw TCP packets (sends SYN, reads SYN-ACK, never completes the handshake). Without root, nmap falls back to `-sT` (full connect), which is noisier in logs.

### Vulnerability-hinting scripts
```bash
nmap -sV --script vuln your-droplet-ip
```
- `--script vuln` — run the NSE scripts in the "vuln" category, which check versions/configs against known issues. **Noisy and prone to false positives** — treat hits as leads to verify on the NVD, not conclusions.

---

## 2. Inside-out vs outside-in (the key exercise)

```bash
sudo ss -tulpn          # what the HOST thinks is listening (from Module 02/03)
nmap -p- your-ip        # what's ACTUALLY reachable from outside
```
Compare the two lists:
- A port in `ss` as `0.0.0.0` but **filtered/closed** in nmap → your firewall is correctly blocking it. Good.
- A port reachable in nmap that you didn't expect → a forgotten service or a firewall gap. Investigate and close it.
This diff *is* your attack-surface audit. Do it after every hardening change.

---

## 3. `nikto` — web server misconfiguration scanner

```bash
nikto -h http://127.0.0.1:8080
```
- `-h` — the host/URL to test (your own lab site). Nikto checks for dangerous files, outdated server software, missing security headers, and common misconfigurations. Expect verbose output and false positives; read each finding and decide if it applies to your config.
```bash
nikto -h http://127.0.0.1:8080 -o nikto.txt -Format txt   # -o output file, -Format its type
```

---

## 4. `Lynis` — host self-audit (recap from Module 05)

```bash
sudo lynis audit system
```
Local, read-only, gives a hardening index and specific `TEST-ID` findings. This is the *inside* counterpart to nmap's *outside* view — run both.

---

## 5. `Trivy` — scan images & dependencies for CVEs

```bash
trivy image nginx:1.24.0
```
- `image <name>` — pull and scan a container image, listing CVEs by severity with the fixed version. Reading the output:
```
nginx:1.24.0 (debian 12)
Total: 14 (LOW: 8, MEDIUM: 4, HIGH: 2, CRITICAL: 0)
┌───────────┬───────────────┬──────────┬───────────────────┬───────────────┐
│ Library   │ Vulnerability │ Severity │ Installed Version │ Fixed Version │
```
- **Severity** — triage HIGH/CRITICAL first.
- **Fixed Version** — if there's one, you upgrade; if blank, there's no patch yet (mitigate another way).
```bash
trivy fs .                 # scan a project directory's dependency manifests for CVEs
trivy fs --scanners vuln,secret .   # also hunt for hardcoded secrets
```

### Language dependency scanners
```bash
npm audit                  # Node projects: CVEs in your node_modules tree
npm audit fix              # auto-upgrade where safe
pip-audit                  # Python: CVEs in installed packages
```

---

## 6. CVE / CVSS literacy

- **CVE-YYYY-NNNNN** — a unique ID for one known vulnerability.
- **CVSS** — a 0–10 severity score (9.0+ critical, 7.0+ high). Look vulns up on the **NVD**: https://nvd.nist.gov.
When a scanner flags `OpenSSH X.Y → CVE-2024-...`, ask: is my version actually affected? Is it patched on my distro (backported fixes mean the version string can be misleading)? Does my config even enable the vulnerable feature? That triage is the real skill.

---

## Labs

### Lab 8.1 — Full external scan of your droplet
Snapshot first (`--script vuln` is noisy). Run `nmap -sC -sV -p- -oN notes/08-scan.txt your-ip`. For every open port, answer in your notes: what is it, should it be public, is the version current?

### Lab 8.2 — Close a gap, prove it
If the external scan shows anything not expected from `ss -tulpn`, investigate, then firewall it or bind it to localhost (Module 05). Re-scan and confirm it's now `filtered`/gone.

### Lab 8.3 — CVE triage
Take one version nmap reported. Search the NVD for CVEs affecting it. Record the highest CVSS, whether your distro has backported a fix, and whether your config is actually exposed.

### Lab 8.4 — Scan your own project
Run `trivy fs` on one of your repos plus `npm audit`/`pip-audit`. Fix or upgrade the highest-severity finding and re-scan to confirm it's gone.

### Lab 8.5 — Build `recon.sh`
This repo ships a starter `scripts/recon.sh` that scans a target you pass in, timestamps the output, and diffs against the last run so a newly-opened port jumps out. Read it, run it against your droplet twice, and open a port to see the diff fire.

## Check Yourself
- [ ] Difference between a vulnerability scan and an exploit, and why verify findings?
- [ ] In nmap output, what do open / closed / filtered each tell you? Which one means "firewall working"?
- [ ] What does `-sV` add and why does it matter for CVE work?
- [ ] Why might `ss -tulpn` and an external nmap disagree, and what does each disagreement mean?
- [ ] What do CVE and CVSS mean, and what three questions decide if a flagged CVE actually affects you?
- [ ] What does `trivy image` scan, and which columns drive your triage?
