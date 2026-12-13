#!/usr/bin/env bash
# ============================================================
# test_connectivity.sh - Scenario 1.3
# Tests: ping 8.8.8.8, ping google.com, DNS lookup for github.com
# Output: connectivity_report.txt (in the script's directory)
# ============================================================

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT="${SCRIPT_DIR}/connectivity_report.txt"
COUNT=5

# Write one section header to the report
section() {
    {
        echo
        echo "=============================================="
        echo " $1"
        echo "=============================================="
    } >> "$REPORT"
}

# Run a ping test and report PASS/FAIL
ping_test() {
    local target="$1"
    section "Ping test: ${target} (${COUNT} packets)"
    if ping -c "$COUNT" -W 3 "$target" >> "$REPORT" 2>&1; then
        echo "RESULT: PASS - ${target} is reachable" >> "$REPORT"
        echo "[PASS] ping ${target}"
    else
        echo "RESULT: FAIL - ${target} is NOT reachable" >> "$REPORT"
        echo "[FAIL] ping ${target}"
    fi
}

# Run a DNS resolution test and report PASS/FAIL
dns_test() {
    local domain="$1"
    section "DNS resolution test: ${domain}"
    if nslookup "$domain" >> "$REPORT" 2>&1; then
        echo "RESULT: PASS - ${domain} resolved" >> "$REPORT"
        echo "[PASS] DNS ${domain}"
    else
        echo "RESULT: FAIL - could not resolve ${domain}" >> "$REPORT"
        echo "[FAIL] DNS ${domain}"
    fi
}

# Start with a fresh report on every run
{
    echo "Connectivity Report"
    echo "Host : $(hostname)"
    echo "Date : $(date '+%F %T')"
} > "$REPORT"

ping_test "8.8.8.8"
ping_test "google.com"
dns_test  "github.com"

echo
echo "Report saved to: ${REPORT}"
