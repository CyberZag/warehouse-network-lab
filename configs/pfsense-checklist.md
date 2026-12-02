Lab, not production. Fictional addresses. No passwords in this file.

# pfSense setup checklist

pfSense CE in VirtualBox is the edge firewall and the remote-access VPN. This checklist is the click path for that lab. It is not a backup of a firewall that has already been built.

Do this after you have read the addressing and the rule tables in [design/network-design.md](../design/network-design.md). If a menu name has moved, use the search box in the pfSense UI and write the version you installed into the README.

Two stages:

- **Stage B.** pfSense by itself. WAN, a staff LAN, a guest NIC, DHCP, DNS, guest isolation, and the VPN. Do this first.
- **Stage C.** Optional, and only in GNS3 once the Cisco lab also works. pfSense LAN becomes the transit link `10.10.1.1/30`. DHCP moves off pfSense.

Packet Tracer cannot be cabled to this VM.

## 1. VirtualBox VM

- pfSense CE, AMD64, the DVD ISO from the pfSense project site. Architecture amd64.
- 1 GB RAM, one CPU, at least 8 GB disk. A lab runs in that size.
- Three NICs. Write down each adapter's MAC from the VirtualBox settings. You will match the MAC at the pfSense console instead of guessing which one is em0.

Stage B, internet first:

| Adapter | VirtualBox mode | pfSense name | Address |
| --- | --- | --- | --- |
| 1 | NAT | WAN | DHCP from VirtualBox, usually in 10.0.2.0/24 |
| 2 | Internal network `lab-lan` | LAN | 10.10.10.1/24 |
| 3 | Internal network `lab-guest` | GUEST | 10.10.20.1/24 |

Put a staff test VM on `lab-lan` and a guest test VM on `lab-guest`. Do not bridge any adapter to the physical network. The lab stays inside VirtualBox.

Stage B, VPN test that is easy to explain:

Move adapter 1 from NAT to Internal network `lab-isp`. Set the WAN address to `172.16.1.2/24`. Put a "home" VM on `lab-isp` at `172.16.1.10/24`. That VM is the VPN client. It connects to `172.16.1.2`. It will not have internet in this mode. Write down which mode the WAN is in whenever you test, because "no internet" is expected on `lab-isp` and is a fault on NAT.

You can instead keep NAT and forward host UDP 1194 to guest UDP 1194, then point the VPN client on the host at `127.0.0.1`. That works. It is harder to draw. Pick one VPN test. Do not run both at the same time.

## 2. Install and assign interfaces

1. Boot the ISO and accept the installer defaults.
2. At the console, assign interfaces by MAC. WAN is adapter 1, LAN is adapter 2, OPT1 is adapter 3.
3. Console menu, option 2, set the LAN address to `10.10.10.1/24` if it is not already. Set OPT1 to `10.10.20.1/24`.
4. From the staff VM, open `https://10.10.10.1`. The certificate warning is expected on a lab firewall. Accept it for this lab.
5. The console prints the starting username and password. Change the password in the first-run wizard. Do not copy either password into git.
6. Wizard values: hostname `fw01`, domain `contoso.local`, upstream DNS `1.1.1.1` and `9.9.9.9`. Those two are public resolvers, not lab hosts. Uncheck the option that lets WAN DHCP override the system DNS, so VirtualBox does not quietly replace the resolvers. Set the timezone to the timezone of the computer you are using, so the firewall log matches your ticket times.

## 3. WAN checks

On Interfaces, WAN:

- Uncheck **Block private networks and loopback addresses**. VirtualBox NAT uses `10.0.2.0/24`, and the lab ISP uses `172.16.1.0/24`. With the box checked, pfSense drops its own WAN gateway. This is the usual reason a fresh lab firewall has no internet.
- Leave "block bogon networks" on. If WAN DHCP then fails, write down what you saw and test again with it off. Do not turn it off in advance "just in case."
- Do not add a rule that opens the web UI on WAN.

From Diagnostics, Ping, source WAN, target `1.1.1.1`. Then ping `example.com`. If the IP works and the name does not, the problem is DNS, not the route. The runbook uses that split on purpose.

## 4. DHCP

Services, DHCP Server.

LAN:

- Enable.
- Range `10.10.10.50` to `10.10.10.200`.
- DNS server: `10.10.10.1` (this firewall's resolver).
- Domain: `contoso.local`.
- Static mapping for admin01 at `10.10.10.10`, and for user01 at `10.10.10.51`, using the MAC you read from each VM. `.10` sits below the dynamic range. `.51` sits inside it. The static mapping is what keeps `.51` stable.

GUEST:

- Enable.
- Range `10.10.20.50` to `10.10.20.200`.
- DNS servers: `1.1.1.1` and `1.0.0.1`. Type them. If you leave DNS blank, pfSense hands out its own address and the guest can ask it for `contoso.local`.
- Domain: leave blank.

Renew the lease on each test VM and confirm the address, the gateway, and the DNS server with `ipconfig /all` or `ip -4 addr` and `ip route`.

## 5. DNS Resolver

Services, DNS Resolver.

- Enable.
- Network interfaces: LAN and localhost only. Do not select GUEST.
- Outgoing interfaces: WAN.
- Enable forwarding mode, so internet names go to `1.1.1.1` and `9.9.9.9`.
- Leave DNSSEC off until a plain lookup works. DNSSEC can make a first lab look like "DNS is down."
- Host overrides, only for names you actually use in stage B. A reasonable pair is `fw01.contoso.local` = `10.10.10.1` and `user01.contoso.local` = `10.10.10.51`.

From the staff VM:

```text
nslookup example.com 10.10.10.1
nslookup user01.contoso.local 10.10.10.1
```

The first should return a public address. The second should return `10.10.10.51` after you add the override. Paste your output into the verification file. Do not type an answer you did not get.

There is no domain override for `contoso.local` in stage B. Add one only in stage C, pointing at `10.10.30.10`, and only after dns01 answers.

## 6. Aliases

Firewall, Aliases. Type Network unless noted.

| Name | Value |
| --- | --- |
| net_staff | 10.10.10.0/24 |
| net_guest | 10.10.20.0/24 |
| net_servers | 10.10.30.0/24 |
| net_printers | 10.10.40.0/24 |
| net_mgmt | 10.10.99.0/24 |
| net_transit | 10.10.1.0/30 |
| net_vpn | 10.200.0.0/24 |
| host_admin01 | 10.10.10.10 (type Host) |

Use the names in the rules so a later change of address happens in one place.

## 7. Stage B firewall rules

pfSense uses the first matching rule. A pass-any above a reject makes the reject dead. Replies to a connection you allowed are allowed by the state table. You do not add a second rule for the reply.

Guest tab, top to bottom. Tick **Log** on each reject so the firewall log shows the test. Do not log the pass rules or the log becomes noise.

| Order | Action | Source | Destination | Description |
| --- | --- | --- | --- | --- |
| 1 | Pass ICMP | net_guest | GUEST address | guest may ping its gateway |
| 2 | Reject | net_guest | net_staff | guest isolation, log |
| 3 | Reject | net_guest | 10.0.0.0/8 | no other internal 10/8, log |
| 4 | Reject | net_guest | 172.16.0.0/12 | no RFC1918, log |
| 5 | Reject | net_guest | 192.168.0.0/16 | no RFC1918, log |
| 6 | Pass | net_guest | any | guest internet |

Rule 1 is what makes "ping the gateway" work. Rules 3 to 5 do not replace rule 2. Rule 2 is there so the log line says staff, which is the test you are going to run.

LAN tab:

- Do not delete the anti-lockout rule. That rule is how you still reach the web UI from the staff LAN.
- Add a reject, source net_staff, destination net_guest, above the general allow.
- Keep the default pass from the LAN net to any, so staff can use the internet and the resolver.

WAN tab: leave the default deny. The only extra pass you should see later is UDP 1194 for OpenVPN, added by the wizard. Do not pass TCP 443 on WAN.

Tests from the VMs:

- Staff pings `10.10.10.1`, pings `1.1.1.1`, and resolves `example.com`.
- Guest pings `10.10.20.1` and `1.1.1.1`.
- Guest pings `10.10.10.1` and it fails.
- Status, System Logs, Firewall, filtered by the guest address, shows the reject.

If the guest can ping `1.1.1.1` and cannot resolve names, check the DNS servers on the guest lease before you touch the firewall rules.

## 8. Remote-access VPN

VPN, OpenVPN, Wizards.

1. Type of server: Local User Access.
2. Create a CA named `lab-ca`. Key length 2048. Lifetime 3650 days is fine for a lab.
3. Create a server certificate named `lab-ovpn`.
4. Server: interface WAN, protocol UDP on IPv4 only, port 1194, description `lab-remote-access`.
5. Tunnel network: `10.200.0.0/24`.
6. Leave **Redirect Gateway** unchecked. This is a split tunnel.
7. IPv4 Local Network: `10.10.10.0/24` for stage B. For stage C, after the Cisco lab is attached, use `10.10.10.0/24,10.10.30.0/24,10.10.40.0/24`. If the wizard accepts only one, add the others by editing the server after the wizard. Check the client routing table either way.
8. DNS server for clients: `10.10.10.1` in stage B, `10.10.30.10` in stage C.
9. Leave the wizard's "pass all traffic from clients" box **unchecked**. If it is already checked, delete that pass-any rule on the OpenVPN tab before you add the rules below. A pass-any at the top hides them.
10. Let the wizard add the WAN rule for UDP 1194. Then open the WAN rules and confirm it is UDP, destination the WAN address, port 1194.

OpenVPN tab, stage B, top to bottom:

| Order | Action | Source | Destination | Description |
| --- | --- | --- | --- | --- |
| 1 | Reject, log | net_vpn | net_guest | VPN is not a path into the guest VLAN |
| 2 | Pass | net_vpn | net_staff | VPN clients may reach staff |

No final pass to any. Internet stays on the home PC, not through the tunnel.

System, User Manager:

- User `vpnuser01`.
- Set the password on the firewall. Do not put it in this repo, in a ticket, or in a screenshot.
- Give the user a certificate.

System, Package Manager: install `openvpn-client-export` if it is available. Export the client for vpnuser01. The file contains keys. It matches `*.ovpn` in `.gitignore`. Leave it out of git.

On the home VM (or the host, if you chose the NAT forward), import that file. Set the remote host to the address this PC can actually reach:

| WAN mode | Remote host | Port |
| --- | --- | --- |
| Internal `lab-isp` | 172.16.1.2 | 1194 UDP |
| NAT plus a host forward | 127.0.0.1 | 1194 UDP |

Connect. Then check both sides:

- pfSense Status, OpenVPN, shows vpnuser01, a virtual address in `10.200.0.0/24`, and the real address of the home PC.
- The client has an address in `10.200.0.0/24` and a route to `10.10.10.0/24`. On Windows that is `route print -4`. On Linux it is `ip route`.
- From the client, ping `10.10.10.1`.

If the client never connects, use [runbook section 6](../runbook/troubleshooting.md#6-vpn-will-not-connect). Do not add a pass-any rule to "make it work" before those checks.

## 9. Stage C only

Skip this until Packet Tracer (or the GNS3 copy of it) and stage B both work on their own.

1. From the pfSense console, set LAN to `10.10.1.1/30`. Doing it in the web UI from a staff VM will drop the session and leave you with no route back.
2. Disable DHCP on LAN and on GUEST. Two DHCP servers on one VLAN will hand out different gateways.
3. System, Routing, Static Routes: `10.10.0.0/16` via `10.10.1.2` on LAN.
4. Firewall, NAT, Outbound: switch to Hybrid. Add a rule, interface WAN, source `10.10.0.0/16`, translation to the WAN address. Automatic rules NAT the network on the LAN NIC only. After this change, that network is `10.10.1.0/30`, and the VLAN subnets would leave untranslated.
5. Guest is now a VLAN behind R1, not an OPT interface. You can remove OPT1 in this stage. Isolation is still enforced here, by source address, because R1 routes and does not hide the client address.
6. Replace the stage B LAN rules with the list below. Keep the anti-lockout rule at the top.
7. Edit the OpenVPN server: local networks `10.10.10.0/24,10.10.30.0/24,10.10.40.0/24`, DNS `10.10.30.10`.
8. Replace the OpenVPN rules with the stage C list below.
9. Services, DNS Resolver: add a domain override for `contoso.local` to `10.10.30.10` only after a lookup against dns01 works from a staff PC.

Stage C rules on the LAN (transit) tab, under the anti-lockout rule:

| Order | Action | Source | Destination | Description |
| --- | --- | --- | --- | --- |
| 1 | Reject, log | net_guest | net_staff | guest isolation |
| 2 | Reject, log | net_guest | net_servers | guest isolation |
| 3 | Reject, log | net_guest | net_printers | guest isolation |
| 4 | Reject, log | net_guest | net_mgmt | guest isolation |
| 5 | Reject, log | net_guest | net_transit | guest does not manage the firewall |
| 6 | Pass | net_guest | any | guest internet |
| 7 | Reject | net_staff | net_guest | staff does not enter guest |
| 8 | Pass | host_admin01 | net_mgmt | admin01 may manage |
| 9 | Reject, log | any | net_mgmt | everyone else stays off management |
| 10 | Pass | net_staff | any | staff to servers, printers, internet |
| 11 | Pass | net_servers | any | servers may answer and may update |
| 12 | Pass | net_printers | net_staff | printers answer staff |
| 13 | Pass | net_printers | net_servers | printers answer servers |
| 14 | Reject, log | net_printers | any | printers do not browse |

Stage C rules on the OpenVPN tab:

| Order | Action | Source | Destination | Description |
| --- | --- | --- | --- | --- |
| 1 | Reject, log | net_vpn | net_guest | no guest access |
| 2 | Reject, log | net_vpn | net_mgmt | VPN is not the management path |
| 3 | Pass | net_vpn | net_servers | file and DNS |
| 4 | Pass | net_vpn | net_printers | printing |
| 5 | Pass | net_vpn | net_staff | reach a staff PC |

A Windows firewall on the staff PC may still drop ping. If the router can ping the PC and the VPN client cannot, check the PC before you open the VPN rules wider.

## 10. What to record when this works

Write the pfSense version and the VirtualBox version in the README. Paste the checks into [design/verification.md](../design/verification.md). The checks worth saving are: a staff lease, a guest lease, a guest ping to `10.10.10.1` that fails, the firewall log line for that ping, the OpenVPN status row, and a ping from the VPN client to the staff gateway. Use your output. The checklist does not contain sample results.
