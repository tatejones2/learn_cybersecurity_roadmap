# 07 — Web Application Security (Command Deep-Dive)

Most things you expose on your droplet are web apps, and this is where most real attacks — and most bug-bounty income — live. This module teaches you to *find, understand, and fix* web flaws using `curl` and Burp against **your own** lab app.

> **Keep every vulnerable app bound to `127.0.0.1` and reach it over an SSH tunnel** (Module 00, Lab 0.3). Deliberately-weak apps get found and popped by bots within minutes if public. All targets here are your own Juice Shop / DVWA containers.

---

## The one idea behind almost every web vuln

**The server must never trust input, and must enforce authorization itself on every request.** Client-side checks (JavaScript validation, hidden fields, disabled buttons) are UX, not security — anyone can bypass them with `curl` or Burp. Most of the OWASP Top 10 is a specific consequence of forgetting this.

## OWASP Top 10 (2021) — recognize each

| # | Risk | In one line | Core fix |
|---|------|-------------|----------|
| A01 | Broken Access Control | reach data/actions that aren't yours (IDOR) | enforce authz server-side, deny by default |
| A02 | Cryptographic Failures | secrets in the clear, weak/old crypto | TLS everywhere, strong algorithms |
| A03 | Injection | input runs as code (SQL/OS/LDAP) | parameterized queries, never concatenate input |
| A04 | Insecure Design | the design itself is unsafe | threat model early |
| A05 | Security Misconfiguration | defaults, debug on, verbose errors | harden configs, disable debug in prod |
| A06 | Vulnerable Components | outdated libs with known CVEs | inventory + patch deps (Module 08) |
| A07 | Identification & Auth Failures | weak auth/sessions | strong auth, MFA, secure sessions (Module 06) |
| A08 | Software/Data Integrity Failures | unsigned updates, bad deserialization | verify signatures, secure CI/CD |
| A09 | Logging & Monitoring Failures | can't see attacks | log + alert (Module 09) |
| A10 | SSRF | server coerced into making requests | allowlist outbound, block metadata IP |

---

## 1. `curl` as a web-testing tool

