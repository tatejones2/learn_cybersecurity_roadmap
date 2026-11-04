# 03 — Networking

Attacks travel over the network. Learn how it works so you can read it, filter it, and secure it.

## Concepts

### The models
- **OSI (7 layers):** Physical, Data Link, Network, Transport, Session, Presentation, Application
- **TCP/IP (4 layers):** Link, Internet (IP), Transport (TCP/UDP), Application (HTTP/DNS/SSH)

Security maps to layers: firewalls (3/4), TLS (6-ish), WAFs and input validation (7).

### IP, ports, protocols
- **IPv4** `192.0.2.10`, **IPv6** `2001:db8::1`
- **Private ranges** (RFC1918): `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`
- **CIDR:** `/24` = 256 addresses, `/32` = one host
- **Ports:** 0–1023 well-known. Memorize: 22 SSH, 53 DNS, 80 HTTP, 443 HTTPS, 25/465/587 mail, 3306 MySQL, 5432 Postgres, 6379 Redis, 3389 RDP.

### TCP vs UDP
- **TCP** — connection-oriented, reliable, 3-way handshake: `SYN → SYN-ACK → ACK`
- **UDP** — connectionless, fast, no guarantees (DNS, VoIP, some games)

### DNS
Resolves names → IPs. Record types: **A** (IPv4), **AAAA** (IPv6), **CNAME** (alias), **MX** (mail), **TXT** (SPF/DKIM/verification), **NS**. Security angles: DNS spoofing, DNSSEC, DNS used for exfiltration/C2.

### How traffic reaches your droplet
```
Browser ─DNS→ your IP ─TCP:443→ nginx ─proxy→ your app
         every hop is a place to inspect or block
```

### Firewalls
- **Host firewall:** `ufw`/`iptables`/`nftables` on the droplet
- **Network firewall:** DigitalOcean Cloud Firewall (outside the droplet — covered in Module 11)
- **Default-deny inbound** is the goal: allow only what you need.

### TLS
HTTPS = HTTP over TLS. Gives confidentiality + integrity + server authentication. Details in Module 04.

## Commands

```bash
ip a; ip route                 # interfaces & routing
ss -tulpn                      # listening sockets
ping / traceroute 8.8.8.8      # reachability & path
dig example.com A +short       # DNS lookup
dig example.com MX
whois example.com
curl -v https://example.com    # see the full request/response + TLS
nc -zv host 22                 # is a port open?
```

### Packet capture
```bash
sudo tcpdump -i any -n port 53            # watch DNS
sudo tcpdump -i any -n -c 20 'tcp[13]&2!=0'   # SYN packets only
sudo tcpdump -i any -w capture.pcap port 80   # save for Wireshark
```
Open `.pcap` files in **Wireshark** on your laptop for visual analysis.

## Labs

### Lab 3.1 — Map your own droplet
```bash
sudo ss -tulpn > notes/03-open-ports.txt
```
For each listening port: what process owns it? Does it *need* to be internet-facing? Could it bind to `127.0.0.1` instead?

### Lab 3.2 — Watch a TLS handshake
```bash
sudo tcpdump -i any -n -c 40 host example.com &
curl -sS https://example.com >/dev/null
```
Identify the TCP handshake, then the TLS ClientHello/ServerHello.

### Lab 3.3 — See plaintext vs encrypted
Run a throwaway HTTP service and a HTTPS one, capture both, and observe that you can read the HTTP request but not the HTTPS one.
```bash
docker run -d -p 127.0.0.1:8080:80 nginx
# tunnel + curl through localhost, capture on loopback
sudo tcpdump -i lo -A -n port 8080
```

### Lab 3.4 — DNS recon on a domain you own
```bash
dig yourdomain.com ANY
dig yourdomain.com TXT     # see your SPF/DKIM/DMARC
```

## Check Yourself
- [ ] Walk through the TCP 3-way handshake.
- [ ] What's the difference between `/24` and `/32`?
- [ ] Why can an attacker read your HTTP traffic but not HTTPS?
- [ ] Which listening ports on your droplet could be bound to localhost?
