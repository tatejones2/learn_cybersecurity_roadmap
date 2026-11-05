# 03 — Networking (Command Deep-Dive)

Attacks travel over the network. This module explains the commands that let you see, test, and read that traffic — flag by flag, output field by output field.

> Run these against **your own** droplet/domain only. Reading your own traffic is how you learn; reading or probing other people's is where the law and your provider's AUP draw the line.

---

## Mental model first

A request to your droplet climbs a stack of layers, and each layer has commands that inspect it:
```
Application  (HTTP, DNS, SSH)        → curl, dig
Transport    (TCP/UDP, ports)        → ss, nc, nmap
Internet     (IP, routing)           → ip, ping, traceroute
Link         (MAC, interface)        → ip link, tcpdump
```
When something "doesn't connect," you debug **down the stack**: DNS resolves? (dig) → host reachable? (ping) → port open? (nc) → service answering? (curl).

---

## 1. `ip` — interfaces, addresses, routes

`ip` replaced the old `ifconfig`/`route`. It's the authoritative tool for "what's my network config."

```bash
ip addr        # (or 'ip a') show all interfaces and their IP addresses
```
Reading the output:
```
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 ...
    inet 203.0.113.10/24 brd 203.0.113.255 scope global eth0
    inet6 fe80::.../64 scope link
```
- `eth0` — the interface name (your public NIC on a droplet).
- `<...UP,LOWER_UP>` — flags; `UP` means admin-enabled, `LOWER_UP` means the cable/link is live.
- `inet 203.0.113.10/24` — the IPv4 address and its subnet mask in CIDR. `/24` = the first 24 bits are the network, leaving 256 addresses on this subnet.
- `scope global` — routable (public); `scope host` would be loopback-only.

```bash
ip route       # (or 'ip r') the routing table — where packets go
# default via 203.0.113.1 dev eth0     ← the 'default route' = your gateway to the internet
# 203.0.113.0/24 dev eth0 ...          ← directly-connected subnet
```
The `default via X` line is your **gateway**: anything not on a local subnet is sent there. If this is missing or wrong, you have no internet — a first thing to check.

```bash
ip -s link     # -s = statistics: packets/errors/drops per interface
ip neigh       # the ARP table (IP ↔ MAC mappings your host has learned)
```

---

## 2. `ping` — is the host reachable (layer 3)

```bash
ping -c 4 1.1.1.1
```
- `-c 4` — send exactly 4 packets then stop (without it, ping runs forever; `Ctrl-C` to stop).
- Other useful flags: `-i 0.2` interval between packets, `-W 1` per-packet timeout, `-s 1400` payload size (MTU testing).

Output:
```
64 bytes from 1.1.1.1: icmp_seq=1 ttl=57 time=12.3 ms
...
4 packets transmitted, 4 received, 0% packet loss, time 3004ms
rtt min/avg/max/mdev = 12.1/12.6/13.0/0.3 ms
```
- `time=12.3 ms` — round-trip latency. `ttl=57` — "time to live," decremented by each router; a lower-than-expected TTL hints at more hops.
- `0% packet loss` — the health summary. Loss or no reply can mean the host is down, **or** that ICMP is firewalled (many servers drop ping on purpose — so "no ping" ≠ "host down"). That nuance matters when you scan later.

---

## 3. `traceroute` — the path packets take

```bash
traceroute 1.1.1.1
```
Shows each router ("hop") between you and the target, with latency to each. It works by sending packets with increasing TTL (1, 2, 3…) so each successive router reports back. Useful for finding *where* a connection slows or dies. `* * *` on a line means that hop didn't reply (often filtered) — not necessarily a problem.
```bash
traceroute -T -p 443 example.com   # -T = use TCP SYN instead of UDP, -p 443 = to port 443
```
TCP mode often gets through firewalls that block the default UDP probes.

---

## 4. `ss` — your own open ports (the security-critical one)

Covered in depth in Module 02, but it's a networking tool too. The one command to burn into memory:
```bash
sudo ss -tulpn
```
`-t` TCP, `-u` UDP, `-l` listening only, `-p` owning process, `-n` numeric. The key question for every line: **is this bound to `0.0.0.0` (internet-facing) or `127.0.0.1` (local only), and does it need to be?** This is your inside-out view of attack surface. Later you'll compare it to the outside-in view from nmap.