`curl` sends exactly the request you tell it to — no browser "helping," no client-side validation. That's why it's a testing tool. (Core flags were covered in Module 03; here's how they apply to security.)

```bash
curl -i http://127.0.0.1:3000/rest/products       # -i = include response headers with the body
curl -s -i http://127.0.0.1:3000/ | grep -i '^x-\|content-security\|strict-transport'   # audit security headers
curl -b "token=abc" http://127.0.0.1:3000/account # -b = send a cookie (test session handling)
curl -X POST -H "Content-Type: application/json" \
     -d '{"email":"a@b.c","password":"x"}' \
     http://127.0.0.1:3000/rest/user/login        # reproduce a login request exactly
```
- `-X POST` sets the HTTP method; `-H` adds a header; `-d` is the body. Because you control every byte, you can test what the server does with input the UI would never send.

### Observe (not exploit) an access-control check — IDOR intuition
On your own lab app, request an object by ID, then change the ID:
```bash
curl -s http://127.0.0.1:3000/api/basket/1 | jq .
curl -s http://127.0.0.1:3000/api/basket/2 | jq .    # do you get someone else's basket?
```
If object #2 comes back without an ownership check, that's **IDOR / Broken Access Control (A01)**. The lesson isn't "change the number" — it's that the *server failed to verify the basket belongs to you*. The fix is a server-side `WHERE owner = current_user` check on every object access.

---

## 2. Injection, understood (A03)

Injection happens when input is glued into a command/query as **code** instead of **data**. The canonical SQL case:
```
-- Vulnerable backend builds a query by string concatenation:
"SELECT * FROM users WHERE email = '" + input + "'"
-- Input of:  ' OR '1'='1
-- produces:  SELECT * FROM users WHERE email = '' OR '1'='1'   ← always true
```
On your lab app you'll trigger this in the login form and see it return rows it shouldn't. **The point is the mechanism, and the one correct fix:**
```
-- Parameterized query: input is bound as DATA, never parsed as SQL
"SELECT * FROM users WHERE email = ?"   with the value passed separately
```
After you trigger it, rewrite the query parameterized and confirm the same input no longer works. *Finding is half the skill; fixing is the half that pays.*

---

## 3. XSS, understood (part of A03 family)

Cross-site scripting = attacker-controlled input is reflected into a page and runs as script in a victim's browser. Three types:
- **Reflected** — input echoed straight back in the response (e.g. a search term).
- **Stored** — input saved (a comment, profile field) and served to others later — worst, because it hits every viewer.
- **DOM** — client-side JS writes untrusted input into the page.

The fix is **context-aware output encoding** (HTML-encode `<` to `&lt;` etc.) plus a **Content-Security-Policy** header as defense-in-depth. On your lab app, trigger a reflected XSS, then apply output encoding and watch it render as harmless text.

---

## 4. Burp Suite (Community) — the core web-testing workflow

Burp sits between your browser and the app as a proxy, so you can see and modify every request. Install it on your **laptop**, point it at your tunneled lab app.

Workflow to learn (not a command, a muscle):
1. **Proxy → Intercept:** catch a request mid-flight; read exactly what the browser sends.
2. **Send to Repeater:** modify a parameter and resend it over and over — this is how you probe a single endpoint safely.
3. **Read the response:** status code, length, error messages. Differences reveal behavior.
4. **Decoder/Inspector:** base64/URL-decode tokens to understand them.

Burp teaches the central insight viscerally: the browser's restrictions don't exist at the HTTP layer. Whatever the UI "prevents," you can just send.

---

## 5. Harden your *real* nginx (the defender half)

Add security headers so your production site isn't the easy target. In your server block:
```nginx
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
      # HSTS: force HTTPS for a year. 'always' = send even on error responses.
add_header X-Content-Type-Options "nosniff" always;
      # stop the browser from MIME-sniffing a response into something executable
add_header X-Frame-Options "SAMEORIGIN" always;
      # block your pages from being framed elsewhere (clickjacking defense)
add_header Content-Security-Policy "default-src 'self'" always;
      # only load resources from your own origin — strong anti-XSS layer (tune per app)
add_header Referrer-Policy "strict-origin-when-cross-origin" always;
```
Reload and verify:
```bash
sudo nginx -t && sudo systemctl reload nginx     # -t tests config before reload (same discipline as sshd -t)
curl -I https://yourdomain.com                     # confirm the headers are present
```
Then grade yourself: https://securityheaders.com and https://www.ssllabs.com/ssltest. Aim for A.

---

## Labs (all on your LAB droplet, localhost-bound + tunneled)

### Lab 7.1 — Stand up OWASP Juice Shop
```bash
docker run -d --name juice -p 127.0.0.1:3000:3000 bkimminich/juice-shop
# laptop:  ssh -L 3000:127.0.0.1:3000 you@lab-droplet   →   http://localhost:3000
```
Juice Shop has a built-in challenge scoreboard mapped to OWASP categories. Work the easy tier; each solved challenge comes with an explanation and the fix. Record which OWASP category each maps to.

### Lab 7.2 — Learn Burp on Juice Shop
Proxy the tunneled app through Burp. Practice Intercept → Repeater on the login and a product endpoint. Write down one thing the HTTP layer let you do that the UI tried to prevent.

### Lab 7.3 — DVWA for the classic bugs, with source
```bash
docker run -d --name dvwa -p 127.0.0.1:8081:80 vulnerables/web-dvwa
```
Set security to **Low**, work SQLi / XSS / CSRF / file inclusion, then raise to **Medium/High** and watch the defenses change what's possible. Use DVWA's "View Source" button to compare vulnerable vs secure code side by side — that comparison is the lesson.

### Lab 7.4 — Fix one bug end to end
Take one SQLi you triggered. Rewrite the query parameterized, redeploy, and confirm the same payload now fails. Capture before/after in `notes/07-web.md`. This is the single most valuable exercise in the module.

### Lab 7.5 — Harden real nginx
Apply section 5 to your actual site, reload, verify headers with `curl -I`, and post your securityheaders.com + SSL Labs grades in your notes.

### Lab 7.6 — Structured practice (free, legal)
- **PortSwigger Web Security Academy** (by Burp's authors) — the best structured web-hacking labs anywhere.
- TryHackMe "Web Fundamentals", PicoCTF web challenges, Hack The Box.

## Check Yourself
- [ ] State the one idea behind most web vulns in a single sentence.
- [ ] Explain SQL injection's mechanism and the *one* correct fix (and why input validation alone isn't it).
- [ ] Reflected vs stored vs DOM XSS — which is worst and why? What defends against all three?
- [ ] What is IDOR, which OWASP category, and what server-side check prevents it?
- [ ] Why can `curl`/Burp ignore client-side validation entirely?
- [ ] What does each of the five nginx security headers do?
