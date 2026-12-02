Lab, not production.

# Hardening checklist

I tick this against the running lab. The "where" column is the config or the box. The result column stays empty until I have looked. I do not fill it from the config file alone.

| # | Control | Where I check | Result from the lab |
| --- | --- | --- | --- |
| 1 | VLAN 1 shut, native VLAN 999 on every trunk | `show vlan brief`, `show interfaces trunk` | |
| 2 | VLAN 20 is not on access-switch trunks | `show interfaces trunk` on sw-office, sw-floor, sw-dock | |
| 3 | Unused ports shut on VLAN 999 | `show interfaces status` | |
| 4 | SSH only, HTTP server off | `show ip ssh` and `show running-config`. No `ip http server`. | |
| 5 | VTY permits only 10.20.30.10 | `show ip access-lists MGMT-VTY` and a failed SSH from user01 | |
| 6 | Local secret set on the device, not in git | The repo has no secret. The device has one. | |
| 7 | SNMP v2c public is not configured | `show running-config`. No `snmp-server community`. | |
| 8 | NTP is dc01, timezone UTC | `show ntp status`, `show clock` | |
| 9 | Syslog to 10.20.20.12 at informational | `show logging` and a line on log01 | |
| 10 | Port security on PC, printer, and camera ports | `show port-security` | |
| 11 | No port security on AP trunks | `show port-security interface` for the AP port is empty or not enabled | |
| 12 | DHCP snooping on VLANs 30, 40, 50, 60, 70, 80, 90 only | `show ip dhcp snooping` | |
| 13 | Uplinks trusted, access ports not | `show ip dhcp snooping` trust column | |
| 14 | dc01 port trusted on the core | core Gi1/0/8 or the Packet Tracer stand-in | |
| 15 | Option 82 insertion off, unless allow-untrusted is set on the core | `show ip dhcp snooping` | |
| 16 | DAI on the same client VLANs, same trust | `show ip arp inspection` | |
| 17 | BPDU guard on access ports, not on trunks | `show spanning-tree summary` and a trunk has no portfast | |
| 18 | Core is root, root guard on its downlinks | `show spanning-tree root`, `show spanning-tree interface` | |
| 19 | Guest cannot ping file01, and the deny logged | `show access-lists GUEST-IN`, firewall log | |
| 20 | Camera cannot ping 1.1.1.1 | CCTV-IN and the pfSense reject | |
| 21 | Scanner cannot open the internet | SCANNERS-IN has no final permit to any | |
| 22 | pfSense WAN does not pass the web UI | WAN rules | |
| 23 | Block-private is off only because the lab WAN is RFC1918 | WAN interface page | |
| 24 | Outbound NAT includes 10.20.0.0/16 | Outbound NAT, hybrid | |
| 25 | VPN does not advertise 10.20.0.0/16 | OpenVPN server, local networks | |
| 26 | VPN pass-any from the wizard is not present | OpenVPN rules | |
| 27 | DMZ cannot start a session to 10.20.0.0/16 | DMZ rules | |
| 28 | 802.1X still off on the base lab, or limited to a tested port | `show dot1x` all or the spare port only | |
| 29 | Windows firewall on dc01 and file01 allows the lab tests on purpose | ICMP, DNS, SMB. Not "firewall off" as the standard | |
| 30 | log01 is receiving the rejects I just caused | The collector, for one guest test and one err-disable if I have one | |

Follow-ons I do not turn on until the row above is already true: `login block-for` on VTY, DAI validate (`src-mac`, `dst-mac`, `ip`), storm-control on access ports, and 802.1X on more than the spare port. Storm-control at a low broadcast level will drop DHCP if I guess. I pick the level only after I have seen a normal broadcast rate on that port.
