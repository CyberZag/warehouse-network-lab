Lab, not production. Fictional site. Fictional addresses. No passwords.

# Warehouse network design

This is the lab network for a small distribution warehouse: an office, a warehouse floor, loading docks, and a server and IT room. The domain is `corp.contoso.local`. Nothing here is a customer network.

The addressing, VLANs, and rules below are the standard I build to. Command output from a session goes in [verification.md](verification.md). I do not keep made-up command output in this file.

## Areas

| Area | What sits there | How it connects |
| --- | --- | --- |
| Server and IT room | pfSense (`fw01`), core switch (`core01`), domain controller, file server, log collector, NVR, optional PBX | Servers are access ports on the core. The firewall is the only path off the site. |
| Office | Staff PCs, phones, one office printer, one AP, one camera | Access switch `sw-office` |
| Warehouse floor | Handheld scanners on Wi-Fi, two label printers, cameras, two APs, a few wired scanner docks | Access switch `sw-floor` |
| Loading docks | Two dock PCs, phones, one label printer, cameras, one AP | Access switch `sw-dock` |

Scanners are a VLAN, not "whatever the floor switch is." Dock PCs are staff machines, so they use the office VLAN. Cameras stay on the camera VLAN in every area.

## Topology

```mermaid
flowchart TB
  isp["Lab ISP 172.16.1.1"]
  fw["fw01 pfSense"]
  dmz["DMZ portal 10.20.100.10"]
  vpn["VPN clients 10.200.0.0/24"]
  core["core01 Layer 3"]
  servers["Servers VLAN 20"]
  swo["sw-office"]
  swf["sw-floor"]
  swd["sw-dock"]

  isp --- fw
  fw --- dmz
  fw --- vpn
  fw --- core
  core --- servers
  core --- swo
  core --- swf
  core --- swd
```

The picture and the draw.io source are [topology.svg](topology.svg) and [topology.drawio](topology.drawio). The legend is [../templates/diagram-legend.md](../templates/diagram-legend.md).

| Link | Ends | Addresses or VLANs |
| --- | --- | --- |
| Lab ISP | ISP to fw01 WAN | 172.16.1.1 and 172.16.1.2/24 |
| Transit | fw01 LAN to core01 Gi1/0/1 | 10.20.1.1 and 10.20.1.2, mask /30 |
| DMZ | fw01 OPT1 | 10.20.100.1/24, not on the core |
| Office uplinks | core Po1 to sw-office Po1 | Trunk. Two links, LACP |
| Floor uplinks | core Po2 to sw-floor Po1 | Trunk. Two links, LACP |
| Dock uplinks | core Po3 to sw-dock Po1 | Trunk. Two links, LACP |

A /30 has two usable addresses. `10.20.1.0` is the network, `10.20.1.3` is the broadcast, the mask is `255.255.255.252`. One address is the firewall. The other is the core. That is the whole transit link.

Trunks allow VLANs 10, 30, 40, 50, 60, 70, 80, 90, and 999. They do not allow VLAN 20. Servers are plugged into the core, so a floor switch cannot put a port in the server VLAN. VLAN 100 is not on the switches at all. The DMZ hangs off pfSense.

Native VLAN on every trunk is 999, and 999 has no gateway. Unused access ports are shut and parked on 999.

## Where routing happens

`core01` routes between VLANs. Each client subnet's gateway is the core SVI, `10.20.x.1`. pfSense is the default route (`10.20.1.1`) and does not hold the user gateways.

East-west policy is on the core, because that is the device that can see traffic between VLANs. North-south policy is on pfSense: internet, the VPN, and the DMZ. Repeating every core rule on the firewall would mean two places to edit, so pfSense repeats only the isolations I care about if the core ACL is wrong: guest, cameras, and scanners do not get a general internet path. The reason for each rule is in [security.md](security.md).

The core does not NAT. pfSense NATs `10.20.0.0/16` to the WAN address. Automatic NAT on pfSense only covers the transit /30, which is the subnet on its LAN interface, so the warehouse summary route is a manual outbound NAT rule. The firewall also has a static route for `10.20.0.0/16` via `10.20.1.2`.

## IP addressing plan

The third octet matches the VLAN number so a ticket is readable. A /24 is 256 addresses, 254 of them usable. The site does not need smaller subnets. VLAN number and subnet do not have to match. They match here on purpose.

Mask for every VLAN below is `255.255.255.0`. DHCP is served by `dc01` (`10.20.20.10`), not by the core. The core relays with `ip helper-address 10.20.20.10`.

