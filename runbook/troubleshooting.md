Lab, not production. Fictional addresses on contoso.local.

# Network troubleshooting runbook

Use this when something on the lab network does not work. The headings are what the user says, not the cause. The same words can come from a bad cable, a wrong VLAN, or a wrong DNS server. The checks exist so you do not skip to the wrong fix.

The command examples show the lines that matter. They are not output from this lab. The last digits of a 169.254 address, the timings, and the lease times will not match your screen. Paste your own output into the ticket.

Addresses used below:

| Name | Address |
| --- | --- |
| Staff gateway | 10.10.10.1 |
| Guest gateway | 10.10.20.1 |
| Server gateway | 10.10.30.1 |
| dns01 | 10.10.30.10 |
| file01 | 10.10.30.11 |
| printer01 | 10.10.40.10 |
| Switch management | 10.10.99.2 (10.10.99.1 if you built the Layer 3 switch instead) |
| pfSense, stage B staff LAN | 10.10.10.1 |
| pfSense, stage C transit | 10.10.1.1 |
| Public resolver used by guests | 1.1.1.1 |
| Documentation name for a DNS test | example.com |

## How to work a ticket

1. Write down the user's words before you change anything.
2. Save the current state of the one interface you might edit.

```text
show running-config interface FastEthernet0/2
```

3. Start at check 1 of the matching section. Do not jump to the fix.
4. Change one thing. Test. If it did not help, put it back before the next change.
5. Fill in [ticket-template.md](ticket-template.md) while you go. Include the last check that passed and the first check that failed.

On this lab you are allowed to break a VLAN and fix it. On a network someone is using, you do not remove a VLAN from a trunk, clear every DHCP binding, or edit an ACL until you have written down the current state and you know who else that VLAN serves.

Cisco commands below are from privileged mode, the `#` prompt. `enable` gets you there. Packet Tracer PCs have a command prompt on the Desktop tab with `ipconfig`, `ping`, `tracert`, and `nslookup`.

A ping proves that ICMP got an answer. It does not prove that printing, DNS, or a VPN works. A failed ping does not always prove the path is down: many PCs drop ping and still share files. When ping fails and the router can ping that same PC, check the PC firewall before you rebuild the network.

## 1. No IP address or a 169.254 address

The PC has no IPv4 address, `0.0.0.0`, or an address in `169.254.0.0/16`. Windows uses `169.254.x.x` with mask `255.255.0.0` when DHCP did not answer. That range is not routed. The user cannot reach the gateway, the internet, or a printer until this is fixed.

### Checks for no IP address

**1. Is the link up?**

Physical first. Look at the cable and the link light. Then:

Windows:

```text
Get-NetAdapter
```

You want `Status` of `Up` on the adapter they use. `Disconnected` means you stop. No VLAN change will help a port with no link.

Cisco:

```text
show interfaces status
show interfaces status err-disabled
```

Example of a healthy port:

```text
Fa0/2  user01  connected  10  a-full  a-100
```

Example of a failed check:

```text
Fa0/2  user01  notconnect  10  auto  auto
Fa0/2  user01  err-disabled  10  auto  auto
Fa0/2  user01  disabled  10  auto  auto
```

`notconnect` is no link. `disabled` means someone shut the port. `err-disabled` means the switch turned it off, usually BPDU guard (a cable looped back, or another switch on an access port) or port security.

**2. Which VLAN is the port in?**

```text
show vlan brief
show mac address-table interface FastEthernet0/2
show running-config interface FastEthernet0/2
```

You want FastEthernet0/2 in VLAN 10 for user01, and the PC's MAC learned in VLAN 10. A MAC learned in VLAN 20 on that port means the port VLAN is wrong. The PC may still get an address. That address will be a guest address, which is section 8, not this section.

If the VLAN is right and the MAC is missing, the PC is not transmitting. Go back to the cable and the NIC.

**3. Can DHCP broadcasts reach the router?**

```text
show interfaces trunk
show ip interface brief
```

Example of a healthy trunk:

```text
Port  Mode  Encapsulation  Status    Native vlan
Gi0/1 on    802.1q         trunking  999

Port  Vlans allowed on trunk
Gi0/1 10,20,30,40,99,999
```

A failed check is `Gi0/1` not in trunking status, native VLAN 1 when the other end is 999, or VLAN 10 missing from the allowed list. Also check the router: `GigabitEthernet0/0.10` should be `up/up` with `10.10.10.1`. `up/down` means the trunk or the encapsulation does not match. `administratively down` means the interface is shut.

**4. Does the pool have a free address?**

```text
show ip dhcp pool
show ip dhcp binding
```

Compare leased addresses with the staff range. Dynamic staff addresses are `.50` through `.200`, except `.51`, which is reserved. When nothing is left, a new PC gets no lease. An existing reservation can still work while a new PC fails. That split is the clue.

**5. What does the PC say?**

Windows:

```text
ipconfig /all
```

Example of a failed check, the lines that matter:

```text
Autoconfiguration IPv4 Address. . . : 169.254.23.17
Subnet Mask . . . . . . . . . . . : 255.255.0.0
Default Gateway . . . . . . . . . :
DHCP Enabled. . . . . . . . . . . : Yes
```

There is no DHCP server line and no gateway. The last two octets of `169.254` will be different on your PC. `Media disconnected` means you should have stopped at check 1.

Example of a healthy staff PC:

```text
IPv4 Address. . . . . . . . . . . : 10.10.10.51
Subnet Mask . . . . . . . . . . . : 255.255.255.0
Default Gateway . . . . . . . . . : 10.10.10.1
DHCP Enabled. . . . . . . . . . . : Yes
DHCP Server . . . . . . . . . . . : 10.10.10.1
DNS Servers . . . . . . . . . . . : 10.10.30.10
```

Linux:

```text
ip -4 addr
ip -4 route
```

A healthy line looks like `inet 10.10.10.51/24`. A failed check is no `inet` line, or `inet 169.254.x.x/16`, and no `default via` line.

### Likely fix for no IP address

| What failed | What you change |
| --- | --- |
| No link | Reseat the cable, confirm the NIC is enabled, `no shutdown` on the switch port |
| err-disabled | Remove the loop or the extra MAC, then `shutdown` and `no shutdown` on that port. If you skip the cause, it goes err-disabled again |
| Wrong VLAN | `switchport access vlan 10` on a staff port. This section's "no address" case is a VLAN with no DHCP path. A port in VLAN 20 still gets an address |
| VLAN missing on the trunk | `switchport trunk allowed vlan add 10` on the switch trunk. If `add` is rejected, set the full list: `switchport trunk allowed vlan 10,20,30,40,99,999`. Match native VLAN 999 on that trunk |
| Router subinterface down | `no shutdown` on `GigabitEthernet0/0.10`, and confirm `encapsulation dot1Q 10` |
| Pool exhausted | Shorten a test exclusion, or clear an abandoned lab lease. See lab 03. Do not clear every binding on a network people are using |
| PC set to static by mistake, or a stale 169.254 | `ipconfig /release` then `ipconfig /renew` on Windows. On Linux, renew with NetworkManager or restart the interface after the server side is fixed |

After the change, renew the lease and confirm the gateway and the DNS server, not only the address.

### Ticket notes for no IP address

Write the adapter status, the VLAN, whether the trunk allows that VLAN, and the `ipconfig /all` output. The fix line is the one command that restored the lease. Verification is a fresh `ipconfig /all` plus a ping of the gateway.

## 2. Cannot reach the internet

The PC has a normal address and still cannot open sites or ping a public address. Split the path before you blame "the internet."

### Checks for no internet

**1. Ping the gateway. It is on the same subnet, so this does not test the default route yet.**

Windows:

```text
ping -n 4 10.10.10.1
```

Linux:

```text
ping -c 4 -W 2 10.10.10.1
```

Example of a healthy result:

```text
Reply from 10.10.10.1: bytes=32 time=1ms TTL=255
```

