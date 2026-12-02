Lab, not production. Fictional office, fictional addresses, no real passwords.

# Network design: 20-person lab office

This is the plan for a fictional office on `contoso.local`. It is the network to build in Cisco Packet Tracer or GNS3, and in pfSense on VirtualBox. Nothing in this file was captured from a running lab.

The office in the story has about 20 people. The lab itself uses a handful of PCs, one DNS server, one file server, and two printers. Those devices stand in for the floor. A 24-port switch with the same VLANs would cover the 20 people. The VLAN and subnet plan does not change when more PCs are added.

## What this lab is

- Staff, guest, server, printer, and management traffic on separate VLANs.
- One subnet per VLAN, with the third octet matching the VLAN number so an address is easy to read on a ticket.
- DHCP on the router, with reservations for the PCs, servers, and printers that must keep a stable address.
- DNS for `contoso.local` on `dns01`.
- Routing between VLANs on a router-on-a-stick. A Layer 3 switch config is included as the other way to do the same job.
- Guest traffic blocked from every internal subnet. Guests can use the internet and can ping only their own gateway.
- pfSense as the edge firewall, with a remote-access VPN for one lab user.

## What this lab is not

- Not a network that has been built yet. Command output, screenshots, and "what broke" notes come after the build.
- Not Wi-Fi. There is no access point in the lab. In a real small office the guest SSID would be bridged to VLAN 20 and the staff SSID to VLAN 10. The switch port toward that AP would be a trunk. That sentence is the idea. It is not a configuration in this repo.
- Not VoIP. A phone VLAN would be the same pattern: its own VLAN, its own subnet, DHCP, and `switchport voice vlan` on a port that also has a PC. VLAN 50 and `10.10.50.0/24` are free if that is added later. There is no phone and no QoS config here.
- Not IPv6. The troubleshooting steps stay on IPv4, which is what the junior tickets in this runbook are about.
- Packet Tracer and VirtualBox do not share a cable. The Cisco build and the pfSense build are two labs with one addressing plan. Joining them is optional and is a GNS3 job, described at the end.

## Topology

```mermaid
flowchart TB
  isp["Lab ISP 172.16.1.1"]
  fw["pfSense fw01"]
  vpn["VPN clients 10.200.0.0/24"]
  rtr["R1 router-on-a-stick"]
  sw["SW1"]
  staff["Staff VLAN 10"]
  guest["Guest VLAN 20"]
  servers["Servers VLAN 30"]
  printers["Printers VLAN 40"]
  mgmt["Management VLAN 99"]

  isp --- fw
  fw --- vpn
  fw --- rtr
  rtr --- sw
  sw --- staff
  sw --- guest
  sw --- servers
  sw --- printers
  sw --- mgmt
```

| Link | From | To | Addresses |
| --- | --- | --- | --- |
| Lab ISP | simulated ISP | pfSense WAN | 172.16.1.1 and 172.16.1.2 |
| Transit | pfSense LAN | R1 GigabitEthernet0/1 | 10.10.1.1 and 10.10.1.2, mask /30 |
| Trunk | R1 GigabitEthernet0/0 | SW1 GigabitEthernet0/1 | tagged VLANs 10, 20, 30, 40, 99. Native VLAN 999, unused |

The /30 has four addresses and two that can be used: `10.10.1.1` and `10.10.1.2`. The network address is `10.10.1.0`. The broadcast is `10.10.1.3`. The mask is `255.255.255.252`. One address is the firewall. The other is the router. That is the whole link.

## VLANs

| VLAN | Name | Who is on it | Gateway |
| --- | --- | --- | --- |
| 10 | STAFF | Staff PCs, including admin01 and user01 | 10.10.10.1 |
| 20 | GUEST | Guest PCs. Untrusted. Internet only | 10.10.20.1 |
| 30 | SERVERS | dns01 and file01 | 10.10.30.1 |
| 40 | PRINTERS | printer01 and printer02 | 10.10.40.1 |
| 99 | MANAGEMENT | Switch management, and the router gateway | 10.10.99.1 |
| 999 | NATIVE-UNUSED | Nothing. No access ports that are up | none |

