# 04 — Cryptography (Command Deep-Dive)

You don't need to invent crypto — you need to use it correctly and recognize when it's broken. This module explains the `openssl`, hashing, and key commands flag by flag, with annotated output.

> `openssl` is the tool you'll use most here. It's a giant toolbox with sub-commands: `openssl <subcommand> [options]`. See them all with `openssl help`.

---

## 1. Hashing (one-way fingerprints)

A hash maps any input to a fixed-length value you can't reverse. Used for **integrity** (did this change?) and **password storage** (done right).

```bash
sha256sum file.iso
# e3b0c44298fc1c149afbf4c8996fb924...  file.iso
# └──────────────┬──────────────────┘  └── the file
#                └─ the 256-bit digest in hex (64 hex chars = 32 bytes = 256 bits)
```
Change one byte of the file and the entire digest changes unpredictably — that's the property that makes it useful for detecting tampering.

```bash
echo -n "hello" | sha256sum
```
- `echo -n` — the `-n` suppresses the trailing newline. **This matters:** `echo "hello"` hashes `hello\n`, a different value. Crypto is unforgiving about exact bytes.
- The `|` pipes the text into `sha256sum`'s standard input (so it hashes the text, not a file).

Verify a downloaded file against a published checksum:
```bash
sha256sum -c SHASUMS256.txt      # -c = check: read "hash filename" lines and verify each
# file.iso: OK
```

**Algorithm choices — this is the security part:**
- `sha256sum`, `sha512sum` — good for **integrity**.
- `md5sum`, `sha1sum` — **broken** (collisions are practical). Fine for a non-security checksum, never for security.
- **For passwords, none of the above** — they're too *fast*, which helps attackers brute-force. Use deliberately slow, salted algorithms: **Argon2, bcrypt, scrypt**.

See why fast hashing is wrong for passwords:
```bash
time (for i in $(seq 1 1000000); do echo -n "guess$i" | sha256sum >/dev/null; done)
```
- `time ( … )` — report how long the command took. You'll hash a *million* candidates in seconds — that's exactly what a password cracker does. A slow hash (bcrypt) would take hours, which is the point.

---

## 2. Encoding is NOT encryption (common confusion)

```bash
echo -n "not secret" | base64        # bm90IHNlY3JldA==
echo -n "bm90IHNlY3JldA==" | base64 -d   # -d = decode → "not secret"
```
Base64 and hex are **reversible with no key** — they're for safely representing bytes as text, not for secrecy. If you can decode it without a key, it was never encrypted. Attackers base64-encode payloads to evade naive filters; recognizing `==`-padded blobs in logs is a useful skill.

```bash
xxd file | head        # view raw bytes as hex + ASCII (great for inspecting file headers / "magic bytes")
```

---

## 3. Symmetric encryption (one shared key)

Same key encrypts and decrypts. Fast; used for data at rest and inside TLS.

```bash
openssl enc -aes-256-gcm -salt -pbkdf2 -in secret.txt -out secret.enc
```
- `enc` — the encryption sub-command.
- `-aes-256-gcm` — the cipher: AES with a 256-bit key in GCM mode. **GCM is "authenticated"** — it also detects tampering, so you get confidentiality *and* integrity. Prefer it over old modes like CBC.
- `-salt` — add a random salt so encrypting the same file twice gives different output (defeats precomputation).
- `-pbkdf2` — derive the key from your passphrase using PBKDF2, which is slow on purpose (resists brute-forcing the passphrase). Without it, openssl uses a weak legacy derivation — always include it.
- `-in` / `-out` — input and output files.

Decrypt (note `-d`):
```bash
openssl enc -d -aes-256-gcm -pbkdf2 -in secret.enc -out secret.txt
```
Generate a strong random key or password while you're here:
```bash
openssl rand -base64 32      # 32 random bytes, base64-encoded — a solid secret/key
openssl rand -hex 16         # 16 random bytes as hex — e.g. a token
```
- `rand` — cryptographically secure random bytes. `-base64`/`-hex` set the encoding; the number is how many **bytes**.

---

## 4. Asymmetric encryption & keys (a key *pair*)

Public key encrypts/verifies; private key decrypts/signs. Solves key distribution; powers SSH, TLS, signing.

### Generate an SSH key (you'll do this for real)
```bash
ssh-keygen -t ed25519 -C "tate@example.com"
```
- `-t ed25519` — key **type**. Ed25519 is modern, fast, and short; prefer it over RSA. Use `-t rsa -b 4096` only when something requires RSA.
- `-C "…"` — a **comment** label (often your email) stored in the public key, to identify it later.
- It writes two files: `~/.ssh/id_ed25519` (private — guard with your life, mode `600`) and `~/.ssh/id_ed25519.pub` (public — safe to share).
- It prompts for a **passphrase** — say yes; it encrypts the private key at rest so a stolen file isn't instantly usable.