Linux healthy result: `4 packets transmitted, 4 received, 0% packet loss`.

Read a failure this way:

| Message | What it usually means |
| --- | --- |
| `Destination host unreachable` from the PC itself, or `100% packet loss` with `Address unreachable` | The PC could not ARP for that address. Wrong VLAN, wrong mask, or the gateway is down |
| `Network is unreachable` | The PC has no route. Often no gateway is set |
| `Request timed out` | A route exists and nothing answered. A filter, a down hop, or a device that drops ping |
| `Reply from 10.10.10.1: Destination host unreachable` | You reached a router. The next hop is the problem, not the PC NIC |

If the gateway does not answer, go back to section 1. Do not chase DNS.

**2. Confirm the address, the mask, and the gateway on the PC.**

```text
ipconfig /all
```

```text
ip -4 addr
ip -4 route
```

You want mask `255.255.255.0` and gateway `10.10.10.1` on staff. A gateway of `10.10.10.254`, or any address that is not `.1`, still lets the PC ping other staff PCs and even ping `.1` (same subnet, no default route needed). It will not reach `10.10.30.10` or `1.1.1.1`.

**3. Ping past the gateway, still by IP.**

From the PC:

```text
ping -n 4 10.10.30.10
ping -n 4 1.1.1.1
```

Use `ping -c 4 -W 2` on Linux.

| Result | Where the fault is |
| --- | --- |
| Gateway works, `10.10.30.10` works, `1.1.1.1` fails | Past the office router. Default route, pfSense NAT, or the lab has no internet path. Packet Tracer alone has no internet. That failure is expected there |
| Gateway works, `10.10.30.10` fails | Inter-VLAN routing, an ACL, or the server. Use section 8 |
| `1.1.1.1` works and a site name does not | DNS. Use section 3. The internet path is fine |

**4. On the router, look at the default route and ping from the router itself.**

```text
show ip route
ping 10.10.30.10
ping 1.1.1.1
```

You want a connected route for each VLAN and, when pfSense is cabled, `S* 0.0.0.0/0` via `10.10.1.1`. If `GigabitEthernet0/1` is down, that default route is absent and inter-VLAN pings still work. A single `.` and then `!!!!` on the first ping can be normal while ARP happens. `.....` is a failure.

From pfSense, Diagnostics, Ping, source WAN, target `1.1.1.1`. If the firewall cannot ping out, the PCs will not either. Check the WAN address and, on a VirtualBox NAT or lab-ISP WAN, that **Block private networks** is unchecked.

**5. Trace the path.**

Windows:

```text
tracert -d 1.1.1.1
```

Linux:

```text
traceroute -n -w 2 -m 10 1.1.1.1
```

`-d` and `-n` skip name lookups so a DNS fault does not make the trace look slow. You want hop 1 to be the PC's gateway. If hop 1 is the gateway and later hops time out, the PC and the gateway are fine and the break is further along. If hop 1 already times out, stay on the gateway, the VLAN, and the ACL.

The scripts in [scripts/](../scripts/) collect this ping, the DNS lookup, and this trace into one file. They do not log into the router.

### Likely fix for no internet

| What failed | What you change |
| --- | --- |
| Wrong gateway on the PC | Set DHCP again, or set the gateway to the `.1` address of that VLAN. Renew or apply, then ping `1.1.1.1` |
| No default route on the router | `ip route 0.0.0.0 0.0.0.0 10.10.1.1` and a live cable on the transit port |
| pfSense drops the WAN gateway | Uncheck Block private networks on WAN when the WAN address is RFC1918 |
| PCs reach pfSense and still have no internet after stage C | Outbound NAT must include `10.10.0.0/16`, not only `10.10.1.0/30`. Static route `10.10.0.0/16` via `10.10.1.2` must exist or replies have no path back |
| Names fail, IP ping works | Section 3 |

### Ticket notes for no internet

Write three results: ping of the gateway, ping of `1.1.1.1`, and one name lookup. Those three lines tell the next person which third of the path you cleared. If you are in Packet Tracer with no pfSense, say so, and do not call a failed public ping a fault.