VLAN 1 is shut. The native VLAN on the trunk is 999 so untagged frames are not staff or guest traffic. VLAN 999 is allowed on the trunk and has no IP on the router, so those frames are not routed.

Two staff PCs talk to each other through the switch only. The router does not see that traffic, and an ACL on the router cannot separate them. Traffic between VLANs always goes to the gateway.

## IP addressing plan

Every user subnet is a /24. The mask is `255.255.255.0`. A /24 has 256 addresses, of which 254 can be hosts. Twenty people do not need a smaller subnet. A /24 is used so the VLAN number and the third octet match: VLAN 10 is `10.10.10.0/24`, VLAN 20 is `10.10.20.0/24`. The match is for the person reading the ticket. The VLAN number and the subnet do not have to match. Management uses 99, and the transit link uses `10.10.1.0/30`, on purpose, so they are not mistaken for a user VLAN.

| VLAN | Subnet | Gateway | Usable range | DHCP for clients | Reserved or static |
| --- | --- | --- | --- | --- | --- |
| 10 | 10.10.10.0/24 | 10.10.10.1 | .1 to .254 | .50 to .200, except .51 | .10 admin01, .51 user01 |
| 20 | 10.10.20.0/24 | 10.10.20.1 | .1 to .254 | .50 to .200 | none |
| 30 | 10.10.30.0/24 | 10.10.30.1 | .1 to .254 | .50 to .80 | .10 dns01, .11 file01 |
| 40 | 10.10.40.0/24 | 10.10.40.1 | .1 to .254 | .50 to .80 | .10 printer01, .11 printer02 |
| 99 | 10.10.99.0/24 | 10.10.99.1 | .1 to .254 | no DHCP | .1 router, .2 switch |
| transit | 10.10.1.0/30 | n/a | .1 and .2 | no DHCP | .1 pfSense, .2 R1 |
| VPN | 10.200.0.0/24 | pfSense | .1 to .254 | OpenVPN pool | none |
| lab ISP | 172.16.1.0/24 | 172.16.1.1 | .1 to .254 | no | .2 pfSense WAN, .10 home PC |

`.0` is the network address and `.255` is the broadcast on each /24. Neither is assigned to a host.

`10.200.0.0/24` is the VPN pool. It is outside `10.10.0.0/16` so it does not overlap the office. Do not put the VPN pool inside an office subnet.

On the Layer 3 switch design there is no separate router. The switch itself owns the gateways, including `10.10.99.1`. There is no `10.10.99.2` in that design. Do not run both designs at once. Both would claim `10.10.10.1`.

## Port map

Packet Tracer switch 2960-24TT. Eight staff ports stand in for the floor.

| Port | Device | VLAN | Address |
| --- | --- | --- | --- |
| FastEthernet0/1 | admin01 | 10 | 10.10.10.10 |
| FastEthernet0/2 | user01 | 10 | 10.10.10.51 |
| FastEthernet0/3-8 | spare staff | 10 | DHCP |
| FastEthernet0/9 | guest01 | 20 | DHCP |
| FastEthernet0/10 | dns01 | 30 | 10.10.30.10 |
| FastEthernet0/11 | file01 | 30 | 10.10.30.11 |
| FastEthernet0/12 | printer01 | 40 | 10.10.40.10 |
| FastEthernet0/13 | printer02 | 40 | 10.10.40.11 |
| FastEthernet0/14-24 | unused, shut | 999 | none |
| GigabitEthernet0/1 | trunk to R1 | trunk | native 999 |
| GigabitEthernet0/2 | unused, shut | n/a | none |

## DHCP

The main Packet Tracer build serves DHCP from R1. The pools are in [configs/router-ios.txt](../configs/router-ios.txt). A host reservation does not inherit options from the network pool, so each reservation repeats the gateway, the DNS server, and the domain name.

| Pool | Network | Gateway | DNS | Domain | Lease | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| STAFF | 10.10.10.0/24 | 10.10.10.1 | 10.10.30.10 | contoso.local | 1 day | dynamic .50-.200 except the reservations |
| GUEST | 10.10.20.0/24 | 10.10.20.1 | 1.1.1.1 and 1.0.0.1 | none | 8 hours | public DNS, not dns01 |
| SERVERS | 10.10.30.0/24 | 10.10.30.1 | 10.10.30.10 | contoso.local | 1 day | small pool plus two reservations |
| PRINTERS | 10.10.40.0/24 | 10.10.40.1 | 10.10.30.10 | contoso.local | 1 day | small pool plus two reservations |
| management | none | 10.10.99.1 | n/a | n/a | n/a | static only |

