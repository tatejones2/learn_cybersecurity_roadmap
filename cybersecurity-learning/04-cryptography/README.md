# 04 — Cryptography

You don't need to invent crypto — you need to use it correctly and know when it's broken.

## Concepts

### Hashing (one-way)
Fixed-length fingerprint of data. Can't be reversed. Used for integrity and password storage.
- **Good for integrity:** SHA-256, SHA-512
- **Broken — never trust for security:** MD5, SHA-1 (collisions exist)
- **For passwords specifically:** slow, salted hashes — **bcrypt, scrypt, Argon2** (never plain SHA-256)
- **Salt** = random per-password value so identical passwords hash differently; defeats rainbow tables.

```bash
sha256sum file.iso
echo -n "password" | sha256sum        # see why fast hashes are bad for passwords
```

### Symmetric encryption (one shared key)
Same key encrypts & decrypts. Fast. **AES** (AES-256-GCM is the modern default; GCM also gives integrity). Used for data at rest and inside TLS sessions.

```bash
# Encrypt/decrypt a file with AES
openssl enc -aes-256-gcm -salt -pbkdf2 -in secret.txt -out secret.enc
openssl enc -d -aes-256-gcm -pbkdf2 -in secret.enc -out secret.txt
```

### Asymmetric encryption (key pair)
Public key encrypts / verifies; private key decrypts / signs. Slower, solves key distribution.
- **RSA** (2048+ bits), **ECC / Ed25519** (smaller, modern)
- Powers SSH keys, TLS certificates, signed commits, PGP.

```bash
ssh-keygen -t ed25519 -C "you@example.com"   # modern SSH key
```

### Digital signatures
Sign with private key → anyone verifies with public key. Gives **authenticity + integrity + non-repudiation**. (Signed git commits, package signing, TLS certs.)

### TLS & PKI
- **Certificate** binds a public key to a domain, signed by a **Certificate Authority (CA)**.
- **Chain of trust:** Root CA → Intermediate → your cert. Your OS/browser trusts the roots.
- **Let's Encrypt** gives free, automated certs (Module 05/11).

```bash
# Inspect a site's certificate
openssl s_client -connect example.com:443 -servername example.com </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates
```

### Encoding ≠ encryption
Base64 and hex are **encoding** (reversible, no key, no security). Don't confuse "encoded" with "encrypted."

```bash
echo "not secret" | base64
echo "bm90IHNlY3JldAo=" | base64 -d
```

### Key management rules
- Private keys are `chmod 600`, never committed to git, never in logs.
- Rotate keys/secrets periodically. Use a secrets manager, not source code (Module 11).

## Labs

### Lab 4.1 — Prove a hash detects tampering
```bash
echo "deploy v1" > app.conf
sha256sum app.conf > app.conf.sha256
echo "evil" >> app.conf
sha256sum -c app.conf.sha256     # FAILED — integrity check works
```

### Lab 4.2 — Why fast hashes fail for passwords
```bash
# Crack a weak MD5 with a wordlist (your own test hash, lab droplet)
echo -n "password123" | md5sum          # make a target hash
# install hashcat or john, feed rockyou.txt — observe how fast it falls
```
Then compare: a bcrypt hash of the same password resists the same attack. **Lesson:** use Argon2/bcrypt.

### Lab 4.3 — Sign your git commits
```bash
ssh-keygen -t ed25519 -f ~/.ssh/git-signing
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/git-signing.pub
git config --global commit.gpgsign true
```
Add the public key to GitHub as a *signing* key. Now your commits show "Verified."

### Lab 4.4 — Read a real certificate chain
Use the `openssl s_client` command above on 3 sites. Who is each CA? When do certs expire?

## Check Yourself
- [ ] When do you use hashing vs symmetric vs asymmetric?
- [ ] Why is SHA-256 wrong for storing passwords but right for file integrity?
- [ ] What does a salt protect against?
- [ ] Explain the TLS chain of trust in one sentence.
