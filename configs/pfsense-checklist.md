Lab, not production. Fictional addresses. No passwords in this file.

# pfSense checklist (fw01)

pfSense CE is the edge firewall, the VPN, and the DMZ. It is not the default gateway for the VLANs. Those gateways are on `core01`. The design and the reason for each rule are in [../design/network-design.md](../design/network-design.md) and [../design/security.md](../design/security.md).

Menu names match pfSense CE 2.7. If a menu moved, use the search box and write the version you are actually running in the README tools list.

## Interfaces

| Adapter | Name | Address | Notes |
| --- | --- | --- | --- |
| 1 | WAN | DHCP on VirtualBox NAT, or static 172.16.1.2/24 on internal network `lab-isp` | Uncheck **Block private networks**. Both of those WAN addresses are RFC1918. With the box checked, the firewall drops its own gateway. |
| 2 | LAN | 10.20.1.1/30 | Transit to core01 `10.20.1.2`. Not a user LAN. |
| 3 | OPT1, renamed DMZ | 10.20.100.1/24 | `portal01` at 10.20.100.10 if that VM exists. |

Match NIC to MAC in the console. Do not assume em0 is the WAN without looking.

Before the core is cabled, a single test VM can sit on the LAN side. Do not also turn on the core's VLAN 30 gateway while this firewall still owns `10.20.30.1`. One gateway per subnet. The standard build is the transit address above, with DHCP off. Windows on `dc01` is the only DHCP server.

Console menu option 2 sets the LAN address. Use the console for that change. Changing it in the web UI from a VM that is about to lose its route locks you out of the page.

The installer prints a starting username and password. Change the password in the first-run wizard. Do not copy either password into git.

Wizard: hostname `fw01`, domain `corp.contoso.local`, upstream DNS `1.1.1.1` and `9.9.9.9`. Uncheck the option that lets WAN DHCP overwrite those DNS servers. Timezone UTC, so the log lines match the switches.

## Routing and NAT

- System, Routing, Static Routes: `10.20.0.0/16` via `10.20.1.2` on LAN.
- Firewall, NAT, Outbound: Hybrid. Add a rule, interface WAN, source `10.20.0.0/16`, translation the WAN address.
- Automatic outbound NAT only covers `10.20.1.0/30`. Without the manual rule, a PC can ping `10.20.1.1` and still have no internet.
- Do not NAT between VLANs. The core routes those.

## Aliases

| Name | Value |
| --- | --- |
| net_mgmt | 10.20.10.0/24 |
| net_servers | 10.20.20.0/24 |
| net_office | 10.20.30.0/24 |
| net_scanners | 10.20.40.0/24 |
| net_wifi | 10.20.50.0/24 |
| net_guest | 10.20.60.0/24 |
| net_cctv | 10.20.70.0/24 |
| net_printers | 10.20.80.0/24 |
| net_voip | 10.20.90.0/24 |
| net_dmz | 10.20.100.0/24 |
| net_site | 10.20.0.0/16 |
| net_vpn | 10.200.0.0/24 |
| host_admin01 | 10.20.30.10 |
| host_portal | 10.20.100.10 |

## Rules on LAN (the transit interface)

Keep the anti-lockout rule. First match wins. Tick **Log** on the rejects. Do not log the passes.

One list, top to bottom. The guest pass is under the guest rejects and above the final reject. If it sits at the bottom, it never runs.

