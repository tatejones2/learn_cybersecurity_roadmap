# Cybersecurity Learning & Career Roadmap

## Background

I am transferring to Liberty University as a student-athlete (baseball) and plan to spend approximately the next three years completing my undergraduate degree.

- **Undergraduate major:** Information Technology — Data Networking & Security
- **Planned graduate degree:** M.S. in Cybersecurity
- **Previous experience:** Two years in Computer Science / Information Technology programs
- **Goal:** Build meaningful cybersecurity knowledge and hands-on experience before graduation while maintaining a realistic workload as a Division I student-athlete

This roadmap is designed around the following progression:

> **Networking fundamentals → hands-on security → certifications → portfolio projects → internships / real-world experience → specialization**

---

# Long-Term Goal

By graduation, aim to have a profile similar to:

- B.S. Information Technology — Data Networking & Security
- CCNA
- Security+
- 1–2 internships or meaningful IT/security roles
- Cybersecurity homelab
- Active Directory experience
- Linux administration experience
- Network administration experience
- Python
- PowerShell
- Bash
- Wireshark
- Nmap
- Burp Suite
- Splunk or another SIEM
- Git / GitHub
- Docker
- 5–10 documented cybersecurity projects
- CTF or cybersecurity competition experience
- Strong cybersecurity GitHub portfolio
- Clear specialization interest before entering an M.S. in Cybersecurity

---

# Core Philosophy

Do not approach cybersecurity as simply learning how to "hack."

The goal is to understand:

1. How networks work
2. How operating systems work
3. How applications work
4. How systems are administered
5. How attackers abuse those systems
6. How defenders detect those attacks
7. How vulnerabilities can be prevented or mitigated

The strongest security professionals understand the technology underneath the security tooling.

---

# Year 1 — Build the Foundation

## Phase 1: Fall 2026

### Primary Goal

Become comfortable with:

- Networking
- Linux
- Windows
- Basic security principles
- Packet analysis
- Git-based documentation

Because baseball and school already require significant time, target approximately:

**3–5 hours per week outside class**

Consistency matters more than trying to study cybersecurity for 15+ hours per week.

---

## Networking Fundamentals

Prioritize networking heavily.

Topics to learn:

- TCP/IP
- OSI model
- IPv4
- Subnetting
- MAC addresses
- ARP
- DNS
- DHCP
- NAT
- VLANs
- Routing
- Switching
- Firewalls
- VPNs
- HTTP
- HTTPS
- TCP
- UDP
- ICMP
- Common ports and protocols
- Access Control Lists
- Network segmentation

Networking knowledge applies to nearly every cybersecurity specialization.

Liberty's Data Networking & Security curriculum aligns well with Cisco networking material, so the **CCNA should be the first major certification target**.

---

# Linux Fundamentals

Become comfortable working primarily from the terminal.

Commands to know:

```bash
ls
cd
pwd
cat
less
grep
find
chmod
chown
cp
mv
rm
mkdir
ps
top
kill
ssh
scp
curl
wget
ip
ss
netstat
systemctl
journalctl
apt
sudo
```

Concepts to understand:

- Linux filesystem
- Users and groups
- File permissions
- Processes
- Services
- SSH
- System logs
- Package management
- Environment variables
- Networking configuration
- Bash scripting
- Cron jobs

The goal is not to memorize every command.

The goal is to become comfortable figuring things out inside Linux.

---

# Windows Fundamentals

Learn:

- Windows users and groups
- NTFS permissions
- Services
- Event Viewer
- Windows Defender
- Windows Firewall
- PowerShell
- Local security policies
- Active Directory basics
- Group Policy basics
- Windows event logs

Enterprise cybersecurity frequently involves Windows and Active Directory environments.

---

# Build a Cybersecurity Homelab

Start with virtual machines rather than buying physical equipment.

Possible virtualization platforms:

- VMware Fusion
- UTM
- VirtualBox

Eventually build an environment similar to:

```text
                    INTERNET
                       |
                    Firewall
                       |
               +-------+-------+
               |               |
          Windows LAN       Linux LAN
               |               |
       +-------+------+       Ubuntu
       |              |
 Windows Server   Windows 11
       |
 Active Directory
       |
   User Accounts
```

Possible systems:

- Windows Server
- Windows 11
- Ubuntu Server
- Kali Linux
- pfSense or OPNsense
- Active Directory
- Splunk or another SIEM
- Docker
- Vulnerable web applications

