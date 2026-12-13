 #!/usr/bin/env bash
# ============================================================
# network_performance.sh - Scenario 5.2
# 1) Bandwidth (TCP) with iperf3
# 2) Latency and jitter (ping + iperf3 UDP)
# 3) Packet loss (ping + iperf3 UDP)
# 4) Full report in performance_report.txt
# Usage : ./network_performance.sh [server-ip]   (default: 127.0.0.1)
# Note  : with 127.0.0.1 the test runs over loopback (single machine),
#         so results show host capability, not a real network link.
# ============================================================

set -u

SERVER="${1:-127.0.0.1}"
DURATION=5
PING_COUNT=10
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT="${SCRIPT_DIR}/performance_report.txt"
SERVER_PID=""

cleanup() {
    [[ -n "$SERVER_PID" ]] && kill "$SERVER_PID" 2>/dev/null
}
trap cleanup EXIT

for tool in iperf3 ping; do
    command -v "$tool" >/dev/null 2>&1 || { echo "Missing: $tool (sudo apt install -y iperf3)" >&2; exit 1; }
done

section() {
    echo
    echo "=============================================="
    echo " $1"
    echo "=============================================="
}

# Start a local iperf3 server only when testing this machine
if [[ "$SERVER" == "127.0.0.1" || "$SERVER" == "localhost" ]]; then
    iperf3 -s -1 >/dev/null 2>&1 &
    SERVER_PID=$!
    sleep 1
fi

{
    echo "Network Performance Report"
    echo "Host   : $(hostname)"
    echo "Target : ${SERVER}"
    echo "Date   : $(date '+%F %T')"

    section "1) Bandwidth - iperf3 TCP (${DURATION}s)"
    iperf3 -c "$SERVER" -t "$DURATION" 2>&1 | tail -n 8

    section "2) Latency and packet loss - ping (${PING_COUNT} packets)"
    ping -c "$PING_COUNT" -i 0.2 "$SERVER" 2>&1 | tail -n 4
    echo "# mdev in the rtt line = standard deviation of latency (jitter estimate)"

    section "3) Jitter and packet loss - iperf3 UDP (${DURATION}s, 100 Mbit/s)"
    # The -1 server exits after one test, so start a fresh one for UDP
    if [[ -n "$SERVER_PID" ]]; then
        kill "$SERVER_PID" 2>/dev/null; sleep 1
        iperf3 -s -1 >/dev/null 2>&1 &
        SERVER_PID=$!
        sleep 1
    fi
    iperf3 -c "$SERVER" -u -b 100M -t "$DURATION" 2>&1 | tail -n 7
    echo "# Jitter (ms) and Lost/Total datagrams are in the receiver summary line"

    echo
    echo "=============== END OF REPORT ==============="
} > "$REPORT" 2>&1

cat "$REPORT"
echo
echo "Report saved to: ${REPORT}"