---

## 5. `nc` (netcat) — test a single port, move raw bytes

Netcat is the "manually poke one port" tool.
```bash
nc -zv example.com 443
```
- `-z` — **zero-I/O / scan mode**: just check if the port is open, don't send data.
- `-v` — verbose, so it prints the result.
- Output `Connection to example.com 443 port [tcp/https] succeeded!` = port open.

```bash
nc -zv 203.0.113.10 20-25     # scan a small port range on your own host
```
You can also use it to talk to a service by hand (great for *understanding* protocols):
```bash
nc example.com 80
GET / HTTP/1.1
Host: example.com
            ← press Enter twice; you'll get the raw HTTP response
```
Typing the HTTP request yourself shows you there's no magic — HTTP is just text over a TCP socket.

---

## 6. `curl` — speak HTTP(S) and see everything

The Swiss-army knife for web requests.
```bash
curl -v https://example.com
```
- `-v` — **verbose**: shows the DNS resolution, TCP connect, the TLS handshake summary, the request headers you sent (`>`), and the response headers you got (`<`). Reading a `-v` trace teaches you how a web request actually works.

Flags you'll use constantly:
```bash
curl -I https://example.com          # -I = HEAD request: response headers only, no body
curl -L https://example.com          # -L = follow redirects (3xx Location headers)
curl -s https://api.example.com      # -s = silent (no progress meter) — good for scripts
curl -o out.html https://example.com # -o = write body to a file
curl -H "Authorization: Bearer X" …  # -H = add a request header
curl -X POST -d 'a=1&b=2' https://…  # -X method, -d POST body
curl -k https://self-signed.local    # -k = ignore TLS cert errors (DIAGNOSTIC ONLY — never in prod/scripts)
curl -w "%{http_code} %{time_total}s\n" -o /dev/null -s https://example.com   # -w = custom output template
```
Security uses: inspect your own site's **security headers** (`curl -I` and look for `Strict-Transport-Security`, `Content-Security-Policy`, `X-Content-Type-Options`), confirm redirects go HTTP→HTTPS, and reproduce API requests exactly.

---

## 7. `dig` — DNS lookups (how names become IPs)

```bash
dig example.com A +short
```
- `example.com` — the name to look up.
- `A` — the record type (A = IPv4 address). Try `AAAA` (IPv6), `MX` (mail servers), `TXT` (SPF/DKIM/DMARC/verification), `NS` (nameservers), `CNAME` (alias), `SOA` (zone authority).
- `+short` — just the answer, no ceremony. Drop it to see the full response.

Full output anatomy (without `+short`):
```bash
dig example.com A
```
```
;; QUESTION SECTION:
;example.com.        IN  A
;; ANSWER SECTION:
example.com.  300  IN  A  203.0.113.10
              └┬┘             └─ the answer
               └─ TTL: seconds this answer may be cached
```
- **TTL** tells you how long resolvers cache the record — relevant when you change DNS and wonder why the old value persists.

Security-relevant lookups:
```bash
dig yourdomain.com TXT +short     # see your SPF/DKIM/DMARC — email anti-spoofing
dig yourdomain.com MX +short      # where your mail goes
dig @1.1.1.1 example.com A        # @server = ask a SPECIFIC resolver (compare answers → detect poisoning/split-horizon)
dig +trace example.com            # walk the delegation from the root servers down — see the whole resolution chain
```
`whois` complements DNS with registration data:
```bash
whois example.com      # registrar, creation/expiry dates, nameservers
```

---

## 8. `tcpdump` — capture and read packets (the deep one)

`tcpdump` records actual packets off the wire. This is where networking stops being abstract.

```bash
sudo tcpdump -i any -n port 53
```
- `-i any` — capture on **any** interface (or name one, e.g. `-i eth0`). `-i lo` = loopback, for watching localhost-bound services.
- `-n` — don't resolve IPs to names or ports to service names (faster, and you see the real numbers). `-nn` also skips port-name resolution.
- `port 53` — a **BPF filter**: only DNS traffic. This is a filter *expression*, hugely powerful.

