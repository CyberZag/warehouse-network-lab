Lab, not production. Fictional addresses on corp.contoso.local.

# Network troubleshooting runbook

Use this when something in the warehouse lab does not work. The headings are what shows up, not the cause. Start at the first check. Change one thing. If it does not help, put it back before the next change.

Cisco commands are from privileged mode. `enable` gets you there.

A ping proves ICMP got an answer. It does not prove a share, a scanner app, or a VPN. A failed ping does not always prove the path is down: Windows often drops ping and still serves files. If the core can ping a server and a PC cannot, check the Windows firewall before rewriting an ACL.

Write the ticket with [ticket-template.md](ticket-template.md) while you go. Paste the output you got. Do not type a sample and file it as the session.

| Name | Address |
| --- | --- |
| Office gateway | 10.20.30.1 |
| Guest gateway | 10.20.60.1 |
| Scanner gateway | 10.20.40.1 |
| Camera gateway | 10.20.70.1 |
| dc01 | 10.20.20.10 |
| file01 | 10.20.20.11 |
| log01 | 10.20.20.12 |
| nvr01 | 10.20.20.13 |
| printer01 | 10.20.80.10 |
| sw-office | 10.20.10.11 |
| core01 | 10.20.10.1 |
| fw01 transit | 10.20.1.1 |
| Public DNS used by guests | 1.1.1.1 |

On a Cisco ping, `!` is a reply and `.` is a miss. A single `.` and then replies can be the first ARP. A line of dots is a failure. That is how the command prints. It is not a capture from this lab.

## 1. No IP address or a 169.254 address

The PC has no IPv4 address, `0.0.0.0`, or an address in `169.254.0.0/16`. Windows uses that range, mask `255.255.0.0`, when DHCP did not answer. It is not routed.

**Link.** `Get-NetAdapter` on Windows. Status `Up`. `Disconnected` means stop. On the switch, `show interfaces status` and `show interfaces status err-disabled`. `connected` in the right VLAN is what I want. `notconnect` is no cable or no NIC. `disabled` is `shutdown`. `err-disabled` is BPDU guard or, if I set the violation that way, port security. This lab uses `restrict` for port security, which drops the extra MAC and should not err-disable. BPDU guard will.

**VLAN and MAC.** `show vlan brief`, `show mac address-table interface FastEthernet0/2`, `show running-config interface FastEthernet0/2`. user01 belongs in VLAN 30. A MAC learned in VLAN 60 means the port VLAN is wrong. The PC may still get an address. That address will be a guest address, which is section 8, not this one.

**Path to the core.** `show interfaces trunk`. Native 999, VLAN 30 in the allowed list, status trunking. On the core, `Vlan30` is up with `10.20.30.1`. `up/down` on an SVI usually means no port is forwarding in that VLAN.

**A free lease.** On the DC, `Get-DhcpServerv4Scope` and the statistics for `10.20.30.0`. On the switch, `show ip dhcp snooping binding`. If snooping dropped the offer, `show ip dhcp snooping` shows the port as untrusted when it should be the uplink that is trusted, or the access port is rate-limited to nothing. The uplink toward the core is the trusted port. Access ports are not.

**The PC.** `ipconfig /all`. A working office PC shows an address in `10.20.30.0/24`, mask `255.255.255.0`, gateway `10.20.30.1`, DHCP server `10.20.20.10`, DNS `10.20.20.10`. A `169.254` address has an empty gateway. `Media disconnected` means the link check already failed. Linux: `ip -4 addr` and `ip -4 route`. I want `inet` inside `10.20.30.0/24` and `default via 10.20.30.1`.

| What failed | Change |
| --- | --- |
| No link | Cable, NIC, `no shutdown` |
| err-disabled | Remove the loop, then `shutdown` and `no shutdown` |
| Wrong VLAN | `switchport access vlan 30` for a staff port, then renew |
| VLAN missing on the trunk | Add it back to the allowed list: `switchport trunk allowed vlan 10,30,40,50,60,70,80,90,999` |
| Snooping | Trust the uplink, not the PC port. Confirm option 82 insertion is off, as in the config |
| Pool full | Free an exclusion or a stale lease on the DC. Do not delete the scope |
| DAI and a static address | Put the host on DHCP so a binding exists, or it will never ARP |