Inspect a key's fingerprint:
```bash
ssh-keygen -lf ~/.ssh/id_ed25519.pub   # -l show fingerprint, -f the file
```

### Raw RSA keys with openssl (to see the mechanics)
```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out private.pem
openssl pkey -in private.pem -pubout -out public.pem    # extract the public key from the private one
```
- `genpkey` — generate a private key; `-pkeyopt rsa_keygen_bits:2048` sets size.
- `pkey -pubout` — derive the public half. Notice you can always get the public key *from* the private one, never the reverse — that asymmetry is the whole idea.

---

## 5. Digital signatures (authenticity + integrity + non-repudiation)

Sign with your private key; anyone verifies with your public key.
```bash
openssl dgst -sha256 -sign private.pem -out file.sig file.txt     # create signature
openssl dgst -sha256 -verify public.pem -signature file.sig file.txt   # verify
# Verified OK
```
- `dgst` — digest/sign sub-command; `-sha256` the hash to sign; `-sign`/`-verify` the operation; `-signature` the sig file to check.
If `file.txt` changes by one byte, verification fails — proving both *who* signed and that it's *unaltered*.

---

## 6. TLS & certificates (PKI in practice)

### Inspect any site's certificate
```bash
openssl s_client -connect example.com:443 -servername example.com </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates
```
Piece by piece:
- `s_client -connect host:443` — open a real TLS connection (a debugging TLS client).
- `-servername example.com` — send **SNI**, telling the server which cert you want (needed when many sites share an IP). Omit it and you may get the wrong/default cert.
- `</dev/null` — feed empty input so the client closes instead of waiting for you to type.
- `2>/dev/null` — hide the verbose handshake diagnostics on stderr.
- `| openssl x509 …` — pipe the server's cert into the `x509` parser.
  - `-noout` — don't re-print the raw cert.
  - `-subject` — who the cert is for (the domain).
  - `-issuer` — which CA signed it.
  - `-dates` — `notBefore`/`notAfter` validity window (spot soon-to-expire certs).

See the full chain and handshake details:
```bash
openssl s_client -connect example.com:443 -servername example.com -showcerts </dev/null
```
`-showcerts` dumps every cert from your server up toward the root — that's the **chain of trust**: your cert → intermediate(s) → a root your OS already trusts.

Inspect a local cert/CSR file:
```bash
openssl x509 -in cert.pem -noout -text     # full human-readable cert (extensions, SANs, key usage)
openssl req  -in req.csr  -noout -text     # read a certificate signing request
```

### Check a cert's expiry quickly
```bash
echo | openssl s_client -connect example.com:443 -servername example.com 2>/dev/null \
  | openssl x509 -noout -enddate
# notAfter=Jan 15 23:59:59 2027 GMT
```
Automating this check is a legit monitoring project (expired certs cause outages).

---

## Labs

### Lab 4.1 — Prove a hash detects tampering
```bash
echo "deploy v1" > app.conf
sha256sum app.conf > app.conf.sha256     # save the known-good hash
echo "evil backdoor" >> app.conf          # tamper (>> appends)
sha256sum -c app.conf.sha256               # app.conf: FAILED
```
This is exactly how file-integrity monitoring (Module 09) works under the hood.

### Lab 4.2 — Feel the speed difference
Run the `time` million-hash loop from section 1. Then read why bcrypt/Argon2 exist. Write the takeaway in `notes/04-crypto.md`: fast hash = good for integrity, bad for passwords.

### Lab 4.3 — Sign your git commits (real, useful)
```bash
ssh-keygen -t ed25519 -f ~/.ssh/git-signing -C "git signing key"
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/git-signing.pub
git config --global commit.gpgsign true    # sign every commit automatically
```
Add the **public** key to GitHub as a *Signing* key (Settings → SSH and GPG keys). Your commits now show "Verified." Verify locally:
```bash
git log --show-signature -1
```

### Lab 4.4 — Read three real certificate chains
Run the `s_client … x509` inspection on three sites you use. For each note: issuer (CA), expiry date, and how many certs are in the chain (`-showcerts`). Which CAs keep showing up?

### Lab 4.5 — Encrypt and decrypt a file round-trip
Encrypt a file with AES-256-GCM (section 3), confirm the `.enc` is unreadable (`cat`/`xxd` it), then decrypt and diff against the original:
```bash
diff secret.txt secret.decrypted && echo "round-trip OK"
```

## Check Yourself
- [ ] When do you use hashing vs symmetric vs asymmetric? Give one real example of each from this module.
- [ ] Why is SHA-256 right for file integrity but wrong for passwords? What do you use instead?
- [ ] What does a salt defend against, and what does `-pbkdf2` add on top?
- [ ] Explain the `s_client -connect … | openssl x509 -subject -issuer -dates` pipeline, flag by flag.
- [ ] Why can you derive a public key from a private key but not vice versa, and why does that make signatures work?
- [ ] Is base64 encryption? Defend your answer.
