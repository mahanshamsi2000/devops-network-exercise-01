# SHAMSI_network_01 - DevOps Bootcamp Networking Exercise

Environment: Ubuntu 22.04 VM (VMware, NAT), interface `ens33`, `192.168.75.138/24`.
Repository: https://github.com/mahanshamsi2000/devops-network-exercise-01

## Structure

```text
SHAMSI_network_01/
├── scenario_1/  network_info.txt, 01-netcfg.yaml, test_connectivity.sh,
│                connectivity_report.txt, ports_status.txt
├── scenario_2/  http_capture.pcap, dns_capture.pcap, tcpdump_analysis.txt,
│                wireshark_analysis.txt, port_check.sh, osi_troubleshooting.md
├── scenario_3/  setup_firewall.sh, firewall_rules.txt,
│                monitor_suspicious.sh, security_report.txt
├── scenario_4/  dns_config.txt, routing_analysis.txt, network_topology.txt
├── scenario_5/  tcp_vs_udp.md, network_performance.sh, performance_report.txt (bonus)
├── commands_history.txt
├── installed_packages.txt
└── README.md
```

Extra files (not required by the exercise): `scenario_1/helpers/`,
`scenario_1/netplan_validation.txt`, `scenario_2/screenshots/`,
`scenario_2/http_local_capture.pcap`, `scenario_2/port_check_report.txt`,
`scenario_5/protocols_in_use.txt`.

## How to run the scripts

```bash
./scenario_1/test_connectivity.sh
./scenario_2/port_check.sh [host]
sudo ALLOWED_SSH_NET=192.168.75.0/24 ./scenario_3/setup_firewall.sh
sudo ./scenario_3/monitor_suspicious.sh        # THRESHOLD=1 for testing
./scenario_5/network_performance.sh [server-ip]
```

## Notes and deviations (honest report)

1. **Netplan (1.2):** validated with `netplan generate --root-dir`, NOT applied,
   because the VM subnet is 192.168.75.0/24 and applying 192.168.1.100 would cut
   the internet. Do not copy `01-netcfg.yaml` into `/etc/netplan/` on this VM.
2. **Packages:** `openssh-server` was installed to test port 22. All relevant
   packages are listed in `installed_packages.txt`.
3. **Firewall (3.1):** the script defaults to `192.168.1.0/24` as in the exercise;
   it was also tested with `ALLOWED_SSH_NET=192.168.75.0/24`. The submitted
   `firewall_rules.txt` uses the exercise value.
4. **VMware NAT** answers ping/RTT on behalf of remote hosts (ttl=128, sub-ms),
   so RTT, `ping app.local` and `mtr` results do not reflect real internet paths.
5. **Traceroute:** only hop 1 is visible; `traceroute -I` fails with
   "No route to host", also with UFW disabled.
6. **Performance test (5.2)** ran on loopback (single machine), so it measures
   the host, not a real network link.
7. **DNS (4.1)** was changed temporarily with `resolvectl` and reverted afterwards..
