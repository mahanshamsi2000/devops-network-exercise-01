# SHAMSI_network_01 - DevOps Bootcamp Networking Exercise

Environment: Ubuntu 22.04 VM (VMware, NAT), interface ens33, 192.168.75.138/24.

## Structure
scenario_1 ... scenario_5 (see exercise); extra files: helpers/, screenshots/,
http_local_capture.pcap, netplan_validation.txt, port_check_report.txt,
protocols_in_use.txt, installed_packages.txt, commands_history.txt

## Notes and deviations (honest report)
1. Netplan (1.2): file validated with `netplan generate --root-dir`, NOT applied,
   because VM subnet is 192.168.75.0/24 and applying 192.168.1.100 would cut internet.
2. openssh-server was installed to test port 22. Packages installed: see installed_packages.txt.
3. Firewall (3.1): script defaults to 192.168.1.0/24 as in the exercise; also tested
   with ALLOWED_SSH_NET=192.168.75.0/24. Submitted rules use the exercise value.
4. VMware NAT answers ping/RTT on behalf of remote hosts (ttl=128, sub-ms), so RTT,
   ping app.local and mtr results do not reflect real internet paths.
5. traceroute shows only hop 1; traceroute -I fails with "No route to host"
   (also with UFW disabled).
7. Performance test (5.2) ran on loopback (single machine).
