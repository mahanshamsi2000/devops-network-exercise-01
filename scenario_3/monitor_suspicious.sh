#!/usr/bin/env bash
# ============================================================
# monitor_suspicious.sh - Scenario 3.2
# 1) IPs with more than THRESHOLD connections
# 2) Failed SSH login attempts (from auth.log or journalctl)
# 3) Remote IPs connected to non-standard ports (> 1000)
# 4) Full report saved to security_report.txt
# Usage : sudo ./monitor_suspicious.sh
#         sudo THRESHOLD=1 ./monitor_suspicious.sh   (for testing)
# ============================================================

set -u

THRESHOLD="${THRESHOLD:-100}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT="${SCRIPT_DIR}/security_report.txt"
AUTH_LOG="/var/log/auth.log"

section() {
    echo
    echo "=============================================="
    echo " $1"
    echo "=============================================="
}

# Failed SSH logins: use auth.log if present, otherwise the journal
failed_ssh_lines() {
    if [[ -r "$AUTH_LOG" ]]; then
        grep "sshd.*Failed password" "$AUTH_LOG"
    else
        journalctl -u ssh -u sshd --no-pager 2>/dev/null | grep "sshd.*Failed password"
    fi
}

{
    echo "Security Report"
    echo "Host : $(hostname)"
    echo "Date : $(date '+%F %T')"

    # ---- 1) IPs with many connections ----
    section "1) Remote IPs with more than ${THRESHOLD} connections"
    echo "# Counts TCP/UDP connections per remote IP (ss), threshold = ${THRESHOLD}"
    ss -ntu | awk 'NR>1 {print $6}' | sed -E 's/:[0-9]+$//; s/^\[//; s/\]$//' \
        | grep -vE '^(\*|)$' | sort | uniq -c | sort -rn \
        | awk -v t="$THRESHOLD" '$1 > t {print}' > /tmp/_hi_conn.$$
    if [[ -s /tmp/_hi_conn.$$ ]]; then
        echo "COUNT  IP"
        cat /tmp/_hi_conn.$$
    else
        echo "No IP has more than ${THRESHOLD} connections (normal)."
    fi
    rm -f /tmp/_hi_conn.$$
    echo
    echo "# Top 5 IPs by connection count (for reference)"
    ss -ntu | awk 'NR>1 {print $6}' | sed -E 's/:[0-9]+$//' \
        | grep -vE '^(\*|)$' | sort | uniq -c | sort -rn | head -5

    # ---- 2) Failed SSH logins ----
    section "2) Failed SSH login attempts"
    failed="$(failed_ssh_lines)"
    if [[ -n "$failed" ]]; then
        echo "Total failed attempts: $(echo "$failed" | wc -l)"
        echo
        echo "# Failed attempts per source IP"
        echo "$failed" | grep -oE 'from [0-9a-fA-F.:]+' | awk '{print $2}' \
            | sort | uniq -c | sort -rn
        echo
        echo "# Last 5 failed attempts"
        echo "$failed" | tail -5
    else
        echo "No failed SSH logins found (log: ${AUTH_LOG} / journalctl)."
    fi

    # ---- 3) Remote IPs on ports > 1000 ----
    section "3) Remote IPs connected to non-standard ports (> 1000)"
    echo "# Established connections where the REMOTE port is > 1000"
    echo "# COUNT  REMOTE_IP:PORT"
    ss -ntH state established | awk '{n=split($4,a,":"); if (a[n]+0>1000) print $4}' \
        | sort | uniq -c | sort -rn
    echo
    echo "# Established connections where the LOCAL port is > 1000 (client side)"
    echo "# COUNT  REMOTE_IP  (peers we are talking to from high local ports)"
    ss -ntH state established | awk '{n=split($3,l,":"); if (l[n]+0>1000) {r=$4; sub(":[0-9]+$","",r); print r}}' \
        | sort | uniq -c | sort -rn
    echo
    echo "# Local listening ports > 1000 (services exposed on this host)"
    ss -tlnH | awk '{n=split($4,a,":"); if (a[n]+0 > 1000) print $4}' | sort -u
    echo "=============== END OF REPORT ==============="
} > "$REPORT" 2>&1

cat "$REPORT"
echo
echo "Report saved to: ${REPORT}"
