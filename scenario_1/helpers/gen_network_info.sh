{
  echo "=============================================="
  echo " Network Information Report"
  echo " Host : $(hostname)"
  echo " Date : $(date '+%F %T')"
  echo "=============================================="
  echo

  echo "### 1) All network interfaces (ip link show)"
  echo "# Lists every interface with its state (UP/DOWN) and MAC address"
  ip link show
  echo

  echo "### 2) Interfaces - brief view (ip -br addr)"
  ip -br addr
  echo

  echo "### 3) Current IP addresses (ip addr show)"
  echo "# Full detail of IPv4/IPv6 addresses assigned to each interface"
  ip addr show
  echo

  echo "### 4) Default gateway (ip route show default)"
  echo "# The router that traffic leaves through when no specific route matches"
  ip route show default
  echo

  echo "### 5) Full routing table (ip route)"
  ip route
  echo

  echo "### 6) DNS servers configured (/etc/resolv.conf)"
  echo "# Note: on Ubuntu 22.04 this points to the local systemd-resolved stub (127.0.0.53)"
  cat /etc/resolv.conf
  echo

  echo "### 7) Real upstream DNS servers (resolvectl status)"
  echo "# The actual DNS servers systemd-resolved forwards queries to"
  resolvectl status | grep -E "Link|DNS Servers|Current DNS"
} > network_info.txt 2>&1
