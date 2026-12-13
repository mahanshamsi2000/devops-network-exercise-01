# OSI Model & Troubleshooting - Scenario 2.4

**Scenario:** "A user cannot access the website."
All example outputs below come from a real run on Ubuntu 22.04
(interface `ens33`, IP `192.168.75.138/24`, gateway/DNS `192.168.75.2`).

---

## 1. The 7 OSI Layers (short summary)

| # | Layer | What it does | Example |
|---|-------|--------------|---------|
| 7 | **Application** | Interface to network services used by apps/users | HTTP, DNS, SSH, FTP |
| 6 | **Presentation** | Data format, encryption, compression | TLS/SSL, JSON, UTF-8 |
| 5 | **Session** | Opens, maintains and closes sessions between hosts | NetBIOS, RPC, TLS session |
| 4 | **Transport** | End-to-end delivery, ports, reliability | TCP, UDP |
| 3 | **Network** | Logical addressing and routing between networks | IP, ICMP, routers |
| 2 | **Data Link** | Frames, MAC addressing, delivery inside one LAN | Ethernet, ARP, switches |
| 1 | **Physical** | Bits on the medium: cables, signals, NICs | Cable, Wi-Fi, link LED |

---

## 2. Step-by-step troubleshooting (Layer 1 -> Layer 7)

Rule: **work bottom-up**. If a lower layer is broken, everything above it fails,
so there is no point debugging HTTP when the cable is unplugged.

### Layer 1 - Physical
**Check:** Is the cable/Wi-Fi connected? Is the NIC UP? Any link LED? (In a VM: is the
virtual adapter connected in VMware settings?)

```bash
ip link show ens33          # look for "state UP" and LOWER_UP
ethtool ens33               # speed, duplex, "Link detected: yes"
```
Healthy result seen: `ens33: <BROADCAST,MULTICAST,UP,LOWER_UP> ... state UP`

### Layer 2 - Data Link
**Check:** Does the NIC have a MAC? Are there errors/drops? Can we resolve the
gateway's MAC via ARP? Switch port / VLAN problems?

```bash
ip -s link show ens33       # RX/TX errors and dropped counters
ip neigh show               # ARP table (IP -> MAC)
arp -n                      # same, classic tool
```
Healthy result seen: RX/TX `errors 0, dropped 0`, and
`192.168.75.2 dev ens33 lladdr 00:50:56:e7:01:b4` (gateway MAC known).
If the entry is `FAILED` or `INCOMPLETE`, the gateway is unreachable at L2.

### Layer 3 - Network
**Check:** Does the machine have a valid IP, subnet and default gateway? Can it reach
the gateway and an external IP? Is a route missing?

```bash
ip addr show ens33          # IP and netmask (192.168.75.138/24)
ip route                    # default via 192.168.75.2
ping -c 2 192.168.75.2      # gateway reachable?
ping -c 2 8.8.8.8           # internet reachable by IP (no DNS needed)
traceroute 8.8.8.8          # where does the path break?
```
Healthy result seen: `2 packets transmitted, 2 received, 0% packet loss`,
avg RTT 0.664 ms.
Tip: if `ping 8.8.8.8` works but `ping google.com` fails, the problem is DNS (L7), not L3.

### Layer 4 - Transport
**Check:** Is the web server listening on port 80/443? Is a firewall blocking the
port? Is the connection established?

```bash
ss -tlnp | grep ':80'       # is anything listening?
nc -zv <server-ip> 80       # can we open a TCP connection?
telnet <server-ip> 80       # same test with telnet
sudo ufw status             # firewall rules
sudo iptables -L -n         # low-level firewall rules
```
Healthy result seen: `LISTEN 0 511 0.0.0.0:80`.
"Connection refused" = nothing listening; "timed out" = firewall dropping packets.

### Layer 5 - Session
**Check:** Do sessions get established and kept alive? Too many stuck or half-open
connections? Session timeouts or resets?

```bash
ss -tan state established   # active sessions
ss -s                       # summary: established / time-wait / orphaned
```

### Layer 6 - Presentation
**Check:** Is TLS/SSL working? Expired or invalid certificate? Wrong protocol
version or cipher? Wrong character encoding?

```bash
openssl s_client -connect <server>:443 -servername <server>   # TLS handshake and certificate
curl -vI https://<server>   # shows TLS negotiation and certificate errors
curl -sI http://localhost | grep -i content-type   # content type / encoding
```

### Layer 7 - Application
**Check:** Does DNS resolve the website name? Does the web server answer with the
right HTTP status? Is the app/nginx running? Errors in logs?

```bash
nslookup example.com                     # or: dig example.com
curl -I http://localhost                 # HTTP status code
systemctl status nginx --no-pager        # is the service running?
sudo tail -n 20 /var/log/nginx/error.log # application errors
```
Healthy result seen: `HTTP/1.1 200 OK`, `Server: nginx/1.18.0 (Ubuntu)`.
Common codes: 200 OK, 403 Forbidden, 404 Not Found, 502 Bad Gateway, 503 Unavailable.

---

## 3. Quick summary table (one tool per layer)

| Layer | Main question | Main tool/command |
|-------|---------------|-------------------|
| 1 Physical | Is the link up? | `ip link`, `ethtool` |
| 2 Data Link | Does ARP work? Any errors? | `ip neigh`, `ip -s link` |
| 3 Network | Is IP/route OK? Reachable? | `ping`, `ip route`, `traceroute` |
| 4 Transport | Is the port open? | `ss -tlnp`, `nc -zv`, `telnet` |
| 5 Session | Are sessions healthy? | `ss -tan`, `ss -s` |
| 6 Presentation | Is TLS/cert OK? | `openssl s_client`, `curl -v` |
| 7 Application | Does DNS/HTTP work? | `nslookup`, `curl -I`, `systemctl` |

## 4. Decision flow for this scenario

1. Link down? -> fix cable / VM adapter (L1)
2. Gateway MAC missing? -> check switch/VLAN (L2)
3. Cannot ping gateway or 8.8.8.8? -> fix IP / route (L3)
4. Ping works but port 80 closed/blocked? -> start service / fix firewall (L4)
5. HTTPS certificate error? -> renew/fix certificate (L6)
6. Port open but wrong response or name not resolving? -> fix DNS / web app (L7)
