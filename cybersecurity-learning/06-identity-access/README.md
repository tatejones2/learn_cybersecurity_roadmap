# 06 — Identity & Access Management

The question "who can do what" is behind most real-world breaches.

## Concepts

### AuthN vs AuthZ
- **Authentication (AuthN):** proving who you are.
- **Authorization (AuthZ):** what you're allowed to do once authenticated.
Keep them distinct — a bug in either is a breach.

### Authentication factors
- **Something you know** — password, PIN
- **Something you have** — phone, hardware key (YubiKey), TOTP app
- **Something you are** — fingerprint, face
**MFA** = two or more *different* factors. Two passwords is not MFA.

### Passwords done right
- Length beats complexity — passphrases > `P@ss1!`
- Use a password manager (Bitwarden, 1Password, KeePassXC)
- Store with Argon2/bcrypt + salt (Module 04), never reversible
- Check breaches: https://haveibeenpwned.com
- NIST now says: no forced periodic rotation, no silly composition rules; do block known-breached passwords.

### MFA / 2FA types (weakest → strongest)
SMS codes < TOTP apps (Google Authenticator, Aegis) < push approval < **hardware keys / passkeys (FIDO2/WebAuthn)**. SMS is phishable and SIM-swappable — avoid when you can.

### Authorization models
- **DAC** — owner sets permissions (Linux file perms)
- **MAC** — system-enforced labels (SELinux/AppArmor)
- **RBAC** — permissions by role (most apps/cloud)
- **ABAC** — policy by attributes (context-aware)

### Least privilege & separation of duties
Give each user/service the minimum. Use separate accounts for separate jobs. Your app should connect to its database as a limited user, not as admin.

### Sessions & tokens
Cookies, JWTs, OAuth2/OIDC, API keys. Rules: short expiry, revocable, scoped, transmitted only over TLS, `HttpOnly`+`Secure` cookies.

## Labs

### Lab 6.1 — Add MFA to SSH (TOTP)
On your lab droplet:
```bash
sudo apt install libpam-google-authenticator
google-authenticator          # as your user; scan QR with an authenticator app; SAVE scratch codes
```
Edit `/etc/pam.d/sshd` add: `auth required pam_google_authenticator.so`
Edit `/etc/ssh/sshd_config`:
```
KbdInteractiveAuthentication yes
AuthenticationMethods publickey,keyboard-interactive
```
`sudo systemctl reload ssh`. **Keep a session open** and test from a new one. Now login needs key + code.

### Lab 6.2 — Least-privilege database user
```sql
-- Instead of using root/postgres for your app:
CREATE USER app WITH PASSWORD 'strong';
GRANT CONNECT ON DATABASE mydb TO app;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO app;
-- No DROP, no DDL. If the app is popped, the blast radius is smaller.
```

### Lab 6.3 — Audit who can become root
```bash
grep -Po '^sudo.+:\K.*' /etc/group        # members of sudo group
sudo cat /etc/sudoers /etc/sudoers.d/*     # explicit grants
awk -F: '$3==0{print $1}' /etc/passwd      # UID 0 accounts
```
Should anyone on this list not be there?

### Lab 6.4 — Breach check
Run your real email through HIBP. Enable MFA on GitHub, DigitalOcean, and your email *today* — these are your crown jewels.

## Check Yourself
- [ ] Why isn't "two passwords" MFA?
- [ ] Rank SMS, TOTP, and hardware keys, and say why.
- [ ] What's the difference between RBAC and ABAC?
- [ ] Why should your app's DB user not be the DB admin?