Renew with `ipconfig /release` and `ipconfig /renew`. Confirm the gateway, not only the address.

## 2. Cannot reach the internet

The PC has a normal office or Wi-Fi address and still cannot browse.

**Gateway.** `ping -n 4 10.20.30.1` (or `ping -c 4 -W 2` on Linux).

| What you see | Usual meaning |
| --- | --- |
| The PC says the destination is unreachable, or Linux says the address is unreachable | ARP failed. VLAN, mask, or the gateway is down |
| Network is unreachable | No route on the PC. Often no gateway |
| Timed out | Something was sent and nothing answered |
| The gateway answers and then says the far host is unreachable | You reached the core. The next hop is the problem |

**Mask and gateway.** Office is `255.255.255.0` and `10.20.30.1`. A wrong gateway in the same subnet still lets the PC ping other office PCs and even ping `.1`, because those are on-link. It will not reach `file01` or the internet.

**Split the path.** Ping `10.20.20.11`, then `10.20.1.1`, then `1.1.1.1`.

| Result | Where to work |
| --- | --- |
| Gateway works, file01 works, 1.1.1.1 fails | Past the core. Default route, NAT, or the WAN has no upstream. Packet Tracer with no firewall fails here on purpose |
| Gateway works, file01 fails | Section 8 |
| 1.1.1.1 works and names do not | Section 3 |

On the core, `show ip route` should show `S* 0.0.0.0/0` via `10.20.1.1` when Gi1/0/1 is up. `ping 1.1.1.1` from the core, then from pfSense with the source set to WAN. If the firewall cannot ping out, the PCs will not. Check block-private on the WAN. It must be off for a RFC1918 lab WAN.

`tracert -d 1.1.1.1` or `traceroute -n -w 2 -m 10 1.1.1.1`. Hop 1 should be the PC's gateway. The scripts in [../scripts/](../scripts/) collect the PC half of this. They do not log into the core.

## 3. DNS is not resolving

Ping of an IP works. Names do not. Or `nslookup` fails on its own.

Force the server so a wrong NIC setting cannot hide:

```text
nslookup file01.corp.contoso.local 10.20.20.10
nslookup example.com 10.20.20.10
```

A timeout means no answer. A name-error means the server answered and does not have the record. Those are different repairs. Adding a cable does not create a record. Creating a record does not fix a timeout.

`ipconfig /all` should show `10.20.20.10` for office, scanners, Wi-Fi, and printers. Guest should show `1.1.1.1` or `1.0.0.1` and should not show the DC. If the office PC shows some other DNS server, the scope option is wrong. Scope options on a reservation are separate from the scope. Check both.

If the forced lookup times out, ping `10.20.20.10`. If that ping fails, this is section 8. If the ping works, the DNS service is the problem, or the path to UDP/TCP 53 is filtered. Scanners are allowed DNS. Cameras are not given a DNS server on purpose.

`ipconfig /flushdns` only after the server is right.

## 4. Duplicate IP address

A conflict pop-up, or ARP that will not stay on one MAC.

`ipconfig /all` for the address and the MAC. Then `arp -a` or `ip neigh`. On the core, `show ip arp` for that address and `show mac address-table address` for each MAC you see. On the DC, the lease list for that scope. Two MACs for one IP, or the ARP entry flipping when you ping and look again, is the fault. One MAC on two switch ports that keeps moving is a loop or a device that moved.

Find the ports and clear the extra static address. The spare PC goes back to DHCP. `clear ip dhcp snooping binding` on a switch is a last resort in the lab and only after you have written the table down. I do not clear the DC lease database to "fix" one conflict.

## 5. The network is slow

One user or everyone. One port points at that cable. One VLAN points at that gateway or that uplink. Every VLAN points at the firewall or the WAN.

`ping -n 20` to the gateway. On this LAN I expect a few milliseconds and no loss. I do not publish a number from a session I have not run. Loss, or a long delay to the local gateway, is local. A clean gateway and a poor ping to `1.1.1.1` is not a reason to rebuild access ports.