| VLAN | Name | Subnet | Gateway | DHCP range | Reservations and static hosts | Purpose |
| --- | --- | --- | --- | --- | --- | --- |
| 10 | MGMT | 10.20.10.0/24 | 10.20.10.1 | none | .1 core01, .11 sw-office, .12 sw-floor, .13 sw-dock, .21 ap-office, .22 ap-floor-1, .23 ap-floor-2, .24 ap-dock | Switch, AP, and firewall management |
| 20 | SERVERS | 10.20.20.0/24 | 10.20.20.1 | none | .10 dc01, .11 file01, .12 log01, .13 nvr01, .14 pbx01 | Domain, files, logs, cameras' recorder, phone system |
| 30 | OFFICE | 10.20.30.0/24 | 10.20.30.1 | .50-.200 | .10 admin01, .51 user01, .60 dock01 | Office PCs and dock PCs |
| 40 | SCANNERS | 10.20.40.0/24 | 10.20.40.1 | .50-.200 | .51 scanner01 | Handhelds and wired scanner docks |
| 50 | CORP-WIFI | 10.20.50.0/24 | 10.20.50.1 | .50-.200 | none required | Staff laptops on the corporate SSID |
| 60 | GUEST | 10.20.60.0/24 | 10.20.60.1 | .50-.240 | none | Guest Wi-Fi. Public DNS only |
| 70 | CCTV | 10.20.70.0/24 | 10.20.70.1 | .50-.80 | .10 cam-office, .11 cam-floor-1, .20 cam-dock-1 | Cameras. No internet |
| 80 | PRINTERS | 10.20.80.0/24 | 10.20.80.1 | .50-.80 | .10 printer01, .20 label-floor, .21 label-dock | Office printers and label printers |
| 90 | VOIP | 10.20.90.0/24 | 10.20.90.1 | .50-.150 | none required | Phones |
| 100 | DMZ | 10.20.100.0/24 | 10.20.100.1 on fw01 | none | .10 portal01 | Optional lab host for a vendor-style page |
| transit | TRANSIT | 10.20.1.0/30 | n/a | none | .1 fw01, .2 core01 | Firewall to core only |
| vpn | VPN | 10.200.0.0/24 | fw01 | OpenVPN pool | none | Remote access. Not inside 10.20.0.0/16 |
| lab ISP | WAN | 172.16.1.0/24 | 172.16.1.1 | none | .2 fw01 WAN, .10 home PC | Simulated ISP inside the lab |

`.0` and `.255` are not assigned. `.1` through `.49` on each DHCP VLAN are kept out of the dynamic range so gateways and static gear are not handed out.

Placeholder MACs are locally administered (`02:00:00:00:00:xx`). A real VM or Packet Tracer device will have a different MAC. The reservation uses the MAC the device actually sends. On the Windows DHCP server the client id is the MAC with hyphens. On Cisco the id is `01` plus the MAC. I read the binding and match it. I do not leave both a static address and a DHCP reservation fighting over the same number.

| Host | Placeholder MAC | Address |
| --- | --- | --- |
| admin01 | 02:00:00:00:00:10 | 10.20.30.10 |
| user01 | 02:00:00:00:00:11 | 10.20.30.51 |
| dock01 | 02:00:00:00:00:12 | 10.20.30.60 |
| scanner01 | 02:00:00:00:00:40 | 10.20.40.51 |
| printer01 | 02:00:00:00:00:80 | 10.20.80.10 |
| label-floor | 02:00:00:00:00:81 | 10.20.80.20 |
| label-dock | 02:00:00:00:00:82 | 10.20.80.21 |
| cam-office | 02:00:00:00:00:70 | 10.20.70.10 |
| cam-floor-1 | 02:00:00:00:00:71 | 10.20.70.11 |
| cam-dock-1 | 02:00:00:00:00:72 | 10.20.70.20 |

## Wireless, PoE, and uplinks

Three SSIDs, each mapped to its own VLAN. APs are autonomous in this lab. There is no wireless controller.

| SSID | VLAN | Who | Auth |
| --- | --- | --- | --- |
| WH-SCAN | 40 | Handheld scanners | WPA2-Enterprise against NPS when that lab is on. Until then a lab PSK, not written in git |
| WH-CORP | 50 | Staff laptops | Same as the scanners: Enterprise when NPS is verified |
| WH-GUEST | 60 | Visitors | Lab PSK, client isolation on, public DNS |

AP management is VLAN 10, tagged. The AP trunk native VLAN is 999, and the allowed list is 10, 40, 50, and 60. An AP port is not an access port and it does not get port security. One AP bridge has many MAC addresses.

PoE is for phones, APs, and cameras. Planning allowances, from the standard, not a measured draw in this lab:

| Device | Standard I plan for | Allowance at the port |
| --- | --- | --- |
| Phone, AP, fixed camera | 802.3af | 15.4 W |
| A PTZ camera, if one is added later | 802.3at | 30 W |