Start small.

Understanding the environment is more important than having a huge lab.

---

# Example Homelab Exercise

Create a Windows user.

Then:

1. Attempt several failed logins
2. Find the failed login events
3. Identify which Windows event logs record them
4. Forward logs into a SIEM
5. Search for the failed login activity
6. Create a detection for repeated failed logins
7. Document what happened

This single lab introduces:

- Windows administration
- Authentication
- Logging
- SIEMs
- Detection engineering
- Incident investigation

---

# Phase 2: Begin Hands-On Security

After establishing basic networking and operating system knowledge, begin working through security labs.

Because of my previous software and web development experience, **web application security is a strong starting point**.

Recommended platform:

- PortSwigger Web Security Academy

Suggested progression:

```text
HTTP Fundamentals
        |
        v
Burp Suite Basics
        |
        v
Authentication Vulnerabilities
        |
        v
Access Control
        |
        v
SQL Injection
        |
        v
Cross-Site Scripting
        |
        v
CSRF
        |
        v
File Upload Vulnerabilities
        |
        v
API Security
```

Focus on understanding:

- What the vulnerability is
- Why it exists
- How it is exploited
- What the HTTP traffic looks like
- How it should be fixed

---

# First 12 Months

## August–October 2026

### Focus

- Networking
- Linux
- Wireshark
- Git documentation

### Topics

- TCP/IP
- Subnetting
- DNS
- DHCP
- ARP
- Routing
- Switching
- Ports and protocols
- Linux administration
- Bash basics
- Wireshark

---

## Project #1 — Network Traffic Analysis Lab

Use Wireshark to capture and investigate:

- DNS queries
- TCP three-way handshakes
- HTTPS connections
- ICMP traffic
- DHCP
- ARP

Document:

- What traffic was captured
- What each protocol does
- Important packet fields
- Screenshots
- Observations
- Security implications

Store the project on GitHub.

---

# November–December 2026

## Focus

Begin formal cybersecurity fundamentals.

Learn:

- CIA triad
- Authentication vs. authorization
- Hashing vs. encryption
- Symmetric encryption
- Asymmetric encryption
- Digital certificates
- PKI
- Malware
- Phishing
- Vulnerabilities
- Exploits
- Zero-days
- Firewalls
- IDS
- IPS
- SIEM
- EDR
- Threat intelligence
- Incident response

Recommended learning resources:

- Cisco Skills for All
- PortSwigger Web Security Academy
- Official vendor documentation
- Security-focused labs

---

# Winter Break 2026

## Project #2 — Active Directory Cybersecurity Homelab

Build:

```text
Windows Server
Windows 11 Workstation
Ubuntu Server
Kali Linux
```

Set up Active Directory.

Example users:

```text
tate
coach
admin
student
guest
```

Configure:

- Users
- Groups
- Permissions
- Password policies
- Shared folders
- Firewall rules
- Group Policy
- Basic network segmentation

Then generate security events inside your own lab.

Examples:

- Failed login attempts
- Account lockouts
- Port scans
- Service discovery
- Directory enumeration
- Password-spraying simulations against lab accounts

Then investigate the activity defensively.

Document everything.

---

# Spring 2027

## Primary Goal: Begin CCNA Preparation

Use Liberty coursework and Cisco material together.

Topics:

- Network fundamentals
- Network access
- IP connectivity
- IP services
- Security fundamentals
- Automation
- Basic programmability

Use Cisco Packet Tracer heavily.

Example lab:

```text
Internet
   |
Router
   |
Switch
 +----------------+
 |                |
VLAN 10        VLAN 20
Students        Admin
 |                |
PCs            Servers
```

Practice configuring:

- VLANs
- Trunks
- Routing
- DHCP
- NAT
- ACLs
- SSH
- Switch security
- Router security
- Network segmentation

---

# Summer 2027

## Goal #1 — Earn the CCNA

Target earning the CCNA once coursework and preparation align.

A useful early-career profile would then include:

- College athlete
- IT / Networking & Security major
- CCNA
- Cybersecurity projects
- Homelab experience

---

## Goal #2 — Get Real Technology Experience

Do not apply only to jobs containing the word "cybersecurity."

Apply to roles such as:

