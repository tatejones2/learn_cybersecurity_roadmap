# Cybersecurity Learning Path

A hands-on, self-paced curriculum for learning cybersecurity principles — from fundamentals to defending (and ethically testing) real systems. Every module pairs concepts with labs you can run on your own DigitalOcean droplet.

> **Golden rule:** Only test systems you own or have *written* permission to test. Everything offensive in this repo targets your own droplet, local VMs, Docker containers, or legal practice platforms (TryHackMe, Hack The Box, OverTheWire, PicoCTF). See [00-lab-setup/README.md](00-lab-setup/README.md#rules-of-engagement).

---

## How to Use This Repo

1. Work through modules **in order** — later modules assume earlier ones.
2. Each module has:
   - **Concepts** — what you need to understand
   - **Commands / Examples** — things to type and observe
   - **Labs** — guided exercises on your droplet
   - **Check Yourself** — questions you should be able to answer before moving on
3. Keep notes in a `notes/` folder (one file per module). Writing it in your own words is how it sticks.
4. Track progress in [PROGRESS.md](PROGRESS.md).
5. Capstone projects live in [projects/](projects/README.md).

## Roadmap

| # | Module | Focus | Est. Time |
|---|--------|-------|-----------|
| 00 | [Lab Setup](00-lab-setup/README.md) | Safe environment, snapshots, rules of engagement | 2–3 hrs |
| 01 | [Security Foundations](01-foundations/README.md) | CIA triad, threats, risk, defense in depth | 3–4 hrs |
| 02 | [Linux for Security](02-linux/README.md) | Users, permissions, processes, services, logs | 6–8 hrs |
| 03 | [Networking](03-networking/README.md) | TCP/IP, ports, DNS, packets, firewalls | 6–8 hrs |
| 04 | [Cryptography](04-cryptography/README.md) | Hashing, symmetric/asymmetric, TLS, PKI | 4–6 hrs |
| 05 | [System Hardening](05-hardening/README.md) | SSH, UFW, fail2ban, updates, CIS benchmarks | 6–8 hrs |
| 06 | [Identity & Access](06-identity-access/README.md) | AuthN/AuthZ, MFA, least privilege, passwords | 3–4 hrs |
| 07 | [Web Application Security](07-web-security/README.md) | OWASP Top 10, Juice Shop, Burp Suite | 10–15 hrs |
| 08 | [Recon & Vulnerability Scanning](08-recon-scanning/README.md) | nmap, nikto, Lynis, Trivy | 5–6 hrs |
| 09 | [Logging, Monitoring & Detection](09-logging-monitoring/README.md) | journald, auditd, Wazuh, alerting | 6–8 hrs |
| 10 | [Incident Response & Forensics](10-incident-response/README.md) | IR lifecycle, triage, evidence | 4–6 hrs |
| 11 | [Cloud & Container Security](11-cloud-containers/README.md) | Docker, DO firewalls, secrets | 5–6 hrs |
| 12 | [Governance, Risk & Compliance](12-grc/README.md) | Frameworks, policies, risk registers | 3–4 hrs |
| — | [Projects](projects/README.md) | 10 capstone builds | ongoing |
| — | [Glossary](GLOSSARY.md) · [Resources](RESOURCES.md) | Reference | — |

## Suggested Repo Structure

```
cybersecurity-learning/
├── README.md
├── PROGRESS.md
├── GLOSSARY.md
├── RESOURCES.md
├── 00-lab-setup/ … 12-grc/
├── projects/
├── notes/          ← your own notes (create as you go)
└── scripts/        ← scripts you write during labs
```

## Career Map (where this leads)

- **Blue team:** SOC analyst, incident responder, detection engineer
- **Red team:** penetration tester, red teamer, bug bounty hunter
- **Builder:** DevSecOps, cloud security engineer, AppSec engineer
- **GRC:** compliance analyst, risk analyst, security auditor

Certs that line up with this path: CompTIA Security+ → (CySA+ or PenTest+) → OSCP / AWS Security / CISSP later.