The gateway, the DNS server, and the domain name are DHCP options 3, 6, and 15.

Excluded from dynamic assignment:

- Each gateway and the rest of `.1` through `.49` on that subnet.
- `.201` through `.254` on staff and guest.
- `.81` through `.254` on servers and printers.
- The address `.51` on staff, because it is reserved for user01.

Reservations in the file use made-up MACs. The second hex digit is `2`, which marks them as locally administered, so they are not pretending to be a real vendor. Packet Tracer will give each PC a different MAC. After the first lease, compare `show ip dhcp binding` with the `client-identifier` in the pool. IOS writes an Ethernet client id as `01` plus the MAC. Example: MAC `02:00:00:00:00:11` is `0102.0000.0000.0011`. If they differ, change the pool to the value the binding shows. Until it matches, the PC still gets some address from the pool. The lab is fine. The reservation is the part to practice.

| Device | Placeholder MAC | Address |
| --- | --- | --- |
| admin01 | 02:00:00:00:00:10 | 10.10.10.10 |
| user01 | 02:00:00:00:00:11 | 10.10.10.51 |
| dns01 | 02:00:00:00:00:30 | 10.10.30.10 |
| file01 | 02:00:00:00:00:31 | 10.10.30.11 |
| printer01 | 02:00:00:00:00:40 | 10.10.40.10 |
| printer02 | 02:00:00:00:00:41 | 10.10.40.11 |

In Packet Tracer, set dns01, file01, and the printers to those static addresses for the first build. A static address plus a DHCP reservation for the same address will fight if the device is also set to DHCP. Pick one on the device. The reservation in the router config is what to practice once the MAC matches.

Guest DNS is `1.1.1.1` and `1.0.0.1`, which are public resolvers, not lab hosts. Guests then have no need to reach dns01, and they are not given the internal name list.

The other DHCP method is a helper. Use it only when the pools are removed from the router and dns01 is the only DHCP server. The router forwards the client's broadcast to `10.10.30.10` and tells the server which interface it arrived on, so the server picks the right scope. Do not add a helper on VLAN 30. The server is already on that VLAN. The commands are in [configs/dhcp-helper-ios.txt](../configs/dhcp-helper-ios.txt). The Packet Tracer server appliance has one DHCP scope in its window, so it is a poor place to serve five VLANs. Keep the router pools for the Packet Tracer build.

There is no DHCP on VLAN 99. A switch that gets its management address by DHCP is a switch you lose when DHCP breaks.

## DNS

| Name | Type | Address |
| --- | --- | --- |
| dns01.contoso.local | A | 10.10.30.10 |
| file01.contoso.local | A | 10.10.30.11 |
| printer01.contoso.local | A | 10.10.40.10 |
| printer02.contoso.local | A | 10.10.40.11 |
| sw01.contoso.local | A | 10.10.99.2 |
| rtr01.contoso.local | A | 10.10.99.1 |
| admin01.contoso.local | A | 10.10.10.10 |
| user01.contoso.local | A | 10.10.10.51 |

Staff, servers, and printers use `10.10.30.10`. Guests do not.

On dns01, forward internet names to `1.1.1.1`. `example.com` is a documentation name and is the test lookup used by the diagnostic scripts before `contoso.local` exists.

Reverse (PTR) records are not part of the first build. Add them later if you want the practice. Do not block the rest of the lab on them.

In the pfSense-only build, before dns01 exists, the pfSense DNS Resolver does this job for the staff LAN. Steps are in the pfSense checklist. Do not point guests at that resolver.

## Inter-VLAN routing

Router-on-a-stick is the build to do in Packet Tracer.

