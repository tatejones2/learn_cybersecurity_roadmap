# 08 — Recon & Vulnerability Scanning

Before you can secure a system, you need an honest inventory of what's exposed and what's weak — the same view an attacker builds. Run all of this against **your own** droplets only.

## Concepts

- **Recon** — discovering hosts, ports, services, and versions.
- **Vulnerability scanning** — matching what you found against known-weakness databases (CVEs).
- **A scan is not an exploit.** Scanning finds *potential* issues; confirming them is separate and must stay within your own systems.
- **CVE / CVSS** — CVE is a unique ID for a known vuln; CVSS is its 0–10 severity score.
- **False positives are normal** — always verify before acting.

> Legal note: nmap-ing your own droplet is fine. Scanning hosts you don't own violates DO's AUP and likely the law. Keep targets to your IPs, localhost, or authorized platforms.

## Tools

### nmap — host & service discovery
```bash
nmap -sV your-droplet-ip                 # service/version detection
nmap -sC -sV your-droplet-ip             # + default safe scripts
nmap -p- your-droplet-ip                 # all 65535 ports
nmap -sV --script vuln your-droplet-ip   # known-vuln scripts (noisy)
sudo nmap -sS your-droplet-ip            # SYN scan (needs root)
```
Read the output as: *which ports are open, what's running, what version, is that version current?*

### Compare: inside-out vs outside-in
```bash
sudo ss -tulpn          # what the host THINKS is listening
nmap -p- droplet-ip     # what's ACTUALLY reachable from outside
```
Differences reveal firewall gaps or forgotten services.

### Lynis — host self-audit
```bash
sudo lynis audit system
```
(Also in Module 05 — your main hardening feedback loop.)

### nikto — web server checks
```bash
nikto -h http://127.0.0.1:8080     # against your own test site
```

### Trivy — scan containers & dependencies for CVEs
```bash
trivy image nginx:latest           # CVEs in an image
trivy fs .                         # scan a project's dependencies
```

### Dependency scanning
```bash
npm audit            # Node projects
pip-audit            # Python
```

## Labs

### Lab 8.1 — Full external scan of your droplet
Snapshot first (version-detection scripts can be noisy). Run `nmap -sC -sV -p- your-ip`. For every open port ask: do I know what this is? Should it be public? Document findings in `notes/08-scan.md`.

### Lab 8.2 — Close the gap
If the external scan shows anything you didn't expect from `ss -tulpn`, investigate and either firewall it (Module 05) or bind it to localhost. Re-scan to confirm it's gone.

### Lab 8.3 — CVE triage
Take one service version nmap reported. Search the NVD (https://nvd.nist.gov) for CVEs affecting it. Is yours patched? What's the CVSS? Would it apply to your config?

### Lab 8.4 — Scan your own project
Run `trivy fs` on one of your repos and `npm audit`/`pip-audit` as appropriate. Fix or update the highest-severity finding.

### Lab 8.5 — Build a recon script
Write `scripts/recon.sh` that scans a target you pass in, saves timestamped output, and diffs against the last run so you notice when something new opens up.

## Check Yourself
- [ ] Difference between a vulnerability scan and an exploit.
- [ ] Why might `ss -tulpn` and an external nmap disagree?
- [ ] What do CVE and CVSS mean?
- [ ] Why verify a scanner's finding before acting on it?
