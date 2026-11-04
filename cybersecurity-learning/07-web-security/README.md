# 07 — Web Application Security

Most things you expose on your droplet are web apps. This is the biggest module because it's where most real attacks and most bug-bounty income live.

## Concepts — OWASP Top 10 (2021)

The industry's canonical list of web risks. Understand each one as both attacker and defender.

| # | Risk | What it is | Core defense |
|---|------|-----------|--------------|
| A01 | **Broken Access Control** | Users reach data/actions they shouldn't (IDOR, missing checks) | Enforce authz server-side on every request; deny by default |
| A02 | **Cryptographic Failures** | Secrets in plaintext, weak/old crypto, no TLS | TLS everywhere; strong algorithms; don't roll your own |
| A03 | **Injection** | Untrusted input runs as code (SQL, OS, LDAP) | Parameterized queries; never concatenate input into commands |
| A04 | **Insecure Design** | The flaw is in the design, not a bug | Threat model; secure design patterns |
| A05 | **Security Misconfiguration** | Default creds, verbose errors, open buckets | Harden configs; disable debug in prod |
| A06 | **Vulnerable Components** | Outdated libraries with known CVEs | Inventory + patch dependencies |
| A07 | **ID & Auth Failures** | Weak passwords, broken sessions, no MFA | Strong auth, MFA, secure sessions |
| A08 | **Software & Data Integrity** | Unsigned updates, insecure deserialization, CI/CD tampering | Verify signatures; secure the pipeline |
| A09 | **Logging & Monitoring Failures** | Can't detect or investigate attacks | Log security events; alert; Module 09 |
| A10 | **SSRF** | Server tricked into making requests it shouldn't | Validate/allowlist outbound URLs |

### The one idea behind most of these
**Never trust input, and enforce authorization on the server for every request.** Client-side checks are UX, not security.

### Key defenses to understand
- **Input validation** (allowlist) + **output encoding** (context-aware: HTML, JS, URL)
- **Parameterized queries / prepared statements** — the fix for SQL injection
- **CSP, HSTS, X-Content-Type-Options, X-Frame-Options** — security headers
- **CSRF tokens / SameSite cookies** — stop cross-site request forgery
- **Rate limiting** on auth endpoints
- **A WAF** (e.g. ModSecurity, Cloudflare) as a layer, not a substitute

### Common vulnerability classes (recognize them)
- **XSS** (reflected/stored/DOM) — attacker's script runs in a victim's browser
- **SQLi** — input alters a database query
- **IDOR** — `/invoice/123` → change to `124` and see someone else's
- **SSRF** — make the server fetch `http://169.254.169.254/` (cloud metadata)
- **Path traversal** — `../../etc/passwd`
- **Auth/session flaws** — predictable tokens, no expiry

## Labs (all on your LAB droplet, bound to localhost + SSH tunnel)

> Vulnerable apps attract real bots. **Never** expose these publicly. Run them on `127.0.0.1` and tunnel in (Module 00, Lab 0.3).

### Lab 7.1 — Stand up OWASP Juice Shop
```bash
docker run -d --name juice -p 127.0.0.1:3000:3000 bkimminich/juice-shop
# laptop: ssh -L 3000:127.0.0.1:3000 you@lab-droplet  →  http://localhost:3000
```
Juice Shop is a modern, intentionally vulnerable app with a built-in scoreboard of challenges. Work the easy tiers first; each maps to an OWASP category. It teaches you to *find* and *understand* flaws, then shows the fix.

### Lab 7.2 — Learn Burp Suite (Community)
Install Burp on your laptop, proxy the Juice Shop traffic through it. Practice: intercepting requests, Repeater (modify & resend), and reading how the app responds. This is the core skill of web testing.

### Lab 7.3 — DVWA for the classic bugs
```bash
docker run -d --name dvwa -p 127.0.0.1:8081:80 vulnerables/web-dvwa
```
Set security to "Low," work each bug (SQLi, XSS, CSRF, file inclusion), then raise it to "Medium/High" and see how the defenses change what's possible. Read DVWA's "View Source" to compare vulnerable vs secure code side by side.

### Lab 7.4 — Fix a bug, don't just find it
For one SQLi you triggered, rewrite the backend query as a parameterized statement and confirm the attack no longer works. **Finding is half the skill; fixing is the half that pays.**

### Lab 7.5 — Add security headers to your real nginx
```nginx
add_header Strict-Transport-Security "max-age=31536000" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-Frame-Options "SAMEORIGIN" always;
add_header Content-Security-Policy "default-src 'self'" always;
```
Test your site at https://securityheaders.com and https://ssllabs.com/ssltest.

### Lab 7.6 — Legal practice platforms
- **PortSwigger Web Security Academy** (free, by the Burp authors) — the best structured web-hacking labs anywhere.
- **PicoCTF**, **TryHackMe** (Web Fundamentals path), **Hack The Box**.

## Check Yourself
- [ ] Explain SQL injection and the one correct fix.
- [ ] Difference between reflected, stored, and DOM XSS.
- [ ] What is IDOR and which OWASP category is it?
- [ ] Why are client-side validation checks not a security control?
- [ ] What does HSTS do?
