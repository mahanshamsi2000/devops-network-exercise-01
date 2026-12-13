#!/usr/bin/env bash
# ============================================================
# port_check.sh - Scenario 2.3
# Tests whether ports 80 (HTTP), 22 (SSH), 3306 (MySQL) are open.
# Methods: telnet (as requested) + nc -zv (alternative)
# Usage  : ./port_check.sh [host]      (default: localhost)
# Output : prints a report and saves it to port_check_report.txt
# ============================================================

set -u

HOST="${1:-localhost}"
TIMEOUT=3
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT="${SCRIPT_DIR}/port_check_report.txt"

# Format: "port:service"
PORTS=("80:HTTP (web server)" "22:SSH" "3306:MySQL")

# Check a single port with telnet; returns 0 if open
check_telnet() {
    local host="$1" port="$2"
    # 'sleep 1' keeps stdin open so telnet can finish connecting;
    # telnet prints "Connected to" only when the TCP handshake succeeds
    (sleep 1; echo quit) | timeout "$TIMEOUT" telnet "$host" "$port" 2>&1 | grep -q "Connected to"
}

# Check a single port with netcat; returns 0 if open
check_nc() {
    nc -z -w "$TIMEOUT" "$1" "$2" >/dev/null 2>&1
}

# Print to screen AND append to report
log() { echo "$*" | tee -a "$REPORT"; }

: > "$REPORT"
log "=============================================="
log " Port Check Report"
log " Target : ${HOST}"
log " Date   : $(date '+%F %T')"
log "=============================================="
log ""
log "$(printf '%-6s %-22s %-10s %-10s' PORT SERVICE TELNET NETCAT)"
log "--------------------------------------------------"

open_count=0
for entry in "${PORTS[@]}"; do
    port="${entry%%:*}"
    service="${entry#*:}"

    if check_telnet "$HOST" "$port"; then t="OPEN"; else t="CLOSED"; fi
    if check_nc "$HOST" "$port";     then n="OPEN"; else n="CLOSED"; fi
    [[ "$t" == "OPEN" ]] && open_count=$((open_count + 1))

    log "$(printf '%-6s %-22s %-10s %-10s' "$port" "$service" "$t" "$n")"
done

log ""
log "Summary: ${open_count} of ${#PORTS[@]} ports are open on ${HOST}."
log ""
log "Notes:"
log " - Status is determined live by attempting a TCP connection."
log " - OPEN   = a service accepted the connection on that port."
log " - CLOSED = connection refused or timed out (no service listening,"
log "            or blocked by a firewall)."
log " - Testing 'localhost' checks the service itself; testing from"
log "   another machine would also verify firewall/network reachability."