- Cybersecurity Intern
- SOC Analyst Intern
- Network Engineering Intern
- Network Security Intern
- IT Security Intern
- Systems Administrator Intern
- Network Administrator Intern
- IT Infrastructure Intern
- Cloud Intern
- Help Desk / IT Support Intern

Infrastructure experience is extremely valuable for future security roles.

---

# Year 2 — 2027–2028

Begin exploring security specializations.

Do not force a specialization too early.

Use projects, internships, classes, and labs to determine which area is most interesting.

---

# Blue Team / Defensive Security

Potential careers:

- SOC Analyst
- Security Analyst
- Incident Responder
- Threat Hunter
- Detection Engineer
- Digital Forensics Analyst
- Security Engineer

Technologies to explore:

- Splunk
- Microsoft Sentinel
- SIEM platforms
- EDR platforms
- Windows event logs
- Syslog
- Threat intelligence
- Incident response
- Detection rules
- MITRE ATT&CK

Example projects:

- Failed login detection
- Suspicious PowerShell detection
- Brute-force detection
- Network intrusion analysis
- Malware behavior investigation
- Windows event log investigation

---

# Red Team / Offensive Security

Potential careers:

- Penetration Tester
- Red Team Operator
- Application Security Engineer
- Security Researcher

Technologies:

- Kali Linux
- Nmap
- Burp Suite
- Metasploit
- BloodHound
- Active Directory security tools
- Web exploitation tools

Topics:

- Reconnaissance
- Enumeration
- Web vulnerabilities
- Privilege escalation
- Active Directory attacks
- Credential attacks
- Lateral movement
- Reporting and remediation

Only practice against:

- Personal labs
- CTF environments
- Authorized systems
- Platforms explicitly designed for security training

---

# Security Engineering

This should be explored carefully because it combines several existing interests:

- Software development
- Networking
- Infrastructure
- Cybersecurity

Potential careers:

- Security Engineer
- Cloud Security Engineer
- Network Security Engineer
- Application Security Engineer
- DevSecOps Engineer

Useful technologies:

- Python
- PowerShell
- Bash
- Docker
- Cloud platforms
- CI/CD
- Infrastructure as Code
- Security scanners
- Logging platforms
- APIs

---

# Certification Roadmap

Avoid collecting certifications without practical experience.

Recommended progression:

```text
YEAR 1

CCNA
  |
  v

YEAR 2

Security+
  |
  v

YEAR 2–3

Choose Specialization
```

---

## Offensive Path

```text
CCNA
  |
Security+
  |
eJPT / PNPT
  |
OSCP
```

---

## Defensive Path

```text
CCNA
  |
Security+
  |
SOC / SIEM Training
  |
CySA+
```

---

## Network Security Path

```text
CCNA
  |
Security+
  |
Advanced Networking
  |
Network Security Specialization
```

---

## Cloud Security Path

```text
CCNA
  |
Security+
  |
AWS / Azure Fundamentals
  |
Cloud Security Specialization
```

Advanced certifications should wait until enough hands-on experience exists to make them meaningful.

---

# Cybersecurity GitHub Portfolio

Create a dedicated repository.

Example:

```text
cybersecurity-labs/
```

Suggested structure:

```text
cybersecurity-labs/

├── networking/
│   ├── wireshark-analysis/
│   ├── packet-tracer-vlan-lab/
│   └── firewall-lab/
│
├── linux/
│   ├── linux-hardening/
│   └── bash-security-tools/
│
├── active-directory/
│   ├── homelab-setup/
│   └── attack-detection/
│
├── blue-team/
│   ├── splunk/
│   └── incident-response/
│
├── web-security/
│   ├── sql-injection/
│   ├── xss/
│   └── authentication/
│
└── projects/
```

---

# Project Documentation Standard

Every project should contain a README.

Suggested structure:

```text
# Project Name

## Objective

## Architecture

## Tools Used

## Environment Setup

## Methodology

## Investigation / Testing

## Findings

## Security Implications

## Mitigations

## Screenshots

## What I Learned

## Future Improvements
```

Avoid creating a portfolio consisting only of screenshots showing completed labs.

The repository should demonstrate understanding.

---

# Major Portfolio Project

## Vulnerable Web Application + Secure Version

Use existing web development skills to build a deliberately vulnerable application inside a controlled local environment.

Possible stack:

- React
- Vite
- Node.js
- Express
- SQLite or PostgreSQL
- Docker

Create intentional vulnerabilities such as:

- Weak authentication
- SQL injection
- Broken access control
- Insecure API endpoints
- Exposed secrets
- Weak password storage
- Cross-site scripting
- Insecure session handling
- Unsafe file uploads

Create two implementations:

```text
/vulnerable
/secure
```

For each vulnerability, document:

1. The vulnerability
2. The vulnerable code
3. Why the code is vulnerable
4. How it can be exploited in the lab
5. The HTTP request / response
6. Security impact
7. The secure implementation
8. Why the fix works

This project demonstrates:

- Software development
- Web architecture
- Offensive security
- Defensive security
- Secure coding
- Documentation

---

# Take Advantage of Liberty University

During the first semester, actively look for:

- Cybersecurity faculty
- Center for Cyber Excellence opportunities
- Cybersecurity clubs
- CTF teams
- Cyber competitions
- Research opportunities
- Networking labs
- Security labs
- Student IT jobs
- Campus security / infrastructure positions
- Faculty projects
- Internships recommended by professors

Do not wait until senior year.

During the first month, introduce yourself to cybersecurity professors and explain:

- Your major
- Your previous CS/IT experience
- Your interest in cybersecurity
- Your plan to pursue a cybersecurity master's degree
- Your interest in research, competitions, projects, and internships

Faculty relationships can expose opportunities that are difficult to discover independently.

---

# Weekly Schedule

## During Baseball Season

Target approximately **3 hours per week**.

Example:

```text
Tuesday
45 min — Networking / Security Study

Thursday
45 min — Lab Work

Sunday
90 min — Portfolio Project
```

---

## Offseason

Target approximately **5–7 hours per week**.

Example:

```text
2 hr — Certification Study

2 hr — Cybersecurity Labs

2 hr — Personal Project

1 hr — Reading / Research
```

Do not prioritize cybersecurity practice over:

- Academics
- Baseball
- Sleep
- Recovery
- Health

Long-term consistency is the goal.

---

# Immediate 30-Day Plan

## Week 1

- Create `cybersecurity-labs` GitHub repository
- Install Ubuntu VM
- Configure Git
- Review networking fundamentals
- Install Wireshark
- Learn basic Linux navigation

## Week 2

Practice Linux:

- Users
- Groups
- Permissions
- Processes
- Services
- SSH
- Networking commands
- Logs

Begin Wireshark analysis:

- TCP
- UDP
- DNS
- ARP
- ICMP

## Week 3

Start Project #1:

**Wireshark Network Traffic Analysis**

Capture traffic and document:

- DNS lookup
- TCP handshake
- HTTPS connection
- ARP request
- ICMP ping

Push documentation to GitHub.

## Week 4

- Complete Project #1 README
- Begin Cisco cybersecurity learning material
- Create PortSwigger Web Security Academy account
- Learn Burp Suite basics
- Complete introductory web security labs
- Decide next month's lab topic

---

# Project Backlog

Potential projects to complete over the next several years:

## Networking

- Wireshark Traffic Analysis
- VLAN Segmentation Lab
- ACL Configuration Lab
- Packet Tracer Enterprise Network
- Firewall Rule Lab
- DNS Investigation
- DHCP Security Lab

## Linux

- Linux Hardening Guide
- SSH Hardening Lab
- Linux Log Analysis
- Bash Security Automation
- Linux Firewall Configuration

## Windows

- Windows Event Log Investigation
- PowerShell Administration
- Windows Security Hardening
- Active Directory Homelab
- Group Policy Security Lab

## Blue Team

- Splunk Home SIEM
- Failed Login Detection
- Brute Force Detection
- Suspicious PowerShell Detection
- Incident Response Exercise
- Network Intrusion Investigation

## Web Security

- SQL Injection Lab
- XSS Lab
- Authentication Security
- Broken Access Control
- API Security
- Secure File Uploads
- JWT Security

## Software / Security Engineering

- Vulnerable Web Application
- Secure Web Application Rewrite
- Python Network Scanner
- Log Analysis Tool
- File Integrity Monitor
- Security Dashboard
- Automated Security Configuration Checker

---

# Skills to Build

## Networking

- TCP/IP
- Routing
- Switching
- VLANs
- DNS
- DHCP
- VPNs
- Firewalls
- Network segmentation

## Operating Systems

- Linux administration
- Windows administration
- Active Directory
- PowerShell
- Bash

## Programming