`sw-office` PoE ports in this design: six phone ports, one AP, one camera. `sw-floor`: two APs and four cameras. `sw-dock`: two phone ports, one AP, three cameras. I use a PoE switch image for those switches. If `power inline auto` is rejected, that image has no PoE and the port map still stands.

Uplinks and redundancy:

- Each access switch has two links to the core in one LACP port-channel (`mode active` on both ends).
- Rapid PVST. The core priority is 4096 for the VLANs it switches. Root guard is on the core's port-channels so an access switch cannot become root.
- BPDU guard and PortFast are on access ports only. They are not on trunks or AP trunks.
- One link of a channel can be down and the channel stays up on the other link. If the two links are not actually bundled, STP blocks one of them. `show etherchannel summary` is how I tell those apart.
- fw01 is one firewall. A second node would be CARP. This lab does not run CARP.
- core01 is one switch. A second core would be a stack or a first-hop redundancy protocol. This lab does not run a second core.

Packet Tracer's 3560 has two gigabit ports, so it cannot hold three port-channels and a firewall link. The full config is written for GNS3. The [build guide](../build/build-guide.md) has the Packet Tracer port map: one trunk, servers on access ports, extra switches when the ports exist.

## Directory, DHCP, and DNS

`dc01` is a Windows Server domain controller for `corp.contoso.local`. NetBIOS name of the domain is `CORP`. It is also the DNS server and the DHCP server, and it is the lab NTP source.

DNS is AD-integrated. Records I create:

| Name | Address |
| --- | --- |
| dc01.corp.contoso.local | 10.20.20.10 |
| file01.corp.contoso.local | 10.20.20.11 |
| log01.corp.contoso.local | 10.20.20.12 |
| nvr01.corp.contoso.local | 10.20.20.13 |
| pbx01.corp.contoso.local | 10.20.20.14 |
| fw01.corp.contoso.local | 10.20.1.1 |
| core01.corp.contoso.local | 10.20.10.1 |
| printer01.corp.contoso.local | 10.20.80.10 |
| portal01.corp.contoso.local | 10.20.100.10 |

Forwarders on the DC are `1.1.1.1` and `9.9.9.9` for names outside the zone. Guest scopes do not point at the DC. Their DNS servers are `1.1.1.1` and `1.0.0.1`.

DHCP options are set per scope, not as a single server option, so the guest scope cannot inherit `corp.contoso.local`.

| Scope | Option 3 router | Option 6 DNS | Option 15 domain | Other |
| --- | --- | --- | --- | --- |
| 10.20.30.0 office | 10.20.30.1 | 10.20.20.10 | corp.contoso.local | |
| 10.20.40.0 scanners | 10.20.40.1 | 10.20.20.10 | none | |
| 10.20.50.0 corp wifi | 10.20.50.1 | 10.20.20.10 | corp.contoso.local | |
| 10.20.60.0 guest | 10.20.60.1 | 1.1.1.1, 1.0.0.1 | none | |
| 10.20.70.0 cameras | 10.20.70.1 | none | none | |
| 10.20.80.0 printers | 10.20.80.1 | 10.20.20.10 | corp.contoso.local | |
| 10.20.90.0 voice | 10.20.90.1 | 10.20.20.10 | none | option 150: 10.20.20.14 |