`show interfaces FastEthernet0/2` and `show interfaces status`. I want the speed and duplex to match the PC, usually a negotiated full duplex. Half duplex on one side and full on the other shows up as late collisions, CRC, and runts when the counters actually climb. If the lab image renegotiates and the counters stay at zero, that is the result. I do not type error counts I did not see.

If everyone is slow: `show interfaces` on the uplink, `show processes cpu`, `show spanning-tree vlan 30`. A port stuck blocking, or err-disabled by BPDU guard, is the first place I look for a loop.

## 6. VPN will not connect

The tunnel is down, or the tunnel is up and the warehouse does not answer. Those are different.

Ping the WAN address the client is aimed at (`172.16.1.2` or the forwarded address). If that fails, fix the path before the VPN. On `lab-isp`, a failed ping to `1.1.1.1` is normal.

WAN rule: UDP 1194 to the WAN address. The client remote port is 1194 UDP. A timeout or a TLS handshake failure is this step, not the password. `AUTH_FAILED` is the user `vpnuser01` or the certificate. I do not keep retyping a password, and I do not put it in the ticket.

When the client says connected: `ipconfig /all` and `route print -4`, or `ip route`. I want an address in `10.200.0.0/24` and routes to `10.20.20.0/24`, `10.20.30.0/24`, and `10.20.80.0/24`. Then ping `10.20.20.10`. pfSense Status, OpenVPN, should list the client.

No office route means the local-network list on the server. A route and a failed ping means the OpenVPN rules, or the core, or the server firewall. A pass-any left above the rejects hides the rejects. Do not add another pass-any to make the test pass.

The home PC in this lab is `172.16.1.10`. It does not overlap `10.200.0.0/24` or `10.20.0.0/16`. A test PC that already has `10.20.30.x` will fight the office route.

## 7. Printer or label printer

Ping the printer by IP, then look up the name against `10.20.20.10`.

| Result | Next |
| --- | --- |
| Name fails, IP works | Section 3 |
| IP fails and the PC can ping its own gateway | VLAN, port, reservation, DAI binding |
| The PC cannot ping its own gateway | Section 1 or 2 |
| A guest cannot print | That is the design. Confirm the guest deny before opening it |

`printer01` is VLAN 80 on sw-office Fa0/7, address `10.20.80.10`. Label printers are `10.20.80.20` and `10.20.80.21`. `show vlan brief` and `show mac address-table interface` should agree. A printer that landed in VLAN 30 with a VLAN 80 address will not answer.

If ping works, test TCP 9100: `Test-NetConnection -ComputerName 10.20.80.10 -Port 9100` or `nc -vz 10.20.80.10 9100`. A closed port with a working ping is the printer service or the driver. Stop moving VLANs.

Scanners may use 9100 to a label printer. They may not use the office printer VLAN for anything else. The ACL is that narrow on purpose.

## 8. One VLAN cannot reach another

Write down both addresses. If the source PC is in `10.20.60.0/24` and the user thinks they are staff, the port or the SSID is wrong. `show mac address-table address` and the interface config come before the ACL.

From the source, ping its own gateway, then the other gateway, then the host. Example, user01 to file01: `10.20.30.1`, then `10.20.20.1`, then `10.20.20.11`.

| Result | Meaning |
| --- | --- |
| Own gateway fails | Section 1 |
| Own gateway works, other gateway fails | SVI, trunk, or an ACL |
| Other gateway works, host fails | The host, its firewall, or its gateway |

Linux: `ip route get 10.20.20.11` should be `via 10.20.30.1`. If the PC thinks the server is on-link, the mask is too big.

On the core: `show ip interface brief`, `show ip route`, `show interfaces trunk`, `show access-lists OFFICE-IN`. Ping both hosts from the core. If the core can ping both and the PC cannot, the inbound ACL on the source VLAN is the place to look. A climbing deny counter during the test is the proof. A counter that stays at zero means the packet is not hitting that list.

A guest failing to reach `file01` while they can ping `10.20.60.1` is the design, if `GUEST-IN` is the list that counts. I do not remove that deny to make the test "pass."

`file01` must use gateway `10.20.20.1`. A server with a wrong gateway answers on its own subnet and goes nowhere else.