## 3. DNS is not resolving

Ping of an IP works. Ping or a browser using a name does not. Or `nslookup` fails outright.

### Checks for DNS

**1. Separate "the server did not answer" from "the name does not exist."**

Windows and Linux:

```text
nslookup printer01.contoso.local 10.10.30.10
nslookup example.com 10.10.30.10
```

The second argument forces the server. A wrong DNS address on the PC cannot hide inside this test.

Example of a healthy lookup:

```text
Server:   dns01.contoso.local
Address:  10.10.30.10

Name:     printer01.contoso.local
Address:  10.10.40.10
```

Example of a timeout, which means no answer:

```text
DNS request timed out.
    timeout was 2 seconds.
Server:   UnKnown
Address:  10.10.30.10
```

Example of an answer that says the name is missing:

```text
Server:   dns01.contoso.local
Address:  10.10.30.10

*** dns01.contoso.local can't find printer01.contoso.local: Non-existent domain
```

A timeout is a path or a dead server. `Non-existent domain` means you reached a DNS server and it has no record. Adding a cable will not fix a missing record. Creating the record will not fix a timeout.

**2. See which server the PC is actually using.**

```text
ipconfig /all
```

```text
cat /etc/resolv.conf
resolvectl status
```

Staff, servers, and printers should show `10.10.30.10`. Guests should show `1.1.1.1` or `1.0.0.1`, not dns01. If the PC shows `10.10.30.99` or a blank DNS server, the DHCP options are wrong or someone set the adapter by hand. Fix the pool, then renew. A host reservation does not inherit the network pool. If user01 is reserved, the DNS server has to be set on the `STAFF-USER01` pool too.

**3. If the forced lookup times out, ping the DNS server by IP.**

```text
ping -n 4 10.10.30.10
```

If ping fails, this is not a DNS problem yet. Use section 8 or section 1. If ping works and nslookup still times out, the host is up and the DNS service is not. On the Packet Tracer server, the DNS service must be On. On pfSense, the resolver must be enabled and, for guests, must not be the server they were given.

**4. Flush a stale negative answer only after the server is correct.**

Windows:

```text
ipconfig /flushdns
```

Then repeat the lookup. Flushing first, before you know the server is right, only hides the next test.

### Likely fix for DNS

| What you saw | What you change |
| --- | --- |
| Timeout, and ping of `10.10.30.10` fails | Fix the path to dns01. VLAN, trunk, gateway, or the server NIC |
| Timeout, and ping of `10.10.30.10` works | Turn the DNS service on, or fix the address the PC is querying |
| Non-existent domain | Add the A record. Do not rebuild DHCP |
| PC uses the wrong DNS address | Correct `dns-server` on the pool the PC actually uses, including the reservation pool. Then `ipconfig /renew` |
| Guest cannot resolve internet names | The guest scope should hand out `1.1.1.1` and `1.0.0.1`. Confirm with `ipconfig /all` |
| `1.1.1.1` pings and `example.com` does not, on pfSense | Resolver forwarding, and WAN DHCP not overwriting the system DNS |

### Ticket notes for DNS

Paste the forced `nslookup`, including the server address it printed, and say whether that result was a timeout or a name error. Paste `ipconfig /all` showing the DNS server line. Verification is the same lookup after the change, plus one open of a name the user cares about, such as `printer01.contoso.local`.

## 4. Duplicate IP address

A PC pops up an address conflict, or two devices behave badly and `arp` does not stay on one MAC. DHCP reservations and a static address set to the same number will do this if both are online.

### Checks for a duplicate IP

**1. Confirm the address the user thinks they have.**

```text
ipconfig /all
```

Note the IPv4 address and the physical address (the MAC).

**2. Look at ARP on the PC and on the router.**

Windows:

```text
arp -a
```

Linux:

```text
ip neigh
```

Cisco:

```text
show ip arp 10.10.10.51
show mac address-table address <mac you saw>
show ip dhcp binding
show ip dhcp conflict
```

Example of a healthy ARP line. The MAC will be the gateway's real MAC in your lab, not this one:

```text
10.10.10.1    00-1a-2b-3c-4d-5e    dynamic
```

A failed check is two different MACs for `10.10.10.51` if you catch both, or the ARP entry flipping when you ping and run `arp -a` again. `show ip dhcp conflict` lists an address the router refused to hand out because it got an answer to its probe.

On the switch, `show mac address-table` should show one port for that MAC. The same MAC on two ports, moving, means a loop or a device that moved. A different MAC claiming the same IP is the duplicate.

**3. Find the second device.**

Match each MAC to a port:

```text
show mac address-table address <first-mac>
show mac address-table address <second-mac>
```

The port description in the lab config (`user01`, `admin01`, and so on) tells you which device. A static address on a spare PC set to `10.10.10.51` is the usual lab cause.

Windows records a conflict in Event Viewer, Windows Logs, System, from TCP/IP, with text about an address conflict. Search for the address. You do not need the event number.

### Likely fix for a duplicate IP

Set one of the two devices back to DHCP, or give the extra device an address that is not reserved and not already in `show ip dhcp binding`. Then `clear arp` on the router is optional. The tables age out. From the PC, `arp -d` on Windows clears its cache so you are not looking at the old MAC.

Do not "fix" it by turning DHCP off.

If the router shows a conflict for an address nobody is using anymore, `clear ip dhcp conflict <address>` lets the pool use it again. Clear a specific address, not the whole table, unless you are in the lab and you wrote the table down first.

### Ticket notes for a duplicate IP

Write both MACs, both switch ports, and which device you changed. Verification is a ping of the address and one `arp -a` that shows a single MAC, plus `show ip dhcp binding` for that address.

## 5. The network is slow

"Slow" is not a cause. Separate loss from delay, and the local LAN from the internet, or you will rebuild a switch because a website is far away.

### Checks for a slow network

**1. One user, or everyone?**

One PC points at that port, that cable, or that NIC. Every PC on one VLAN points at the gateway or the trunk. Every VLAN points at the firewall or the path out.

**2. Ping the gateway 20 times and read the loss and the time.**

Windows:

```text
ping -n 20 10.10.10.1
```

Linux:

```text
ping -c 20 -W 2 10.10.10.1
```

On this lab, a healthy gateway ping is a few milliseconds and no loss. Tens or hundreds of milliseconds to the local gateway, or dropped replies, are a local problem. Then ping `1.1.1.1` the same way. If the gateway is clean and the public ping is slow or lossy, the office LAN is not the thing to reconfigure.

**3. Read the port counters.**

```text
show interfaces FastEthernet0/2
show interfaces status
```

You want the speed and duplex line to agree with the PC, usually `Full-duplex, 100Mb/s` or `a-full a-100` in the status table. The `a-` means it negotiated.

A failed check:

```text
Half-duplex, 10Mb/s
```

when the other end is full duplex, plus counters that climb: CRC, input errors, runts, collisions, late collisions. Late collisions are the classic duplex-mismatch sign. A port forced to 10/half while the PC is on auto can also just be slow, with clean counters, because it negotiated down. Write down which of the two you actually have.

**4. If everyone is slow, check the trunk and the CPU before you replace cables.**

```text
show interfaces GigabitEthernet0/1
show processes cpu
show spanning-tree vlan 10
```

A trunk with climbing CRC is a bad cable or a mismatch on that link. CPU that stays near the top of the scale while users are idle, with input rates high on more than one port, is a loop. BPDU guard should have shut the offending access port. `show interfaces status err-disabled` finds it.

`show spanning-tree vlan 10` should show the access port as forwarding. A port stuck blocking has no clean path.

### Likely fix for a slow network