The directory is the same forest as [windows-domain-helpdesk-lab](https://github.com/CyberZag/windows-domain-helpdesk-lab). NetBIOS name `CORP`. DNS name `corp.contoso.local`. OUs sit under `OU=Corp`: `OU=Admin` (Tier0, Tier1, Tier2, each with Accounts and Groups), `OU=Service` (`OU=gMSA` and `OU=Users`), `OU=Groups` (`OU=Roles` and `OU=Resources`), and `OU=Sites` (`OU=TOR` and `OU=OTT`, each with Users, Computers, Servers, and Disabled). `dc01` stays in the Domain Controllers container. Its address is `10.20.20.10` on VLAN 20. It is not moved under a site OU.

Daily accounts use the `i.surname` pattern and live in the site user OU. Admin accounts are a second account for the same person, with a tier suffix, under `OU=Admin`: `.t0`, `.t1`, and `.t2`. The daily account is not an admin account. Break-glass accounts use the `bg-` names from that lab. Passwords are set on the server and are not in git.

`admin01`, `user01`, and `dock01` in the port map are computer names on VLAN 30. They are not the AD admin accounts.

Groups follow AGDLP. People go in global role groups. Those groups are members of domain local resource groups. The resource group is what goes on the share or the VPN right. This lab adds:

| Global role | Nested in | Right |
| --- | --- | --- |
| `Role-Office` | `Res-Share-Office-Modify` | Modify on `\\file01\office` |
| `Role-Warehouse` | `Res-Share-Warehouse-Modify` | Modify on `\\file01\warehouse` |
| `Role-VPN` | `Res-VPN-Access` | Who may have a VPN login |

Role groups live in `OU=Roles,OU=Groups,OU=Corp`. Resource groups live in `OU=Resources,OU=Groups,OU=Corp`.

The scanner application identity is the gMSA `gmsa-wms$`, in `OU=gMSA,OU=Service,OU=Corp`. `file01` is allowed to retrieve its password. `gmsa-wms$` is a member of `Role-Warehouse`, so the warehouse share right comes from `Res-Share-Warehouse-Modify`.

Shares on `file01`:

- `\\file01.corp.contoso.local\office` for `Res-Share-Office-Modify`
- `\\file01.corp.contoso.local\warehouse` for `Res-Share-Warehouse-Modify`

The scanner application in this lab is HTTPS on `file01` port 443. I am not running a separate warehouse-management product. The ACL allows scanners to that port and to DNS, and nothing else off their VLAN except label printing on port 9100.

`log01` receives syslog from the switches, the core, the APs, and pfSense. Windows security and system logs are forwarded there too. How I use that as a SIEM path is in [security.md](security.md).

## 802.1X

NPS on `dc01` is optional and it is off in the base configs. `aaa new-model` changes how the switch logs people in. I do not paste it until a spare port authenticates and the console session is still open.

When it is on, NPS is a RADIUS server at `10.20.20.10` UDP 1812 and 1813, and the office and corporate SSIDs use it. Scanners can use it too. Guest Wi-Fi does not. The commands live in [../configs/dot1x-optional.txt](../configs/dot1x-optional.txt). The switch port still has an access VLAN for the fail path I choose after I have seen a successful test, not before.

## Who may talk to whom

Same-VLAN traffic does not pass the core ACL. Two office PCs talk through `sw-office` only. The matrix is for traffic that has to be routed.

`Allow` in the server column for staff means the DC and the file server, not every future address in VLAN 20. The ACL names the hosts.

| From | Mgmt | Servers | Office | Scanners | Corp Wi-Fi | Guest | Cameras | Printers | Voice | DMZ | Internet |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Office | admin01 only | DC and file01; admin01 may reach the rest of the server VLAN | n/a | deny | deny | deny | deny | print ports | deny | portal 443 | allow |
| Corp Wi-Fi | admin01 only | DC and file01 | deny | deny | n/a | deny | deny | print ports | deny | portal 443 | allow |
| Scanners | deny | DNS and file01:443 | deny | n/a | deny | deny | deny | TCP 9100 | deny | deny | deny |
| Guest | deny | deny | deny | deny | deny | n/a | deny | deny | deny | deny | allow |
| Cameras | deny | NVR and NTP | deny | deny | deny | deny | n/a | deny | deny | deny | deny |
| Printers | deny | deny | reply | reply | reply | deny | deny | n/a | deny | deny | deny |
| Voice | deny | PBX and NTP | deny | deny | deny | deny | deny | deny | n/a | deny | deny |
| Servers | deny | n/a | allow | allow | allow | deny | NVR to cameras only | allow | allow | deny | allow |
| Switch mgmt | n/a | syslog, NTP, DNS, RADIUS | reply to admin01 | deny | deny | deny | deny | deny | deny | deny | deny |

The core ACLs are stateless. A printer's reply to an office PC is a new packet on the printer VLAN, so the printer ACL has to permit that direction. pfSense is stateful. A reply to a flow it allowed does not need a second rule. That difference is why the printer list on the core looks wider than the matching firewall rule.

Guest, cameras, and scanners are isolated from the rest of the warehouse. Guest isolation is "internet only." Camera and scanner isolation is "one or two internal hosts, and no internet." Those are different rules and they are both intentional.

Office uses `OFFICE-IN`. Corporate Wi-Fi uses `WIFI-IN`. They may both reach the DC, the file server, and the printers. Wi-Fi may not reach the office subnet or the management subnet. Wired `admin01` is the only staff host that may SSH to the switches. Until NPS is in use, I treat `WH-CORP` as a lab SSID with that ACL, not as proof the Wi-Fi is as trusted as a desk port.

## Config files

| File | Device |
| --- | --- |
| [../configs/core-ios.txt](../configs/core-ios.txt) | core01, Layer 3 |
| [../configs/sw-office-ios.txt](../configs/sw-office-ios.txt) | sw-office |
| [../configs/sw-floor-ios.txt](../configs/sw-floor-ios.txt) | sw-floor |
| [../configs/sw-dock-ios.txt](../configs/sw-dock-ios.txt) | sw-dock |
| [../configs/pfsense-checklist.md](../configs/pfsense-checklist.md) | fw01 |
| [../configs/dot1x-optional.txt](../configs/dot1x-optional.txt) | 802.1X, not part of the base paste |
| [../build/build-guide.md](../build/build-guide.md) | Order of operations for Packet Tracer, GNS3, and the VMs |