- Python
- JavaScript / TypeScript
- Bash
- PowerShell

## Security

- Vulnerability analysis
- Web security
- Network security
- Authentication
- Authorization
- Logging
- SIEM
- Incident response
- Secure coding
- Threat modeling

## Tools

- Git
- GitHub
- Wireshark
- Nmap
- Burp Suite
- Cisco Packet Tracer
- Docker
- Splunk
- Linux
- Windows Server

---


# Free Learning Resources

Use this section as the main learning directory for the roadmap. Do **not** try to complete every resource at once. Follow the recommended order and use the other links as references when a project requires them.

> **Best rule:** learn a concept, immediately use it in a lab, then document what you learned in this repository.

---

## Recommended Starting Order

If starting from the beginning of this roadmap, use these resources in roughly this order:

1. **Cisco Networking Basics**  
   https://skillsforall.com/course/networking-basics

2. **Cisco Getting Started with Packet Tracer**  
   https://skillsforall.com/course/getting-started-cisco-packet-tracer

3. **Linux Journey**  
   https://linuxjourney.com/

4. **OverTheWire Bandit**  
   https://overthewire.org/wargames/bandit/

5. **Wireshark Learn**  
   https://www.wireshark.org/learn

6. **Cisco Introduction to Cybersecurity**  
   https://skillsforall.com/course/introduction-to-cybersecurity

7. **PortSwigger Web Security Academy**  
   https://portswigger.net/web-security

8. **Microsoft Learn — PowerShell**  
   https://learn.microsoft.com/en-us/training/paths/get-started-windows-powershell/

9. **Windows Server / Active Directory**  
   https://learn.microsoft.com/en-us/windows-server/get-started/overview

10. **Splunk Free Training**  
    https://www.splunk.com/en_us/training/free-courses/overview.html

This sequence roughly follows:

```text
Networking
    |
    v
Linux
    |
    v
Packet Analysis
    |
    v
Security Fundamentals
    |
    v
Web Security
    |
    v
Windows / Active Directory
    |
    v
SIEM / Detection
```

---

# Networking — Free Resources

Networking should be the highest priority early in the roadmap.

## Main Course — Cisco Networking Basics

**Cisco Networking Basics**

https://skillsforall.com/course/networking-basics

Use this as the primary networking course.

Topics include concepts such as:

- Network types
- Network communication
- Network media
- Protocols
- IPv4
- Basic addressing
- Application-layer services
- Network devices
- Network connectivity

### Recommendation

Complete this course from beginning to end rather than jumping between random networking videos.

While completing it, create notes inside:

```text
networking/notes/
```

---

## Next Course — Cisco Networking Essentials

https://skillsforall.com/course/networking-essentials

Use this after Networking Basics if additional structured networking practice is useful.

---

## Cisco Networking Course Catalog

https://skillsforall.com/catalog?category=course&subject+areas=networking

Use this to find additional Cisco networking courses as skills improve.

---

## Cisco Packet Tracer

### Getting Started with Packet Tracer

https://skillsforall.com/course/getting-started-cisco-packet-tracer

Packet Tracer allows networking concepts to be practiced without owning physical Cisco networking equipment.

Use it to build:

- Small LANs
- Routers
- Switches
- VLANs
- DHCP
- Routing
- ACLs
- Network segmentation

### Suggested First Packet Tracer Projects

1. Two PCs connected through a switch
2. Two networks connected by a router
3. DHCP-enabled LAN
4. Multiple VLANs
5. Inter-VLAN routing
6. ACL separating student and admin networks

Document important builds in:

```text
networking/packet-tracer/
```

---

# Networking Reference Material

## Cloudflare Learning Center

https://www.cloudflare.com/learning/

This is useful when a networking or internet concept needs another explanation.

Useful topics to search there:

- DNS
- TCP/IP
- HTTP
- HTTPS
- TLS
- VPNs
- Firewalls
- DDoS
- Network packets
- CDN
- Zero Trust

Use Cisco as the primary course and Cloudflare as a supplemental explanation resource.

---

# Linux — Free Resources

## Main Resource — Linux Journey

https://linuxjourney.com/

Start with the command-line material and work through the fundamentals.

Especially learn:

- `pwd`
- `cd`
- `ls`
- `cat`
- `less`
- `cp`
- `mv`
- `mkdir`
- `rm`
- `find`
- `grep`
- permissions
- processes
- users
- groups
- networking
- services
- logs

