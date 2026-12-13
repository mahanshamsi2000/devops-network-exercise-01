# TCP vs UDP - Scenario 5.1

## 1. Main differences

| Feature | TCP | UDP |
|---------|-----|-----|
| Connection | Connection-oriented (3-way handshake) | Connectionless |
| Reliability | Reliable: ACKs, retransmission | Unreliable: no delivery guarantee |
| Ordering | Guarantees in-order delivery | No ordering |
| Speed / overhead | Slower, 20+ byte header | Faster, 8 byte header |
| Flow/congestion control | Yes | No |
| Typical use | Web, email, file transfer | DNS, streaming, VoIP, games |

## 2. Which protocol for which service?

| Service | Protocol | Why |
|---------|----------|-----|
| Video streaming | UDP (often QUIC/UDP) | Low latency matters more than a few lost frames |
| File transfer (FTP) | TCP | Every byte must arrive intact and in order |
| DNS query | UDP (TCP for large answers) | Tiny request/response; handshake would add cost |
| Web browsing (HTTP/HTTPS) | TCP (HTTP/3 uses QUIC over UDP) | Reliable page delivery |
| VoIP call | UDP | Real-time; retransmitting old audio is useless |
| Database query | TCP | Data integrity and ordering are essential |

## 3. Protocols used on this system

Evidence from my VM (full raw output in `protocols_in_use.txt`):

**TCP (listening):**
- 22/tcp   - sshd (SSH, installed for testing)
- 80/tcp   - nginx (HTTP)
- 631/tcp  - cupsd (printing, localhost only)
- 53/tcp   - systemd-resolved stub (127.0.0.53, localhost only)

**UDP:**
- 53/udp   - systemd-resolved DNS stub (127.0.0.53)
- 5353/udp - mDNS (local name discovery)
- 68/udp   - DHCP client, talking to the DHCP server 192.168.75.254:67
- two random high ports (34377, 54693) - UDP sockets owned by avahi-daemon (mDNS service)

**Observation:** there were no active (ESTABLISHED) TCP connections at that
moment, but a UDP "connection" to the DHCP server was visible. Services that
need reliability (web, SSH) listen on TCP, while lightweight request/response
services (DNS, DHCP, mDNS) use UDP.

Commands: `netstat -tuln` (t=TCP, u=UDP, l=listening, n=numeric) and `ss -tuln`.
Earlier captures (scenario 2) also showed HTTP over TCP and DNS over UDP.
