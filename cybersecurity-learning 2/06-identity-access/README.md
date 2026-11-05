# 06 — Identity & Access Management (Command Deep-Dive)

"Who can do what" is behind most real breaches. This module explains the commands for authentication, MFA, and least-privilege, flag by flag.

---

## 1. The core distinction

- **Authentication (AuthN):** proving *who you are* (key, password, TOTP code).
- **Authorization (AuthZ):** what you're *allowed to do* once authenticated (sudoers, file perms, DB grants).
A bug in either is a breach. Most of this module is about making both minimal and verifiable.

---

## 2. Authentication factors & MFA

Three categories — MFA means **two different categories**, not two of the same:
- **Know** — password, PIN
- **Have** — phone (TOTP), hardware key (YubiKey)
- **Are** — fingerprint, face

Strength, weakest → strongest: SMS codes < TOTP apps < push approval < **hardware keys / passkeys (FIDO2/WebAuthn)**. SMS is phishable and SIM-swappable; avoid when you can.

---

## 3. Add TOTP MFA to SSH (hands-on, on your LAB droplet first)

This makes SSH require your key **and** a 6-digit code.

```bash
sudo apt install libpam-google-authenticator
google-authenticator
```
`google-authenticator` runs interactively and asks:
- **"Do you want authentication tokens to be time-based?"** → `y` (TOTP, the standard). It prints a QR code — scan it with an authenticator app (Aegis, Google Authenticator).
- **It shows emergency scratch codes** → **save these offline.** They're your way back in if you lose the phone.
- The remaining questions (update file, disallow reuse, rate-limit) → `y` to all; they tighten security sensibly.
This writes `~/.google_authenticator` (mode `600`, holds your secret).

Wire it into PAM (Pluggable Authentication Modules — how Linux stacks auth steps):
```bash
sudo nano /etc/pam.d/sshd
# add at the top:
auth required pam_google_authenticator.so
```
- `auth` — this line participates in the authentication phase.
- `required` — it **must** pass for login to succeed.
- `pam_google_authenticator.so` — the module that checks the TOTP code.

Tell SSH to actually use it:
```bash
sudo nano /etc/ssh/sshd_config.d/99-hardening.conf
```
```
KbdInteractiveAuthentication yes
AuthenticationMethods publickey,keyboard-interactive
        # Require BOTH: a valid key AND an interactive step (the TOTP code).
        # The comma means "all of these", i.e. true multi-factor.
```
Apply safely (same discipline as Module 05):
```bash
sudo sshd -t && sudo systemctl reload ssh
```
**Keep your current session open**, then log in from a new terminal — it should ask for your key *and* a code. Test before you trust it.

---

## 4. Authorization on Linux: sudo

### Read who can escalate
```bash
getent group sudo        # members of the 'sudo' group (they can become root)
     # getent queries the system account databases (local files + any directory). Cleaner than grepping /etc/group.
sudo cat /etc/sudoers              # the master policy — but DON'T edit it directly
sudo ls /etc/sudoers.d/            # drop-in policy files
```

### Edit sudo policy the safe way
```bash
sudo visudo                        # edits /etc/sudoers with a SYNTAX CHECK on save
sudo visudo -f /etc/sudoers.d/deploy   # edit a drop-in file, still syntax-checked
```
- `visudo` locks the file and **validates syntax before saving** — a broken sudoers can lock everyone out of root, so never edit it with a plain editor.

Grant *least privilege* instead of full root. Example line:
```
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart myapp
│      │    │      │         └─ exactly ONE command allowed
│      │    │      └─ no password prompt for it
│      │    └─ may run it as root
│      └─ on any host
└─ the user this applies to
```
That lets `deploy` restart one service and nothing else — a huge reduction from blanket `ALL=(ALL) ALL`.

### Verify from the user's side
```bash
sudo -l            # as that user: lists exactly what sudo permits them
sudo -l -U deploy  # as admin: check what 'deploy' is allowed (-U = for this user)
```

---

## 5. Least privilege for a database (real-world win)

Apps are compromised through their own bugs; if the app connects as DB admin, the attacker inherits admin. Give it a scoped user instead.

PostgreSQL example:
```bash
sudo -u postgres psql        # open psql as the postgres superuser
```
```sql
CREATE USER app WITH PASSWORD 'use-a-long-random-one';
GRANT CONNECT ON DATABASE mydb TO app;      -- may connect
\c mydb                                       -- switch into the database
GRANT USAGE ON SCHEMA public TO app;          -- may use the schema
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO app;
-- Deliberately NOT granted: DROP, DELETE, DDL, superuser.
-- If the app is popped, the attacker can read/write rows but can't drop tables or escalate.
```
The principle: enumerate the *minimum* verbs the app truly needs, grant those, nothing more.

---

## 6. Account auditing (run periodically)

```bash
awk -F: '$3==0{print $1}' /etc/passwd            # UID-0 accounts — expect only 'root'
getent passwd | awk -F: '$7 ~ /(bash|sh|zsh)$/'  # which accounts have real login shells?
sudo lastlog                                      # last login time per account (never-logged-in = suspicious if it has a shell)
last -n 20                                         # recent successful logins (who/where/when)
sudo passwd -S tate                                # -S = status: is the password locked/set? when does it expire?
sudo awk -F: '($2=="" ){print $1}' /etc/shadow     # accounts with EMPTY passwords — fix immediately
```
Read these as "does anyone have more access, or a more usable login, than they should?"

---

## 7. Sessions, tokens & secrets (app-level AuthN/AuthZ)

Concepts you'll apply when reviewing your own apps (Module 07):
- **Cookies:** set `HttpOnly` (JS can't read it → blunts XSS theft), `Secure` (HTTPS only), `SameSite=Lax/Strict` (blunts CSRF).
- **JWT / OAuth2 / OIDC:** short expiry, scoped, revocable, transmitted only over TLS.
- **API keys:** scope to least privilege, rotate, never commit to git (Module 11 scans for leaks).

---

## Labs

### Lab 6.1 — TOTP MFA on SSH (lab droplet)
Do section 3 end-to-end. Confirm a new login needs key + code, and that your scratch codes work. Document the PAM/sshd lines and what each does in `notes/06-identity.md`.

### Lab 6.2 — Least-privilege sudo rule
Create a `deploy` user and a `visudo` drop-in that lets it restart exactly one service with `NOPASSWD`, nothing else. Prove it: `sudo -l -U deploy`, then as `deploy` try the allowed command (works) and a different sudo command (denied).

### Lab 6.3 — Scoped database user
Spin up Postgres in Docker, create the scoped `app` user from section 5, connect as it, and *prove* it can `SELECT`/`INSERT` but not `DROP TABLE`. Write down why that shrinks blast radius.

### Lab 6.4 — Account audit sweep
Run every command in section 6 against your droplet. In your notes, justify each human account, each shell, and confirm exactly one UID-0 account and zero empty passwords.

### Lab 6.5 — Real-world MFA (do this today)
Enable MFA on GitHub, DigitalOcean, and your email — your actual crown jewels. Prefer an authenticator app or passkey over SMS. Run your email through https://haveibeenpwned.com.

## Check Yourself
- [ ] Why isn't "a password plus a security question" true MFA?
- [ ] In the PAM line `auth required pam_google_authenticator.so`, what does each of the three fields mean?
- [ ] Why edit sudoers with `visudo` and never a plain editor?
- [ ] Write a sudoers line that lets user `web` run only `nginx -t` as root with no password.
- [ ] Why should your app's DB user lack `DROP`/DDL rights?
- [ ] What do `HttpOnly`, `Secure`, and `SameSite` each defend against?
