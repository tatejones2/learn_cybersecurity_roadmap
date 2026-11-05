# 01 — Security Foundations

The mental models every security decision rests on.

## Concepts

### The CIA Triad
| Pillar | Meaning | Example attack | Example control |
|--------|---------|----------------|-----------------|
| **Confidentiality** | Only authorized people see data | Database leak | Encryption, access control |
| **Integrity** | Data isn't altered without authorization | Tampered config file | Hashes, signatures, file integrity monitoring |
| **Availability** | Systems work when needed | DDoS, ransomware | Backups, redundancy, rate limiting |

Extensions: **Authenticity**, **Non-repudiation** (you can't deny you did it — e.g. signed commits), **Privacy**.

### AAA
- **Authentication** — who are you? (password, key, MFA)
- **Authorization** — what are you allowed to do? (permissions, roles)
- **Accounting** — what did you do? (logs, audit trails)

### Threats, Vulnerabilities, Risk
- **Asset** — something of value (your droplet, your data, your reputation)
- **Vulnerability** — a weakness (outdated package, weak password)
- **Threat** — something that could exploit it (bot, attacker, insider, disk failure)
- **Risk = Likelihood × Impact**

Responses to risk: **mitigate, transfer** (insurance), **accept, avoid**.

### Defense in Depth
Layer controls so one failure isn't a breach:
```
Policy → Physical → Network (firewall) → Host (hardening) → App (input validation) → Data (encryption)
```

### Other Core Principles
- **Least privilege** — give the minimum access needed
- **Zero trust** — never trust by network location; always verify
- **Secure by default** — the default config should be the safe one
- **Separation of duties** — no single person/account can do everything
- **Attack surface** — every open port, user, package, and endpoint is something to defend. Shrink it.
- **Fail securely** — errors should deny access, not grant it

### Threat Actors
Script kiddies & bots (most of what hits your droplet) · cybercriminals (ransomware, fraud) · hacktivists · insiders · nation-states (APTs).

### Attack Models
- **Cyber Kill Chain** (Lockheed Martin): Recon → Weaponize → Deliver → Exploit → Install → C2 → Actions on Objectives
- **MITRE ATT&CK** — a matrix of real-world attacker tactics/techniques. Bookmark https://attack.mitre.org

### Threat Modeling (STRIDE)
| Letter | Threat | Violates |
|--------|--------|----------|
| S | Spoofing | Authentication |
| T | Tampering | Integrity |
| R | Repudiation | Non-repudiation |
| I | Information disclosure | Confidentiality |
| D | Denial of service | Availability |
| E | Elevation of privilege | Authorization |

## Labs

### Lab 1.1 — Watch real threats hit your droplet
```bash
sudo journalctl -u ssh --since "24 hours ago" | grep -i "failed\|invalid" | head -50
sudo journalctl -u ssh --since "24 hours ago" | grep -c "Failed password"
sudo fail2ban-client status sshd
```
Questions: How many attempts? What usernames do bots try? Which CIA pillar are they after?

### Lab 1.2 — Threat model your droplet
Create `notes/01-threat-model.md` with:
1. **Assets** — list everything on the droplet that matters
2. **Entry points** — every open port/service (`sudo ss -tulpn`)
3. **STRIDE** — one threat per letter for your setup
4. **Controls** — what currently mitigates each? What's missing?

### Lab 1.3 — Map an attack to ATT&CK
Pick an SSH brute-force attempt from Lab 1.1. Find its technique on ATT&CK (hint: *T1110 Brute Force*). Note the listed mitigations and which ones you already have.

## Check Yourself
- [ ] Give an example of an attack on each CIA pillar.
- [ ] What's the difference between a threat and a vulnerability?
- [ ] Why is defense in depth better than one strong control?
- [ ] Explain least privilege using your droplet as an example.
