Lab, not production.

# Exercises

Each sheet breaks one thing, or captures one thing, in the warehouse lab. Save the running configs first (`write memory`, and the Packet Tracer file). If a sheet goes wrong, put the listed undo back before the next sheet.

My results stays empty in git until the session that filled it. Do not copy this README into that section.

| Sheet | What changes | Runbook |
| --- | --- | --- |
| [01](01-no-ip-address.md) | VLAN 30 removed from the office trunk | No IP address |
| [02](02-wrong-gateway.md) | user01 gateway set wrong | No internet |
| [03](03-dhcp-pool-exhausted.md) | Office scope has no free address | No IP address |
| [04](04-duplicate-ip.md) | Second PC set to user01's address | Duplicate IP |
| [05](05-dns-not-resolving.md) | Office DNS pointed at an empty address | DNS |
| [06](06-wrong-vlan.md) | user01 moved to the guest VLAN | VLAN to VLAN |
| [07](07-slow-network.md) | user01's port forced to 10/half | Slow |
| [08](08-vpn-will-not-connect.md) | VPN port or WAN rule | VPN |
| [09](09-printer-unreachable.md) | Printer port moved to VLAN 30 | Printer |
| [10](10-vlan-cannot-reach-another.md) | A deny in front of file01 | VLAN to VLAN |
| [11](11-dhcp-handshake.md) | Nothing broken. Capture DORA | No IP address |
| [12](12-scanner-cannot-reach-app.md) | Scanner on the guest SSID | Scanner |
| [13](13-camera-isolation.md) | Camera ACL opened, then closed | Camera |
| [14](14-rogue-dhcp.md) | A second DHCP server on an access port | No IP address |
| [15](15-ssh-management.md) | SSH from the wrong PC | Cannot SSH |

Sheets 02, 03, 04, 05, and 06 are the five injected faults: wrong gateway, exhausted pool, duplicate IP, missing DNS, wrong VLAN.
