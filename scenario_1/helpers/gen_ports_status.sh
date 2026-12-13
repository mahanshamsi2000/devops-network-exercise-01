#!/usr/bin/env bash
# ============================================================
# gen_ports_status.sh - Scenario 1.4
# Generates ports_status.txt (run from the scenario_1 directory)
# ============================================================

{
  echo "=============================================="
  echo " Ports Status Report"
  echo " Host : $(hostname)"
  echo " Date : $(date '+%F %T')"
  echo "=============================================="
  echo

  echo "### 1) All TCP ports in LISTEN state (with process)"
  echo "# -t=TCP  -l=listening  -n=numeric  -p=process (needs sudo)"
  sudo ss -tlnp
  echo

  echo "### 2) All ESTABLISHED connections"
  echo "# Active TCP connections currently open"
  sudo ss -tnp state established
  echo

  echo "### 3) Processes listening on ports 80 and 443"
  echo "# --- Port 80 (HTTP) ---"
  sudo ss -tlnp | grep -E ':80\b' || echo "No process is listening on port 80"
  echo "# --- Port 443 (HTTPS) ---"
  sudo ss -tlnp | grep -E ':443\b' || echo "No process is listening on port 443"
  echo

  echo "### 4) Same check using lsof (alternative method)"
  echo "# -nP = no DNS / no port-name lookup, -sTCP:LISTEN = only listening sockets"
  sudo lsof -nP -iTCP:80 -iTCP:443 -sTCP:LISTEN 2>/dev/null
} > ports_status.txt 2>&1

cat ports_status.txt