---

## Hands-On Linux Practice — OverTheWire Bandit

https://overthewire.org/wargames/bandit/

Bandit is a command-line challenge environment designed for beginners.

Start at Level 0 and work upward.

It provides practice with commands such as:

```bash
ssh
ls
cd
cat
file
du
find
grep
sort
uniq
strings
base64
tar
gzip
```

Do not immediately search for walkthroughs.

Try to solve each level using:

```bash
man <command>
<command> --help
```

Create notes for commands and concepts learned during Bandit.

---

# Bash

Bash skills will develop naturally through Linux.

Useful references:

## GNU Bash Manual

https://www.gnu.org/software/bash/manual/

## Bash Reference Manual

https://www.gnu.org/software/bash/manual/bash.html

Eventually practice writing scripts that:

- Parse log files
- Search for failed logins
- Check disk usage
- Check running processes
- Perform simple network checks
- Automate repetitive lab setup

---

# Wireshark — Free Resources

## Main Starting Resource

**Wireshark Learn**

https://www.wireshark.org/learn

Use this to learn how to:

- Start a packet capture
- Choose network interfaces
- Stop and save captures
- Read packets
- Apply filters

---

## Official Wireshark User Guide

https://www.wireshark.org/docs/wsug_html_chunked/

Use this as a reference while completing packet-analysis projects.

---

## Wireshark Display Filter Reference

https://www.wireshark.org/docs/dfref/

Learn filters such as:

```text
dns
arp
icmp
tcp
udp
http
tls
ip.addr == X.X.X.X
tcp.port == 443
```

---

## Wireshark Project Learning Sequence

Capture and investigate:

1. ARP request/reply
2. ICMP ping
3. DNS lookup
4. TCP three-way handshake
5. HTTP traffic in a controlled lab
6. HTTPS/TLS connection
7. DHCP lease process

Document each protocol.

---

# Cybersecurity Fundamentals — Free Resources

## Cisco Introduction to Cybersecurity

https://skillsforall.com/course/introduction-to-cybersecurity

Use this as the first structured security course.

Focus on:

- Threats
- Vulnerabilities
- Data security
- Network vulnerabilities
- Basic defensive concepts
- Cybersecurity careers

---

## Cisco Skills for All

https://skillsforall.com/

Browse additional free material in:

- Cybersecurity
- Networking
- Python
- Data
- IT

---

# Web Security — Free Resources

## Main Resource — PortSwigger Web Security Academy

https://portswigger.net/web-security

This should be the main web application security resource.

The academy provides learning material and deliberately vulnerable labs.

---

## PortSwigger Learning Paths

https://portswigger.net/web-security/learning-paths

Recommended starting order:

1. HTTP / Burp Suite basics
2. SQL injection
3. Authentication
4. Path traversal
5. Access control
6. Cross-site scripting
7. Cross-site request forgery
8. File upload vulnerabilities
9. API testing
10. Server-side vulnerabilities

---

## All PortSwigger Labs

https://portswigger.net/web-security/all-labs

Use these once individual topics begin to make sense.

Only practice these techniques in authorized training environments, CTFs, or systems you own and intentionally configured for testing.

---

# Windows — Free Resources

## Windows Server

https://learn.microsoft.com/en-us/windows-server/get-started/overview

Use Microsoft Learn and Microsoft documentation as the primary Windows Server resources.

Learn:

- Users
- Groups
- Services
- Permissions
- Networking
- Server Manager
- Event logs
- Windows Defender
- Windows Firewall

---

# PowerShell — Free Resources

## Microsoft Learn — Get Started with Windows PowerShell

https://learn.microsoft.com/en-us/training/paths/get-started-windows-powershell/

Learn:

- Cmdlets
- Pipelines
- Objects
- Variables
- Help
- Filtering
- Scripting
- Administrative commands

---

## PowerShell Documentation

https://learn.microsoft.com/en-us/powershell/

Use this as the primary PowerShell reference.

Eventually write PowerShell scripts to:

- List users
- Inspect processes
- Query Windows event logs
- Check services
- Inspect network configuration
- Manage Active Directory lab accounts

---

# Active Directory — Free Resources

Active Directory is extremely important for enterprise cybersecurity.

## Install Active Directory Domain Services

https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-

Use this when creating the Windows Server homelab.

---

## Microsoft Learn — Manage Active Directory with PowerShell