| What you saw | What you change |
| --- | --- |
| Forced speed or duplex | `speed auto` and `duplex auto` on the access port, unless you have a written reason to force both ends to the same value. Forcing only one end is how mismatches happen |
| err-disabled access port | Remove the loop, then `shutdown` and `no shutdown` |
| Loss only beyond the gateway | Treat it as section 2. Do not reconfigure access ports |
| Clean pings and one application is slow | Stop. That is the application or the server, not a new VLAN plan |

In Packet Tracer a forced 10/half port may not produce CRC counters. If the counters stay at zero, write that. Do not invent error numbers.

### Ticket notes for a slow network

Write who is affected, the ping loss and the round trip to the gateway, the ping to `1.1.1.1`, and the duplex line from `show interfaces`. Attach the diagnostic script report if you ran it. Verification is the same 20 pings after the change.

## 6. VPN will not connect

The home PC cannot bring the tunnel up, or the tunnel is up and the office still does not answer. Those are different faults. The lab user is `vpnuser01`. The tunnel network is `10.200.0.0/24`. The server is UDP 1194 on the pfSense WAN.

### Checks for the VPN

**1. Can the client reach the firewall WAN at all?**

From the home PC, ping the WAN address you configured: `172.16.1.2` on the `lab-isp` network, or the forwarded address if you used NAT. If this ping fails, the VPN is not the problem yet. Fix the WAN mode, the cable, or the VirtualBox network. Remember that `lab-isp` has no internet. A failed ping to `1.1.1.1` from that home PC is expected and does not mean the VPN is down.

**2. Is UDP 1194 allowed, and is the client aimed at it?**

On pfSense, Firewall, Rules, WAN: one pass, UDP, port 1194, destination the WAN address. The OpenVPN service should be enabled on Status, OpenVPN.

On the client, the remote host is `172.16.1.2` or `127.0.0.1`, port 1194, UDP. A client aimed at port 1195 or at TCP will sit there and time out. The firewall log will not show a successful OpenVPN line.

**3. Read the client error. Do not keep retyping the password.**

| Client message | What you check |
| --- | --- |
| Timeout, or TLS handshake failed | WAN reachability and UDP 1194. Not the password |
| AUTH_FAILED | The username `vpnuser01` exists, the password matches, and the user has a certificate if the server is in remote-access mode with certificates. Reset it on the firewall if you must. Do not write the password in the ticket |
| Certificate verify failed | The client profile is the one you exported for this firewall, and the clock on both sides is roughly right |

**4. If the client says connected, stop treating it as "VPN is down."**

On the client:

```text
ipconfig /all
route print -4
```

```text
ip -4 addr
ip route
```

You want an address in `10.200.0.0/24` and a route to `10.10.10.0/24` (stage B) or to the server and printer subnets (stage C). Then ping `10.10.10.1`.

pfSense Status, OpenVPN, should list the common name, the virtual address, and the real address of the home PC.

| Connected, but ping fails | What you check |
| --- | --- |
| No office route on the client | The OpenVPN local-network box does not include that subnet, or the client did not pick it up. Disconnect, fix the server, export again or reconnect |
| Route is present, ping fails | The OpenVPN firewall rules. A pass-any left above a reject, or no pass to net_staff. Also the stage C static route and the fact that R1 is up |
| Ping of the gateway works, a name does not | DNS pushed to the client. Stage B is `10.10.10.1`. Stage C is `10.10.30.10`. Section 3 from the client |
| One PC answers and another does not | That PC's firewall is dropping ping. Do not open the VPN rule to `any` for that |

A tunnel network that overlaps the home LAN will also fail in a way that looks like "connected, cannot pass traffic." The lab home PC is `172.16.1.10` so it does not overlap `10.200.0.0/24` or `10.10.10.0/24`. If you test from a PC that already has `10.10.10.x`, change the test PC. Do not renumber the office to suit one home LAN.

### Likely fix for the VPN

Restore the one item the checks named: the WAN rule, the remote port, the user certificate, the local network list, or the OpenVPN pass rule. Delete a wizard "pass all" rule if it sits above your rejects. Then reconnect and ping `10.10.10.1`.

### Ticket notes for the VPN

