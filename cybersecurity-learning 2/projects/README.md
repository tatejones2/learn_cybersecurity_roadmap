# Capstone Projects

Projects are where learning turns into a portfolio. Each one is something you can put on GitHub and talk about in an interview. Aim to finish 4–5 of these. Document each in its own folder with a README: what you built, why, screenshots, and what you learned.

> Keep all offensive/testing work on systems you own (your droplets, local VMs, authorized platforms).

---

## 1. Automated Droplet Hardening Script
**Modules:** 02, 05
Build an idempotent `harden.sh` that takes a fresh Ubuntu droplet to a solid baseline: updates + unattended-upgrades, SSH hardening, UFW default-deny, fail2ban, sysctl tweaks, and a Lynis run at the end that prints the score. Bonus: make it a reusable repo with a README and a before/after Lynis comparison.
**Deliverable:** repo + documented Lynis score improvement.

## 2. Personal Detection Lab (mini-SIEM)
**Modules:** 09
Set up auditd + AIDE + a daily detection script that reports failed/accepted logins, new sudo commands, rogue UID-0 accounts, and file changes in `/etc`. Stretch: deploy single-node Wazuh and enroll the droplet as an agent.
**Deliverable:** scripts + sample daily report + a screenshot of a detection firing.

## 3. "Capture Your Own Flag" — Attack & Defend
**Modules:** 07, 08, 10
On a lab droplet, stand up a deliberately weak setup (localhost-bound). Document finding the weaknesses with nmap/nikto/Burp, exploiting them in your own lab, then fixing each and proving the fix. The write-up *is* the project.
**Deliverable:** a vuln→fix report with evidence for 3–5 issues.

## 4. Web App Security Review
**Modules:** 04, 07
Take one of your own apps (e.g. the baseball betting app) and do a real security review: authn/authz checks, input validation, security headers, dependency scan (npm/pip audit), secrets handling, TLS config. Produce a findings report with severity ratings and fixes.
**Deliverable:** a professional-style security assessment of your own app.

## 5. Incident Response Simulation
**Modules:** 09, 10
Script a benign "compromise" on a lab droplet (fake backdoor user + cron persistence + odd outbound). Detect it, work all six IR phases, restore from snapshot, and write a blameless postmortem with a timeline.
**Deliverable:** IR runbook + collection script + postmortem.

## 6. TLS / PKI Deep Dive
**Modules:** 04
Set up HTTPS on a real domain with Let's Encrypt + nginx, get an A on SSL Labs, enable HSTS, automate renewal, and write up how the chain of trust works end to end.
**Deliverable:** live HTTPS site + SSL Labs A screenshot + explainer.

## 7. Container Security Pipeline
**Modules:** 08, 11
Take a Dockerized app, harden the Dockerfile (non-root user, pinned minimal base), add Trivy scanning and gitleaks to a GitHub Actions workflow that fails the build on high-severity findings.
**Deliverable:** repo with a working security CI pipeline.

## 8. Network Traffic Analysis
**Modules:** 03
Capture traffic for a few scenarios (TLS handshake, DNS lookup, an HTTP vs HTTPS request) and analyze them in Wireshark. Explain what's visible to a network eavesdropper in each case.
**Deliverable:** pcap files + annotated analysis.

## 9. Risk Assessment & Policy Pack
**Modules:** 01, 12
Produce a real GRC bundle for your droplet/projects: a risk register, a NIST CSF gap analysis, and a one-page security policy. Tie at least one section to your Article Review coursework.
**Deliverable:** risk register + CSF mapping + policy doc.

## 10. CTF Progress Portfolio
**Modules:** all
Work through structured labs — PortSwigger Web Security Academy, TryHackMe paths, OverTheWire Bandit, PicoCTF — and keep a writeups folder (for solved/retired challenges, respecting each platform's rules). Consistent writeups are gold in interviews.
**Deliverable:** a `writeups/` folder that grows over time.

---

### How to present a project
Each project folder should have:
```
projects/01-hardening/
├── README.md        ← problem, approach, result, screenshots, lessons
├── scripts/
└── evidence/        ← scan outputs, screenshots, reports
```
A clear README that shows your thinking beats a pile of code with no explanation.
