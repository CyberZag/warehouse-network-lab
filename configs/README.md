# Lab configs

Lab, not production. Addresses are the warehouse lab on `corp.contoso.local`. There are no passwords in these files. Set any secret on the device and do not commit it.

| File | Device |
| --- | --- |
| [core-ios.txt](core-ios.txt) | core01. Layer 3 gateways, ACLs, DHCP relay, port-channels |
| [sw-office-ios.txt](sw-office-ios.txt) | Office access switch |
| [sw-floor-ios.txt](sw-floor-ios.txt) | Warehouse floor access switch |
| [sw-dock-ios.txt](sw-dock-ios.txt) | Loading dock access switch |
| [pfsense-checklist.md](pfsense-checklist.md) | fw01. Interfaces, NAT, rules, VPN, syslog |
| [dot1x-optional.txt](dot1x-optional.txt) | 802.1X. Not part of the base paste |

Packet Tracer's 3560 does not have enough gigabit ports for the full core. The build guide has the name mapping and the single-link fallback.