1. SW1 GigabitEthernet0/1 is a trunk, 802.1Q, native VLAN 999, allowed VLANs 10, 20, 30, 40, 99, and 999. DTP is off (`switchport nonegotiate`, and the port is set to trunk, not dynamic).
2. R1 GigabitEthernet0/0 has no IP address. One subinterface per VLAN uses `encapsulation dot1Q <vlan>` and the gateway address.
3. Each PC's default gateway is the subinterface on its own VLAN.
4. The router has connected routes for those subnets. No extra route is required for staff to reach servers.
5. The default route `0.0.0.0/0` via `10.10.1.1` is only for traffic leaving the lab toward pfSense. If that cable is not connected, the route does not install, and routing between VLANs still works.

Check from user01: ping `10.10.10.1`, then ping `10.10.30.1`, then ping `10.10.30.10`. If the first works and the second does not, the router is not forwarding between VLANs. If the second works and the third does not, routing is fine and the server is the problem.

The Layer 3 switch file does the same thing with VLAN interfaces (SVIs) instead of router subinterfaces, and `ip routing` turned on. The uplink to pfSense is a routed port, not a trunk. Use that file instead of the router, not as well as the router.

## Firewall rules and guest isolation

Two devices can enforce this. In Packet Tracer, the router ACLs are the enforcement. On pfSense, the rules in the checklist are the enforcement. When both exist, pfSense repeats the guest rule so a mistake on the router is not the only line. The Cisco lists are stateless. The printer list has to permit the printer's own packets back to staff and servers. pfSense keeps a connection table, so a reply to a connection it already allowed does not need a second wide rule.

Guest, inbound on the guest gateway:

| Order | Action | What |
| --- | --- | --- |
| 1 | permit | DHCP (UDP bootps and bootpc) |
| 2 | permit | ICMP to 10.10.20.1 only |
| 3 | deny, log | any destination in 10.0.0.0/8, 172.16.0.0/12, or 192.168.0.0/16 |
| 4 | permit | everything else, which is the internet |

So a guest can ping `10.10.20.1` and can send traffic to a public address. A guest cannot ping `10.10.10.1`, `10.10.30.10`, `10.10.40.10`, or `10.10.99.2`.

Staff, inbound on the staff gateway:

| Order | Action | What |
| --- | --- | --- |
| 1 | permit | 10.10.10.10 to 10.10.99.0/24 |
| 2 | deny | everyone else to 10.10.99.0/24 |
| 3 | deny | staff to 10.10.20.0/24 |
| 4 | permit | everything else (servers, printers, internet) |

Servers may answer staff and printers and may use the internet. They may not open new connections into the guest or management subnets.

Printers may use DHCP, ping `10.10.40.1`, and talk to staff and servers. They may not use the internet. A printer firmware update will not work with this rule. That is a choice for the lab: a printer does not get a general internet path. Opening it later would be a deliberate change, written down.

Management: SSH to the switch and the router is allowed from admin01 (`10.10.10.10`) only. The console is left open because the Packet Tracer or GNS3 console is the "keyboard in the closet" path. Do not copy an open console into a real network. There is no password in the repo. Set a secret on the device when you want SSH, and do not commit it.

Test, once the PCs have addresses:

- From user01, ping `10.10.30.10`. This should work.
- From guest01, ping `10.10.30.10`. This should fail.
- From guest01, ping `10.10.20.1`. This should work.
- From user01, ping `10.10.99.2`. This should fail.
- From admin01, ping `10.10.99.2`. This should work.

Then `show access-lists` on the router. The guest deny lines should have a match count after the failed ping. If the count stays at 0, the packet is not hitting that ACL. Check the VLAN on the port before you rewrite the list.

`clear access-list counters GUEST-IN` resets the numbers before a retest.

## Remote-access VPN

pfSense runs OpenVPN for one lab user, `vpnuser01`. The password is set on the firewall and is not written in this repo. The client profile contains keys. `*.ovpn` is gitignored. Do not commit it.

| Item | Value |
| --- | --- |
| Mode | Remote access, UDP, port 1194, on the WAN |
| Tunnel network | 10.200.0.0/24 |
| What the client is told to route | Staff, servers, and printers. Not guest. Not management. Not a full tunnel |
| Stage B, pfSense alone | Route 10.10.10.0/24. DNS is the pfSense LAN address |
| Stage C, behind the Cisco lab | Route 10.10.10.0/24, 10.10.30.0/24, and 10.10.40.0/24. DNS is 10.10.30.10 |
| Internet | Split tunnel. The home PC keeps its own internet. The lab does not carry it |

