# Lab configs

Lab, not production. Every address in this folder is a fictional lab address on `contoso.local`. There are no passwords in these files. Set any lab password on the device and do not commit it.

These are example configs to type or paste into Cisco Packet Tracer, GNS3, or the pfSense web page. They are not a backup from a network that has been built.

| File | Use it when |
| --- | --- |
| [switch-ios.txt](switch-ios.txt) | The Layer 2 switch. Access ports, the trunk, and the management address. |
| [router-ios.txt](router-ios.txt) | Router-on-a-stick. VLAN gateways, DHCP pools, and the guest ACL. This is the main Packet Tracer build. |
| [dhcp-helper-ios.txt](dhcp-helper-ios.txt) | Only if DHCP moves off the router onto `dns01`. Do not turn this on while the router pools are still active. |
| [l3-switch-ios.txt](l3-switch-ios.txt) | The other way to route between VLANs: a Layer 3 switch instead of the router. Do not run it at the same time as the router. |
| [pfsense-checklist.md](pfsense-checklist.md) | pfSense in VirtualBox: interfaces, DHCP, DNS, firewall, and the remote-access VPN. |

Packet Tracer and VirtualBox do not share a cable. Build the Cisco part and the pfSense part as two labs that use this same addressing plan. Joining them is a later GNS3 step, described in the design.