https://learn.microsoft.com/en-us/training/modules/manage-active-directory-domain-services-use-powershell-cmdlets/

Practice:

- Creating users
- Creating groups
- Managing group membership
- Managing computer objects
- Managing organizational units

---

## Active Directory PowerShell Module Reference

https://learn.microsoft.com/en-us/powershell/module/activedirectory/

Use this later as a command reference.

---

# Nmap — Free Resources

Only scan systems that you own or have explicit permission to test.

## Official Nmap Documentation

https://nmap.org/docs.html

---

## Nmap Reference Guide

https://nmap.org/book/man.html

Start with:

```bash
nmap <target>
nmap -sV <target>
nmap -p <ports> <target>
```

Use these commands only inside the homelab or another authorized environment.

Learn:

- Host discovery
- Ports
- Services
- Service versions
- Basic network enumeration

---

# Python — Free Resources

Python is useful for:

- Automation
- Network programming
- Log analysis
- Security tooling
- API interaction
- Data parsing

Because there is already previous programming experience, the official Python tutorial should be sufficient as the main reference.

## Official Python Tutorial

https://docs.python.org/3/tutorial/

Focus on:

- Data types
- Lists
- Dictionaries
- Functions
- Files
- Exceptions
- Modules
- Classes
- Standard library

Then build small cybersecurity-focused tools.

Possible projects:

- Log parser
- IP address extractor
- Port checker
- File hash calculator
- Security-header checker
- JSON/API parser

---

# Git — Free Resources

## Pro Git

https://git-scm.com/book/en/v2

The entire book is available online.

Focus early on:

```bash
git init
git clone
git status
git add
git commit
git push
git pull
git branch
git switch
git merge
git log
```

Use Git every time a cybersecurity project is documented.

---

# Docker — Free Resources

Docker will become useful for:

- Vulnerable web applications
- Isolated lab environments
- Databases
- Security tooling
- Reproducible projects

## Docker Get Started

https://docs.docker.com/get-started/

---

## Docker Workshop

https://docs.docker.com/get-started/workshop/

The workshop covers:

- Containers
- Images
- Building images
- Running applications
- Docker Compose

Do not prioritize Docker before networking and Linux fundamentals.

---

# Splunk / SIEM — Free Resources

Do this later in the roadmap after understanding Linux, Windows logs, and networking.

## Splunk Free Courses

https://www.splunk.com/en_us/training/free-courses/overview.html

Start with the introductory Splunk material.

Learn:

- Events
- Fields
- Searches
- Dashboards
- Log ingestion
- Basic SPL

---

## Splunk Fundamentals

https://www.splunk.com/en_us/training/splunk-fundamentals.html

Use this when beginning the Blue Team / SIEM portion of the roadmap.

---

# Student Opportunity — Splunk Academic Alliance

https://www.splunk.com/en_us/resources/splunk-academic-alliance.html

Check whether Liberty University participates or whether student access is available.

The program may provide additional Splunk training opportunities for eligible university students.

---

# Security Practice Platforms

These should supplement the structured learning above rather than replace it.

## OverTheWire

https://overthewire.org/

Recommended:

```text
Bandit
  |
  v
Natas
```

### Bandit

Linux / command-line fundamentals:

https://overthewire.org/wargames/bandit/

### Natas

Server-side web security fundamentals:

https://overthewire.org/wargames/natas/

---

# Reference Sites Worth Bookmarking

## MITRE ATT&CK

https://attack.mitre.org/

Use this later when learning:

- Threat actors
- Attack techniques
- Detection engineering
- Incident response

---

## OWASP

https://owasp.org/

Important projects include:

### OWASP Top 10

https://owasp.org/www-project-top-ten/

Use this alongside PortSwigger while learning application security.

---

## NIST Cybersecurity Framework

https://www.nist.gov/cyberframework

Use this later to understand how organizations structure cybersecurity programs and risk management.

---

# Recommended Free Curriculum for the First Semester

Rather than randomly browsing resources, follow this curriculum.

## Month 1 — Networking + Linux

### Networking

Complete:

**Cisco Networking Basics**

https://skillsforall.com/course/networking-basics

At the same time:

**Getting Started with Packet Tracer**

https://skillsforall.com/course/getting-started-cisco-packet-tracer

### Linux

Begin:

**Linux Journey**

https://linuxjourney.com/

Then practice with:

**OverTheWire Bandit**

https://overthewire.org/wargames/bandit/

---

## Month 2 — Networking + Wireshark

Continue Cisco networking.

Begin:

**Wireshark Learn**

https://www.wireshark.org/learn

Build:

```text
Project #1 — Network Traffic Analysis
```

Analyze:

- ARP
- ICMP
- DNS
- TCP
- HTTP/HTTPS
- DHCP

---

## Month 3 — Security Fundamentals

Complete:

**Cisco Introduction to Cybersecurity**

https://skillsforall.com/course/introduction-to-cybersecurity

Continue:

- Networking
- Linux
- Packet analysis

Do not abandon the fundamentals when cybersecurity material becomes more exciting.

---

## Month 4 — Web Security

Begin:

**PortSwigger Web Security Academy**

https://portswigger.net/web-security

Focus on:

- HTTP
- Burp Suite
- SQL injection
- Authentication
- Access control

---

# How to Use These Resources

For every major learning topic:

```text
LEARN
  |
  v
LAB
  |
  v
DOCUMENT
  |
  v
BUILD SOMETHING
```

Example:

```text
Cisco DNS lesson
      |
      v
Perform DNS lookup
      |
      v
Capture DNS with Wireshark
      |
      v
Explain packets in README
      |
      v
Push project to GitHub
```

That process turns online learning into demonstrable experience.

---

# Avoid Tutorial Hell

Do not complete endless courses without building anything.

A useful rule:

> For every 2–3 hours spent learning, spend at least 1 hour using the skill.

Examples:

| Learn | Then Build / Practice |
|---|---|
| TCP/IP | Wireshark TCP analysis |
| Subnetting | Packet Tracer network |
| Linux | OverTheWire Bandit |
| DNS | Wireshark DNS investigation |
| VLANs | Packet Tracer VLAN lab |
| PowerShell | Windows admin script |
| Active Directory | AD homelab |
| SQL injection | PortSwigger lab |
| Splunk | Failed-login dashboard |
| Python | Log-analysis script |

---

# Core Bookmarks

If only a small group of sites are bookmarked, use these:

- **Cisco Skills for All:** https://skillsforall.com/
- **Cisco Networking Basics:** https://skillsforall.com/course/networking-basics
- **Packet Tracer Course:** https://skillsforall.com/course/getting-started-cisco-packet-tracer
- **Linux Journey:** https://linuxjourney.com/
- **OverTheWire:** https://overthewire.org/
- **Wireshark Learn:** https://www.wireshark.org/learn
- **PortSwigger Academy:** https://portswigger.net/web-security
- **Microsoft Learn:** https://learn.microsoft.com/
- **Nmap Documentation:** https://nmap.org/docs.html
- **Python Tutorial:** https://docs.python.org/3/tutorial/
- **Pro Git:** https://git-scm.com/book/en/v2
- **Docker Getting Started:** https://docs.docker.com/get-started/
- **Splunk Free Training:** https://www.splunk.com/en_us/training/free-courses/overview.html
- **MITRE ATT&CK:** https://attack.mitre.org/
- **OWASP:** https://owasp.org/


# Rules for the Journey

1. **Build more than you watch.**
2. **Document everything useful.**
3. **Learn networking deeply.**
4. **Get comfortable with Linux.**
5. **Learn Windows and Active Directory.**
6. **Do not chase certifications without hands-on ability.**
7. **Only perform security testing on authorized systems.**
8. **Turn coursework into portfolio projects whenever possible.**
9. **Apply for internships before feeling completely ready.**
10. **Explore multiple security domains before specializing.**
11. **Use software development experience as an advantage.**
12. **Stay consistent rather than burning out.**

---

# Target Outcome Before Starting the Master's Program

Before beginning an M.S. in Cybersecurity, the goal is to already have practical experience with:

- Networking
- Linux
- Windows
- Active Directory
- Security fundamentals
- Web security
- Network security
- Packet analysis
- SIEMs
- Security tooling
- Scripting
- Secure coding
- Git
- Cybersecurity documentation

The master's degree should deepen existing cybersecurity knowledge rather than serve as the first meaningful exposure to the field.

---

# Current Priority

For now, focus on only five things:

1. **Networking**
2. **Linux**
3. **Wireshark**
4. **CCNA preparation**
5. **Hands-on projects documented on GitHub**

Everything else can build from that foundation.