Reading a captured line:
```
10:15:02.123 IP 203.0.113.10.54321 > 1.1.1.1.53: 41511+ A? example.com. (29)
             │  └────┬───────┘       └───┬────┘    └─ DNS query for an A record
             │       │                   └─ destination IP.port (53 = DNS)
             │       └─ source IP.port
             └─ protocol
```

Common flags:
```bash
sudo tcpdump -i any -c 20 -n port 80        # -c 20 = stop after 20 packets
sudo tcpdump -i any -A -n port 80           # -A = print payload as ASCII (read HTTP in the clear!)
sudo tcpdump -i any -w capture.pcap port 443 # -w = write raw packets to a file for Wireshark
sudo tcpdump -r capture.pcap                 # -r = read a saved capture back
```

BPF filter expressions (combine with `and`/`or`/`not`):
```bash
sudo tcpdump -i any -n host 1.1.1.1              # only traffic to/from this IP
sudo tcpdump -i any -n src 203.0.113.10          # only from this source
sudo tcpdump -i any -n 'tcp port 22 and not host 203.0.113.5'   # SSH, excluding one host
sudo tcpdump -i any -n 'tcp[tcpflags] & tcp-syn != 0'           # only TCP SYN packets (connection starts)
```
The last one filters on a specific TCP flag bit — that's how you'd watch for the start of every new connection (useful for spotting scans, which are bursts of SYNs).

**The payoff lab:** capture an HTTP request with `-A` and read your own data in plaintext, then capture an HTTPS one and see that it's gibberish. That *is* why TLS matters, shown rather than told.

---

## 9. Firewall basics (full treatment in Module 05)

```bash
sudo ufw status verbose    # current rules, default policies, logging level
sudo iptables -L -n -v     # the underlying rules UFW manages (-n numeric, -v verbose counts)
sudo nft list ruleset      # nftables — the modern successor to iptables
```
For now, just *read* these to see what's currently allowed/denied. You'll configure them in Module 05.

---

## Labs

### Lab 3.1 — Map your own droplet, inside-out
```bash
sudo ss -tulpn | tee notes/03-open-ports.txt
```
For each listening socket, write down in your notes: which process owns it, whether it's `0.0.0.0` or `127.0.0.1`, and whether it *needs* to face the internet. This list is the thing you'll defend.

### Lab 3.2 — Watch a connection get built
Run a capture in one terminal, trigger traffic in another:
```bash
# Terminal 1 (on the droplet):
sudo tcpdump -i any -n -c 40 host example.com
# Terminal 2:
curl -sS https://example.com >/dev/null
```
In the capture, identify: the DNS query/response, the TCP 3-way handshake (`Flags [S]` SYN → `[S.]` SYN-ACK → `[.]` ACK), then the encrypted TLS data. You just watched the whole stack work.

### Lab 3.3 — Plaintext vs encrypted, proven
```bash
docker run -d --name web -p 127.0.0.1:8080:80 nginx
sudo tcpdump -i lo -A -n port 8080 &     # capture loopback, ASCII
curl -s http://127.0.0.1:8080 >/dev/null # trigger an HTTP request
```
You'll see the full `GET / HTTP/1.1` request in readable text. Now do the same against an HTTPS endpoint and confirm the payload is unreadable. Write the takeaway in your notes.

### Lab 3.4 — DNS recon on a domain you own
```bash
dig yourdomain.com ANY
dig yourdomain.com TXT +short      # inspect your own SPF/DKIM/DMARC
dig +trace yourdomain.com          # watch resolution from the root down
```
Explain each record type you find and what it's for.

### Lab 3.5 — Debug down the stack (build the habit)
Pick a service that "should" work and verify each layer in order: `dig` (name resolves?) → `ping` (host up, or ICMP filtered?) → `nc -zv host port` (port open?) → `curl -v` (service answering?). Note which layer a failure would show up at.

## Check Yourself
- [ ] Walk the TCP 3-way handshake and name the flags you'd see in tcpdump for each step.
- [ ] Why does "no ping reply" not prove a host is down?
- [ ] In `ss -tulpn`, explain each flag, and why `0.0.0.0:3306` is a bigger deal than `127.0.0.1:3306`.
- [ ] What does `curl -I` show, and which security headers would you look for?
- [ ] Explain `dig example.com MX +short` field by field. What is the TTL for?
- [ ] Write a tcpdump command that captures only SSH traffic to your droplet, numeric, first 50 packets.