## 9. Scanner cannot reach the warehouse app

The app in this lab is `https://10.20.20.11/` (name `file01` only if the scanner is allowed DNS, which it is).

Ping `10.20.40.1` from the handheld or from a wired dock on VLAN 40. Then ping `10.20.20.11`. A ping to file01 may fail even when HTTPS works, if the server firewall drops ICMP and the ACL still permits TCP 443. Test 443.

The scanner SSID is `WH-SCAN`, VLAN 40. If the handheld got a `10.20.50.x` or `10.20.60.x` address, it is on the wrong SSID. Corporate Wi-Fi is not allowed to pretend to be a scanner, and guest is not allowed onto file01.

`SCANNERS-IN` permits DNS to the DC, TCP 443 to file01, and TCP 9100 to the printer subnet. A ping to `10.20.30.51` should fail. That is not a fault.

If the handheld has no address, section 1, on VLAN 40, and check the AP trunk allows 40.

## 10. Camera down, or a camera can reach the internet

A camera should ping `10.20.70.1` and `10.20.20.13`, and should not ping `1.1.1.1`.

If it cannot ping the gateway, check VLAN 70, the port, PoE (`show power inline` on a PoE image), and the DHCP binding. DAI drops a camera that was given a static address and never leased.

If it can ping the NVR and can also ping `1.1.1.1`, the isolation is broken. `show access-lists CCTV-IN` should end in `deny ip any any`. On pfSense the camera subnet should be rejected, not passed. Fix the list that is actually permitting it. Do not "fix" a working isolation because a camera vendor app wants the cloud. That would be a change record, not a troubleshooting win.

## 11. Phone has no service

The phone is the voice VLAN on the same port as the PC. `show interfaces switchport` for that port should show access VLAN 30 and voice VLAN 90. The phone should have an address in `10.20.90.0/24`, gateway `10.20.90.1`.

`pbx01` is optional. If that VM is shut, the phone can still get an address and still cannot register. That is a missing PBX, not a broken VLAN. Option 150 on the voice scope is `10.20.20.14` only when the PBX exists.

The phone ACL does not permit the internet. A phone that cannot reach a cloud PBX is the lab rule.

Port security max 3 covers the phone, the PC, and one spare. A fourth MAC is dropped. `show port-security interface` shows the sticky MACs.

## 12. Cannot SSH to a switch

From `user01`, failure is the design. From `admin01` at `10.20.30.10`, SSH to `10.20.10.11` or `10.20.10.1` should reach a prompt after the local user exists.

If admin01 fails: confirm the source address is `10.20.30.10` and not a random DHCP address. `show ip access-lists MGMT-VTY` and `MGMT-IN`. The core's own SSH is on `10.20.10.1`, and `OFFICE-IN` permits that host into `10.20.10.0/24` before the management deny.

`login local` with no local user fails closed. Create the user from the console. If `aaa new-model` was pasted from the optional file and RADIUS is dead, use the console. That file is not part of the base build for this reason.

## Command list

Windows, on the PC that has the problem:

```text
ipconfig /all
ipconfig /release
ipconfig /renew
ipconfig /flushdns
ping -n 4 10.20.30.1
ping -n 20 10.20.30.1
ping -n 4 1.1.1.1
tracert -d 1.1.1.1
nslookup file01.corp.contoso.local 10.20.20.10
arp -a
route print -4
Get-NetAdapter
Test-NetConnection -ComputerName 10.20.80.10 -Port 9100
```

Linux:

```text
ip -4 addr
ip -4 route
ip route get 10.20.20.11
ip neigh
ping -c 4 -W 2 10.20.30.1
traceroute -n -w 2 -m 10 1.1.1.1
nslookup file01.corp.contoso.local 10.20.20.10
```

Switch:

```text
show vlan brief
show interfaces status
show interfaces status err-disabled
show interfaces trunk
show etherchannel summary
show mac address-table
show port-security
show ip dhcp snooping
show ip dhcp snooping binding
show ip arp inspection
show logging
```

Core:

```text
show ip interface brief
show ip route
show ip arp
show access-lists
show ip dhcp snooping
ping 10.20.20.11
```