Write the WAN mode, the remote host and port the client used, the client error or "connected," and whether an office route was present. Paste the OpenVPN status row. Do not paste the password or the certificate. Verification is a ping from the client to `10.10.10.1` after a fresh connect.

## 7. Printer is unreachable

Someone cannot print. First find out whether they cannot reach the printer at all, or the path is fine and the print job is the problem.

### Checks for a printer

**1. Ping the printer by IP, then by name.**

From a staff PC:

```text
ping -n 4 10.10.40.10
nslookup printer01.contoso.local 10.10.30.10
```

| Result | Next step |
| --- | --- |
| Name fails, IP works | Section 3. The printer is up |
| IP fails from staff, and the staff PC can ping `10.10.10.1` | This section, checks 2 and 3 |
| IP fails and the staff PC cannot ping its own gateway | Section 1 or 2. The printer is not the first fault |
| A guest cannot print | That can be the design. Guests are not allowed to `10.10.40.0/24`. Confirm with the ACL counter before you "fix" it by opening the guest list |

**2. VLAN, MAC, and address of the printer.**

```text
show vlan brief
show mac address-table interface FastEthernet0/12
show ip dhcp binding
show ip arp 10.10.40.10
```

You want FastEthernet0/12 in VLAN 40, the printer MAC in VLAN 40, and `10.10.40.10` in the ARP table on the printers subinterface. A printer that got a staff address because the port was moved to VLAN 10 will not answer at `10.10.40.10`.

**3. If ping works and the job does not, test the print port.**

Windows:

```text
Test-NetConnection -ComputerName 10.10.40.10 -Port 9100
```

Linux, if `nc` is installed:

```text
nc -vz 10.10.40.10 9100
```

Port 9100 is RAW printing. 515 is LPR. 631 is IPP. A closed port with a working ping means the path is fine and the printer service or the driver is the fault. Say that in the ticket and stop reconfiguring VLANs.

The printer ACL allows staff and servers only. A printer that cannot reach the internet is the lab rule, not a fault, unless you have decided to open it and written that down.

### Likely fix for a printer

Move the port back to VLAN 40, set the static address or fix the reservation MAC, or correct the A record if the name points at the wrong address. If ping and port 9100 both work, leave the network alone and look at the printer queue and the driver.

### Ticket notes for a printer

Write the ping by IP, the nslookup, the VLAN of the printer port, and, if you got that far, the port 9100 test. Verification from the user's PC is a ping of `10.10.40.10` and a one-page test print. Say which of those you actually did.

## 8. One VLAN cannot reach another

Staff cannot reach servers, or a user on the "wrong" network cannot reach anything internal. Both sides must be checked. Same-VLAN traffic does not use the router. If two staff PCs can ping each other and neither can ping `10.10.30.1`, the switch access ports are fine and the fault is the trunk, the router, or an ACL.

### Checks for VLAN to VLAN

**1. Write down both addresses and both gateways.**

```text
ipconfig /all
```

on the source PC. You want to know the source VLAN before you look at the router. A staff PC that has `10.10.20.x` is in the guest VLAN. That is a port VLAN problem, found with:

```text
show vlan brief
show mac address-table address <mac from the PC>
show running-config interface FastEthernet0/2
```

The MAC in VLAN 20 on FastEthernet0/2 means `switchport access vlan 20` is the cause. Put it back to VLAN 10 and renew. Do not start with the ACL.

**2. From the source PC, ping its own gateway, then the other gateway, then the host.**

Example, user01 trying to reach dns01:

```text
ping -n 4 10.10.10.1
ping -n 4 10.10.30.1
ping -n 4 10.10.30.10
```

| Result | Meaning |
| --- | --- |
| Own gateway fails | Section 1. Not an inter-VLAN problem yet |
| Own gateway works, other gateway fails | The router is not forwarding, the trunk dropped that VLAN, or an ACL denied it |
| Other gateway works, the host fails | Routing works. The host is down, has the wrong mask or gateway, or is dropping ping |

Linux can show the path the PC will use:

```text
ip route get 10.10.30.10
```

You want `via 10.10.10.1`. If it says the destination is on-link and it should not be, the mask on the PC is wrong (too big), and the PC is ARPing for a host that is not on its LAN.

**3. On the router.**

```text
show ip interface brief
show ip route
show interfaces trunk
show access-lists STAFF-IN
show access-lists GUEST-IN
```

You want `GigabitEthernet0/0.10` and `.30` up/up, connected routes for both subnets, and VLAN 30 in the trunk allowed list. Then ping from the router:

```text
ping 10.10.10.51
ping 10.10.30.10
```

If the router can ping both and the PC cannot ping across, the ACL on the way in is the likely deny. `show access-lists` with a climbing match count on a deny line is the proof. If the counters stay at 0 during the test, the packet is not hitting that list. Check the VLAN again.

A guest failing to reach `10.10.30.10` while they can ping `10.10.20.1` is the design, if the GUEST-IN deny is the line that counts. Do not remove that deny to make the test "pass."

**4. The return path.**

A server with the wrong gateway answers ARP on its own subnet and goes nowhere else. dns01 must use `10.10.30.1`. If the router can ping the server and the server's gateway is wrong, you found it without another ACL change.

Windows firewall on the server is the other common return-path miss. If the router pings the server and a staff PC cannot, and the ACL counters do not move, check the server firewall before you open `permit ip any any` any wider than it already is.

### Likely fix for VLAN to VLAN

| What you saw | What you change |
| --- | --- |
| PC is in the wrong VLAN | Fix `switchport access vlan`, then renew DHCP |
| VLAN missing on the trunk | `switchport trunk allowed vlan add <vlan>` and confirm both ends. If `add` is rejected, set `switchport trunk allowed vlan 10,20,30,40,99,999` |
| Subinterface shut or missing encapsulation | `no shutdown`, `encapsulation dot1Q <vlan>`, correct gateway IP |
| ACL deny counter climbs during the test | Only if that deny is a mistake. Guest to servers is not a mistake in this lab. Staff to servers should be allowed by STAFF-IN. If staff is denied, look for an extra deny you added in a lab and remove that line |
| Gateways ping, host does not | Host address, host gateway, host powered on, host firewall |

### Ticket notes for VLAN to VLAN

Draw it in one line: source address, source gateway ping, other gateway ping, host ping. Paste `show interfaces trunk` if the VLAN was missing, or the ACL line with the match count if a deny fired. Verification is the same four pings, with the host ping succeeding for a flow the design allows.

## Command list

Staff PC, Windows:

```text
ipconfig /all
ipconfig /release
ipconfig /renew
ipconfig /flushdns
ping -n 4 10.10.10.1
ping -n 20 10.10.10.1
ping -n 4 1.1.1.1
tracert -d 1.1.1.1
nslookup printer01.contoso.local 10.10.30.10
arp -a
arp -d
route print -4
Get-NetAdapter
Test-NetConnection -ComputerName 10.10.40.10 -Port 9100
```

Staff PC, Linux:

```text
ip -4 addr
ip -4 route
ip route get 10.10.30.10
ip neigh
ping -c 4 -W 2 10.10.10.1
traceroute -n -w 2 -m 10 1.1.1.1
tracepath -n -m 10 1.1.1.1
nslookup printer01.contoso.local 10.10.30.10
```

Switch:

```text
show vlan brief
show interfaces status
show interfaces status err-disabled
show interfaces trunk
show interfaces FastEthernet0/2
show mac address-table
show mac address-table interface FastEthernet0/2
show running-config interface FastEthernet0/2
show spanning-tree vlan 10
show cdp neighbors
show port-security interface FastEthernet0/2
```

Router:

```text
show ip interface brief
show ip route
show ip arp
show ip dhcp binding
show ip dhcp pool
show ip dhcp conflict
show access-lists
show logging
ping 10.10.30.10
```

The read-only script that gathers the PC half of this list is documented in [scripts/README.md](../scripts/README.md).
