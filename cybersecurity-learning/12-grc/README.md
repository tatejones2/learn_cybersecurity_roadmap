# 12 — Governance, Risk & Compliance

Security isn't only technical. GRC is how organizations decide what to protect, how much to spend, and how to prove they're doing it. This is also a large, well-paid, less-saturated career lane — and it connects directly to your Article Review coursework on information security management.

## Concepts

### Governance
Who sets security direction and holds accountability. Policies, standards, and the tone from leadership. **Policy** (what & why) → **Standard** (specific requirements) → **Procedure** (step-by-step) → **Guideline** (recommendations).

### Risk management
- **Risk = Likelihood × Impact** (Module 01).
- **Risk register** — a living list of risks, each with owner, likelihood, impact, treatment, status.
- **Treatments:** mitigate, transfer, accept, avoid.
- **Qualitative** (High/Med/Low) vs **quantitative** (ALE = SLE × ARO — annualized loss expectancy).
- **Residual risk** — what's left after controls.

### Compliance & frameworks
| Framework | What it's for |
|-----------|---------------|
| **NIST Cybersecurity Framework (CSF)** | Identify, Protect, Detect, Respond, Recover — great mental model |
| **NIST SP 800-53 / 800-171** | US federal control catalogs |
| **ISO/IEC 27001** | International infosec management system (ISMS) standard |
| **CIS Controls** | Prioritized, practical control list — start here |
| **SOC 2** | Trust criteria audited for SaaS vendors |
| **PCI DSS** | Payment card data |
| **HIPAA / GDPR / CCPA** | Health / EU & CA privacy regulations |

### Controls taxonomy
- **By type:** preventive (firewall), detective (IDS/logs), corrective (restore), deterrent (banner), compensating (alternative when the ideal isn't possible).
- **By nature:** administrative (policies), technical (tech controls), physical (locks).

### Key documents
Security policy, Acceptable Use Policy, Incident Response Plan (Module 10), Business Continuity / Disaster Recovery (BCP/DRP), Data Classification policy, risk register.

### Metrics that matter
MTTD (mean time to detect), MTTR (mean time to respond), patch latency, % assets with MFA, open-vuln count by severity.

## Labs

### Lab 12.1 — Build a risk register for your droplet
Create `notes/12-risk-register.md` as a table: Risk | Asset | Likelihood | Impact | Current control | Treatment | Owner | Status. Fill in 8–10 real risks from everything you've learned (weak SSH, unpatched packages, exposed service, leaked secret, no backups…).

### Lab 12.2 — Map your work to NIST CSF
Take the controls you've actually implemented (Modules 05–11) and sort them under Identify / Protect / Detect / Respond / Recover. Where are your gaps? That gap list is a roadmap.

### Lab 12.3 — Write a one-page security policy
Draft an Acceptable Use + access policy for a small project (e.g. your baseball betting app or a hypothetical team). Who gets access, how, MFA requirement, how secrets are handled, what happens on incident. Short and real beats long and generic.

### Lab 12.4 — Self-assess against CIS Controls IG1
Download the CIS Controls v8 (free). Go through Implementation Group 1 and mark each as done / partial / not started for your droplet. This is a genuine audit skill.

### Lab 12.5 — Tie it to your coursework
Your Article Review assignment is on information security management/compliance. Pick one framework above, and in your notes connect a concept from the peer-reviewed article to a control you implemented in this repo. Theory + hands-on evidence is exactly what makes a strong paper.

## Check Yourself
- [ ] Policy vs standard vs procedure — give an example of each.
- [ ] What's in a risk register row?
- [ ] Name the five NIST CSF functions.
- [ ] Give an example of a preventive, a detective, and a corrective control from your own droplet.
- [ ] What is residual risk?
