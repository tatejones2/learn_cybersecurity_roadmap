# 12 — Governance, Risk & Compliance (Applied Deep-Dive)

Security isn't only technical. GRC is how organizations decide what to protect, how much to spend, and how to prove it. Fewer commands here — so this module goes deep on **worked examples** you can actually produce, and ties straight into your Article Review coursework on information security management.

This is also a large, well-paid, less-saturated career lane. The skill is turning technical reality into decisions and evidence.

---

## 1. Governance — the document hierarchy

Precision matters; these words mean specific things:
- **Policy** — *what* and *why*, mandated by leadership. ("All remote access requires MFA.")
- **Standard** — specific, mandatory requirements that satisfy a policy. ("MFA = TOTP or FIDO2; SMS prohibited.")
- **Procedure** — step-by-step *how*. ("To enroll TOTP: … [your Module 06 steps].")
- **Guideline** — recommended, non-mandatory. ("Prefer a hardware key where practical.")

A policy without standards is a wish; a standard without a procedure doesn't get followed. Your Module 06 MFA work *is* a procedure — GRC is the layer that says why it's required and how you prove it happened.

---

## 2. Risk — made concrete

**Risk = Likelihood × Impact.** Two ways to express it:

### Qualitative (fast, subjective) — a risk matrix
Rate Likelihood and Impact each Low/Med/High; the cell gives priority:
```
Impact →      Low     Med     High
Likelihood
High          Med     High    Critical
Med           Low     Med     High
Low           Low     Low     Med
```

### Quantitative (money, for prioritizing spend)
- **SLE** (Single Loss Expectancy) = Asset Value × Exposure Factor (fraction lost per event).
- **ARO** (Annual Rate of Occurrence) = how many times per year.
- **ALE** (Annualized Loss Expectancy) = SLE × ARO.

**Worked example** — your droplet gets ransomware'd:
```
Asset value (data + rebuild time + reputation)  = $5,000
Exposure factor (fraction lost per incident)     = 0.8
SLE = 5000 × 0.8                                  = $4,000
ARO (expected times/year without controls)       = 0.5   (once every 2 years)
ALE = 4000 × 0.5                                  = $2,000/year
```
Now justify a control: if automated backups + patching cost you ~$50/year and cut ARO to 0.1, new ALE = $400. You spent $50 to avoid $1,600/year of expected loss. **That sentence is the entire value of quantitative risk** — it turns "we should patch" into a defensible budget decision.

### Risk treatments (pick one per risk)
**Mitigate** (add a control), **Transfer** (insurance/third party), **Accept** (document and live with it), **Avoid** (stop doing the risky thing). What's left after mitigation is **residual risk** — you accept that explicitly.

---

## 3. The risk register (your core GRC artifact)

A living table. One row per risk:

| ID | Risk | Asset | Likelihood | Impact | Inherent | Control(s) | Treatment | Residual | Owner | Status |
|----|------|-------|-----------|--------|----------|-----------|-----------|----------|-------|--------|
| R1 | SSH brute-force → account takeover | droplet | High | High | Critical | keys-only, fail2ban, MFA, IP allowlist | Mitigate | Low | Tate | Open |
| R2 | Unpatched package exploited | droplet | Med | High | High | unattended-upgrades, weekly review | Mitigate | Low | Tate | Open |
| R3 | Secret committed to git | repos | Med | High | High | gitleaks in CI, .gitignore | Mitigate | Med | Tate | In progress |
| R4 | Data loss (disk/ransomware) | data | Low | High | Med | automated snapshots, offsite copy | Mitigate | Low | Tate | Open |

**Inherent** = risk before controls; **Residual** = after. Watching inherent→residual drop across the register is how you *show* your hardening work paid off.

---

## 4. Compliance frameworks (what each is for)

| Framework | Use it for |
|-----------|-----------|
| **NIST CSF** | A mental model: Identify, Protect, Detect, Respond, Recover |
| **NIST SP 800-53 / 800-171** | US federal control catalogs |
| **ISO/IEC 27001** | International infosec management system (ISMS) certification |
| **CIS Controls v8** | Prioritized, practical control list — best starting point |
| **SOC 2** | Audited trust criteria for SaaS vendors |
| **PCI DSS** | Handling payment-card data |
| **HIPAA / GDPR / CCPA** | Health / EU & California privacy law |

### Controls taxonomy (you'll be asked this)
- **By function:** preventive (firewall), detective (auditd/logs), corrective (restore from snapshot), deterrent (login banner), compensating (an alternative when the ideal control isn't feasible).
- **By nature:** administrative (policies), technical (the tech), physical (locks).

---

## 5. Worked example — map YOUR work to NIST CSF

Everything you built in Modules 05–11, sorted into the five functions:
```
IDENTIFY  — asset inventory (ss -tulpn), risk register, dependency inventory (trivy)
PROTECT   — SSH hardening, UFW + Cloud Firewall, MFA, least-privilege sudo/DB, patching
DETECT    — auditd watches, AIDE, fail2ban, daily-report.sh, (Wazuh)
RESPOND   — IR runbook, ir-collect.sh, containment commands, postmortems
RECOVER   — snapshots, automated backups, credential rotation, rebuild-from-image
```
The **gaps** in that list are your roadmap. That mapping is a real deliverable interviewers love, because it proves you connect hands-on controls to a framework.

---

## 6. Metrics that matter

- **MTTD / MTTR** — mean time to detect / respond.
- **Patch latency** — days between a patch releasing and you applying it.
- **% assets with MFA**, **% with backups**.
- **Open vulns by severity** (from Module 08 scans), trended over time.
Good metrics are few, measurable, and tied to a decision.

---

## Labs

### Lab 12.1 — Build your risk register
Create `notes/12-risk-register.md` using the section-3 table. Fill in 8–10 **real** risks from everything you've learned, with honest inherent/residual ratings and the actual controls you've implemented. Keep it updated as you harden.

### Lab 12.2 — Do a quantitative risk calc
Pick one risk from your register. Estimate Asset Value, EF, ARO; compute SLE and ALE. Then estimate a control's cost and its effect on ARO, and compute the new ALE. Write the one-sentence justification (like section 2's example).

### Lab 12.3 — NIST CSF gap analysis
Sort your implemented controls into the five CSF functions (section 5). List every gap. That gap list becomes your next-steps plan — put it at the top of `PROGRESS.md`.

### Lab 12.4 — Write a one-page security policy
Draft an Acceptable Use + access policy for a small project (e.g. your baseball betting app or a hypothetical team): who gets access, how, MFA requirement, secret handling, incident steps. Short and real beats long and generic. Include one policy, its standard, and its procedure (section 1) so the hierarchy is visible.

### Lab 12.5 — Self-assess against CIS Controls IG1
Download CIS Controls v8 (free). Go through Implementation Group 1, marking each done / partial / not-started for your droplet. This is a genuine auditor skill and surfaces gaps you'll feel good closing.

### Lab 12.6 — Tie it to your coursework
Your Article Review is on information security management/compliance. Pick one framework above and, in your notes, connect a concept from the peer-reviewed article to a specific control you implemented in this repo. Theory backed by hands-on evidence is exactly what makes that paper strong.

## Check Yourself
- [ ] Policy vs standard vs procedure vs guideline — give an example of each from your own setup.
- [ ] Compute ALE for a scenario and use it to justify (or reject) a $X control.
- [ ] What's the difference between inherent and residual risk?
- [ ] Name the five NIST CSF functions and place two of your own controls in each.
- [ ] Give an example from your droplet of a preventive, a detective, and a corrective control.
- [ ] Which four treatments can you apply to a risk, and when is "accept" the right call?