Split tunnel means "only the office subnets go through the VPN." A full tunnel would send all of the client's traffic through pfSense and would need an outbound NAT rule for `10.200.0.0/24`. That is a later experiment, not the first build.

The click path, the firewall rules on the OpenVPN tab, and the two ways to reach the WAN from a test PC are in [configs/pfsense-checklist.md](../configs/pfsense-checklist.md).

## Build order

Do these in order. Save after each one that works. If a pasted line is rejected, write down the line and the message, skip that line, and keep going. `remark`, `lease 0 8`, the banner, and `ip ssh version 2` before the key exists are the lines most likely to be picky on an older image.

### A. Packet Tracer or GNS3

1. Place R1 (2911), SW1 (2960), admin01 on Fa0/1, user01 on Fa0/2, guest01 on Fa0/9, dns01 on Fa0/10, file01 on Fa0/11, printer01 on Fa0/12, printer02 on Fa0/13. Cable the PCs and servers to the switch with straight-through copper. Cable SW1 Gi0/1 to R1 Gi0/0.
2. Paste [configs/switch-ios.txt](../configs/switch-ios.txt) into SW1. Paste [configs/router-ios.txt](../configs/router-ios.txt) into R1. If `interface range` fails, configure one port and repeat it.
3. On dns01 set `10.10.30.10/24`, gateway `10.10.30.1`, DNS `10.10.30.10`. Turn on the DNS service and add the A records in the table above. On file01 set `10.10.30.11/24`, gateway `10.10.30.1`, DNS `10.10.30.10`. On each printer set the static address from the table, gateway `10.10.40.1`, DNS `10.10.30.10`.
4. Set the PCs to DHCP. Confirm with `ipconfig` and, on R1, `show ip dhcp binding`.
5. From user01: ping the gateway, ping dns01, `nslookup printer01.contoso.local`.
6. From guest01: ping `10.10.20.1` (works), ping dns01 (fails), and check the ACL counters. Do not use a guest lookup of `example.com` as a test inside Packet Tracer. Guest DNS is a public resolver, and Packet Tracer has no path to it. A failed guest lookup there is the missing path, not a broken record.
7. `copy running-config startup-config` on R1 and SW1, and save the simulator file.
8. Leave pfSense disconnected. Internet pings will fail here. That is expected. Inter-VLAN tests do not need the internet.
9. Do the break-and-fix sheets in [labs/](../labs/) that use Packet Tracer. Fill in My results from your own output.

GNS3 uses the same text. Only the interface names change if the image names them differently. Do not change the addresses.

### B. pfSense in VirtualBox

Follow [configs/pfsense-checklist.md](../configs/pfsense-checklist.md) for a firewall with its own LAN and guest NIC, DHCP, DNS Resolver, guest rules, and the VPN. This part does not require the Cisco lab. Prove DHCP, a staff ping to the internet, a guest ping that cannot reach the staff subnet, and one VPN session.

### C. Optional: one network in GNS3

When A and B both work, rebuild the Cisco part in GNS3 and connect R1 Gi0/1 to the pfSense LAN. Then:

1. Move the pfSense LAN address to `10.10.1.1/30`. Do this from the pfSense console, not from the web page, or you will lock yourself out of the page.
2. Turn off DHCP on pfSense. The router is the DHCP server.
3. Add a static route for `10.10.0.0/16` via `10.10.1.2`.
4. Add outbound NAT for `10.10.0.0/16`. Automatic NAT covers only the subnet on the pfSense NIC, which is now the tiny transit link. Without this, staff can ping `10.10.1.1` and still have no internet.
5. Apply the stage C firewall rules in the checklist.
6. Point VPN clients at the server and printer subnets, and at `10.10.30.10` for DNS.

Packet Tracer cannot take the pfSense cable. Do not spend the day trying to join them inside Packet Tracer.

## Verification

The commands to run, with blank space for your output, are in [verification.md](verification.md). Leave them blank until you have run them.
