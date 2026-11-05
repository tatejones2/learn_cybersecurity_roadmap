#!/usr/bin/env bash
#
# recon.sh — timestamped nmap sweep of a target YOU OWN, with change detection (Module 08)
#
# Usage:   ./recon.sh <target-ip-or-host>
# Example: ./recon.sh 203.0.113.10
#
# LEGAL: only scan systems you own or are explicitly authorized to test.
# Scanning third parties violates DigitalOcean's AUP and likely the law.
#
# What it does:
#   1. Runs a service/version scan of all ports.
#   2. Saves output to scans/<target>-<timestamp>.txt
#   3. Diffs against the PREVIOUS scan of the same target so a newly-opened
#      (or newly-closed) port is obvious. That diff is the real value:
#      "what changed since last time?" is the question defenders care about.

set -euo pipefail        # -e exit on error, -u unset=error, -o pipefail catch pipe failures

# --- argument check -----------------------------------------------------------
if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <target-ip-or-host>   (a host you own/are authorized to scan)" >&2
  exit 1
fi
target="$1"

# --- require nmap -------------------------------------------------------------
command -v nmap >/dev/null || { echo "nmap not installed: sudo apt install nmap" >&2; exit 1; }

# --- set up output dir --------------------------------------------------------
outdir="scans"
mkdir -p "$outdir"
stamp=$(date -u +%Y%m%dT%H%M%SZ)
safe_target=${target//[^A-Za-z0-9._-]/_}       # sanitize target for use in a filename
outfile="$outdir/${safe_target}-${stamp}.txt"

echo "Scanning $target  (all 65535 ports, service/version detection)..."
echo "This can take a few minutes on -p- . Output -> $outfile"

# -sV service/version, -p- all ports, -T4 faster timing, -Pn skip ping (works even if ICMP filtered)
# Not using sudo/-sS here so it runs unprivileged; add 'sudo' + '-sS' for a stealthier SYN scan.
nmap -sV -p- -T4 -Pn -oN "$outfile" "$target"

# --- find the previous scan of this target and diff ---------------------------
prev=$(ls -1t "$outdir/${safe_target}-"*.txt 2>/dev/null | sed -n '2p')   # 2nd newest = previous run
if [[ -n "${prev:-}" ]]; then
  echo
  echo "=== Change since previous scan ($prev) ==="
  # Compare only the port lines (e.g. '22/tcp open ssh ...'); ignore timestamps/summary noise.
  if diff <(grep -E '^[0-9]+/(tcp|udp)' "$prev") \
          <(grep -E '^[0-9]+/(tcp|udp)' "$outfile"); then
    echo "No port changes since last scan."
  else
    echo ">>> Ports changed since last scan (see diff above). Investigate anything NEW."
  fi
else
  echo
  echo "First scan for this target — saved as the baseline for next time."
fi