| Order | Action | Source | Destination | Why |
| --- | --- | --- | --- | --- |
| 1 | Reject, log | net_guest | 10.0.0.0/8 | Guest has no internal 10/8 path. |
| 2 | Reject, log | net_guest | 172.16.0.0/12 | Same for the lab ISP range and other 172.16 space. |
| 3 | Reject, log | net_guest | 192.168.0.0/16 | Same for 192.168. |
| 4 | Pass | net_guest | any | Internet only, because the three rejects already matched internal destinations. |
| 5 | Reject, log | net_scanners | any | Scanners do not egress. |
| 6 | Reject, log | net_cctv | any | Cameras do not egress. |
| 7 | Reject, log | net_printers | any | Printers do not egress. |
| 8 | Reject, log | net_voip | any | Phones do not egress in this lab. |
| 9 | Reject, log | any | net_mgmt | Switches are not reached through the firewall. SSH to them stays on the core, from admin01. |
| 10 | Pass | net_office | any | Staff internet. |
| 11 | Pass | net_wifi | any | Corporate Wi-Fi internet. |
| 12 | Pass | net_servers | any | Updates and external DNS. |
| 13 | Reject, log | any | any | Anything I did not name. |

## Rules on DMZ

| Order | Action | Source | Destination | Why |
| --- | --- | --- | --- | --- |
| 1 | Reject | net_dmz | net_site | The portal does not open sessions to the warehouse. |
| 2 | Reject | net_dmz | net_mgmt | And not to the switches. |
| 3 | Pass | net_dmz | any | Outbound only, for the lab host. |

No inbound WAN rule to `host_portal` in the base build. Add TCP 443 to `host_portal` only when that VM exists, and write the change down.

## WAN

- Leave the default deny.
- Block private networks: **off** for this lab, as noted above.
- Block bogons: leave on. If the WAN DHCP lease fails and nothing else explains it, record what you saw and test with bogons off. Do not turn it off in advance.
- The OpenVPN wizard adds UDP 1194 to the WAN address. Confirm it is UDP, not TCP. Do not add a pass for the web UI.

## Remote access VPN

Wizard, local user access.

| Setting | Value |
| --- | --- |
| WAN protocol | UDP 1194 |
| Tunnel network | 10.200.0.0/24 |
| Redirect gateway | Off. Split tunnel. |
| Local networks | 10.20.20.0/24, 10.20.30.0/24, 10.20.80.0/24 |
| DNS pushed to the client | 10.20.20.10 |
| Wizard pass-any from the tunnel | Unchecked |

If the wizard takes one local network, add the other two on the server after the wizard. Check the client routing table. Do not advertise `10.20.0.0/16`. That would include guest, cameras, scanners, and management.

OpenVPN tab, top to bottom:

| Order | Action | Source | Destination |
| --- | --- | --- | --- |
| 1 | Reject, log | net_vpn | net_guest |
| 2 | Reject, log | net_vpn | net_cctv |
| 3 | Reject, log | net_vpn | net_scanners |
| 4 | Reject, log | net_vpn | net_mgmt |
| 5 | Pass | net_vpn | net_servers |
| 6 | Pass | net_vpn | net_office |
| 7 | Pass | net_vpn | net_printers |

User `vpnuser01` on the firewall, password set on the box, certificate created there. Export with `openvpn-client-export` if the package is installed. The file matches `*.ovpn` in `.gitignore`. Do not commit it.

| How the client reaches the WAN | Remote host |
| --- | --- |
| Home VM on internal network `lab-isp` | 172.16.1.2 UDP 1194 |
| VirtualBox NAT and a host forward of UDP 1194 | 127.0.0.1 UDP 1194 |

`lab-isp` has no internet. A failed ping from the home VM to `1.1.1.1` is expected in that mode. Ping of `172.16.1.2` is the test that matters before you touch the VPN.

A connected client has an address in `10.200.0.0/24` and a route to the three local networks. It can ping `10.20.20.10`. It cannot ping `10.20.60.1`.

## Syslog

Status, System Logs, Settings. Send firewall events to `10.20.20.12` UDP 514. The static route covers that address. Do not log every pass or the collector fills up. The reject rules are the ones with the log box ticked.

## DNS

The resolver on pfSense is optional in this design. Clients use `dc01`. If you enable the resolver for the firewall's own lookups, do not bind it to the DMZ, and do not hand it out in DHCP. DHCP is on the DC.

A domain override for `corp.contoso.local` to `10.20.20.10` is useful if the firewall itself must resolve lab names. Add it only after a lookup against the DC already works from a staff PC.
