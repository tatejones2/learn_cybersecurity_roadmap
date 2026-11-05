#!/usr/bin/env bash
#
# harden.sh — idempotent baseline hardening for a fresh Ubuntu/Debian droplet (Module 05)
#
# "Idempotent" = safe to run repeatedly; it checks before it changes, so a second
# run makes no new changes. This is Project 1 — read every line before running it.
#
# Usage:
#   sudo ./harden.sh --user tate --ssh-port 22 --allow-ip 203.0.113.5
#   sudo ./harden.sh --user tate --dry-run         # print what it WOULD do, change nothing
#
# ⚠ SAFETY: this edits SSH and the firewall. Before running for real:
#   1) SNAPSHOT the droplet.
#   2) Make sure your SSH KEY works (ssh-copy-id) — this disables password auth.
#   3) Keep a SECOND SSH session open while you run it, so a mistake is recoverable.
#
# What it does: updates + unattended-upgrades, SSH hardening (keys-only, no root),
# UFW default-deny, fail2ban, sysctl hardening, then a Lynis score if available.

set -euo pipefail

# ----- defaults & argument parsing -------------------------------------------
SSH_USER=""; SSH_PORT="22"; ALLOW_IP=""; DRY_RUN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --user)     SSH_USER="$2"; shift 2;;
    --ssh-port) SSH_PORT="$2"; shift 2;;
    --allow-ip) ALLOW_IP="$2"; shift 2;;   # if set, SSH is restricted to this source IP
    --dry-run)  DRY_RUN=1; shift;;
    *) echo "Unknown option: $1" >&2; exit 1;;
  esac
done

[[ $EUID -eq 0 ]] || { echo "Run with sudo." >&2; exit 1; }
[[ -n "$SSH_USER" ]] || { echo "Pass --user <name> (the account allowed to SSH in)." >&2; exit 1; }
id "$SSH_USER" >/dev/null 2>&1 || { echo "User '$SSH_USER' does not exist." >&2; exit 1; }

# run() prints the action; executes it only when not in --dry-run mode.
run() { echo "  + $*"; [[ $DRY_RUN -eq 1 ]] || eval "$@"; }
info(){ printf '\n\033[1;32m[*] %s\033[0m\n' "$1"; }

[[ $DRY_RUN -eq 1 ]] && echo "=== DRY RUN: no changes will be made ==="
echo "Hardening: user=$SSH_USER ssh_port=$SSH_PORT allow_ip=${ALLOW_IP:-any}"

# ----- 1. updates ------------------------------------------------------------
info "Updating packages and enabling automatic security updates"
run "apt-get update -qq"
run "DEBIAN_FRONTEND=noninteractive apt-get upgrade -y -qq"
run "DEBIAN_FRONTEND=noninteractive apt-get install -y -qq unattended-upgrades ufw fail2ban"
# Enable unattended-upgrades idempotently by writing the config file directly.
run "cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists \"1\";
APT::Periodic::Unattended-Upgrade \"1\";
EOF"

# ----- 2. SSH hardening (drop-in file, so we never clobber the main config) ---
info "Hardening SSH (keys-only, no root, allowlist user)"
SSHD_DROP="/etc/ssh/sshd_config.d/99-harden.conf"
run "cat > $SSHD_DROP <<EOF
# Managed by harden.sh — re-running overwrites this file (idempotent)
Port $SSH_PORT
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
KbdInteractiveAuthentication no
MaxAuthTries 3
LoginGraceTime 20
AllowUsers $SSH_USER
X11Forwarding no
ClientAliveInterval 300
ClientAliveCountMax 2
EOF"
# Validate BEFORE reloading; a bad config must not be applied.
if [[ $DRY_RUN -eq 0 ]]; then
  if sshd -t; then run "systemctl reload ssh"; else
    echo "  !! sshd config test FAILED — removing drop-in and NOT reloading." >&2
    rm -f "$SSHD_DROP"; exit 1
  fi
else echo "  + sshd -t && systemctl reload ssh"; fi

# ----- 3. UFW firewall (allow rules BEFORE enable) ---------------------------
info "Configuring UFW (default-deny inbound)"
run "ufw --force reset"                       # start clean so re-runs are deterministic
run "ufw default deny incoming"
run "ufw default allow outgoing"
if [[ -n "$ALLOW_IP" ]]; then
  run "ufw allow from $ALLOW_IP to any port $SSH_PORT proto tcp"   # SSH only from your IP
else
  run "ufw limit $SSH_PORT/tcp"               # otherwise rate-limit SSH
fi
run "ufw allow 80,443/tcp"                     # web
run "ufw --force enable"                       # --force skips the interactive y/n

# ----- 4. fail2ban -----------------------------------------------------------
info "Configuring fail2ban (SSH jail)"
run "cat > /etc/fail2ban/jail.local <<EOF
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 5
backend  = systemd
${ALLOW_IP:+ignoreip = 127.0.0.1/8 $ALLOW_IP}

[sshd]
enabled = true
port    = $SSH_PORT
EOF"
run "systemctl enable --now fail2ban"
run "systemctl restart fail2ban"

# ----- 5. sysctl kernel hardening --------------------------------------------
info "Applying sysctl kernel hardening"
run "cat > /etc/sysctl.d/99-harden.conf <<'EOF'
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.icmp_echo_ignore_broadcasts = 1
kernel.randomize_va_space = 2
EOF"
run "sysctl --system >/dev/null"

# ----- 6. benchmark ----------------------------------------------------------
info "Hardening applied. Benchmarking with Lynis (if installed)"
if command -v lynis >/dev/null && [[ $DRY_RUN -eq 0 ]]; then
  lynis audit system --quick 2>/dev/null | grep -i "hardening index" || true
else
  echo "  (install lynis and run 'sudo lynis audit system' to get your score)"
fi

echo
echo "Done. VERIFY NOW, from another terminal, before closing your session:"
echo "  1) Key login still works:  ssh -p $SSH_PORT $SSH_USER@<this-host>"
echo "  2) Password auth refused:  ssh -o PreferredAuthentications=password $SSH_USER@<host>"
echo "  3) Only intended ports:    sudo ss -tulpn"
