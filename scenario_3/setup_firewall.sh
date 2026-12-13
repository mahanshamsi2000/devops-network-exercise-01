#!/usr/bin/env bash
# ============================================================
# setup_firewall.sh - Scenario 3.1
# Configures UFW:
#   - default: deny incoming, allow outgoing
#   - 22/tcp  : only from the local subnet
#   - 80/tcp  : from anywhere
#   - 443/tcp : from anywhere
# Output: firewall_rules.txt
# Usage : sudo ./setup_firewall.sh
#         sudo ALLOWED_SSH_NET=192.168.75.0/24 ./setup_firewall.sh
# ============================================================

set -euo pipefail

# Local network allowed to SSH (exercise default: 192.168.1.0/24)
ALLOWED_SSH_NET="${ALLOWED_SSH_NET:-192.168.1.0/24}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${SCRIPT_DIR}/firewall_rules.txt"

if [[ $EUID -ne 0 ]]; then
    echo "Please run as root: sudo $0" >&2
    exit 1
fi

if ! command -v ufw >/dev/null 2>&1; then
    echo "ufw not found. Install it: sudo apt install -y ufw" >&2
    exit 1
fi

echo "[*] SSH allowed only from: ${ALLOWED_SSH_NET}"

# Start from a clean state
ufw --force reset >/dev/null

# Default policies: block all incoming, allow all outgoing
ufw default deny incoming
ufw default allow outgoing

# Rules (SSH is allowed BEFORE enabling, so we do not lock ourselves out)
ufw allow from "${ALLOWED_SSH_NET}" to any port 22 proto tcp comment 'SSH from local net'
ufw allow 80/tcp  comment 'HTTP'
ufw allow 443/tcp comment 'HTTPS'

# Enable firewall (--force skips the interactive prompt)
ufw --force enable

# Save active rules
{
    echo "=============================================="
    echo " Firewall Rules"
    echo " Host : $(hostname)"
    echo " Date : $(date '+%F %T')"
    echo " SSH allowed from: ${ALLOWED_SSH_NET}"
    echo "=============================================="
    echo
    ufw status numbered
    echo
    echo "--- verbose (default policies) ---"
    ufw status verbose
} > "$OUT"

echo "[+] Done. Rules saved to: ${OUT}"
cat "$OUT"
