Lab, not production.

# Exercises

Each sheet breaks one thing in a lab you have already built, then points at the runbook. Do them after the matching build works: Packet Tracer or GNS3 for sheets 01 to 07, 09, and 10, and pfSense for sheet 08. Sheet 11 does not break anything. It is the DHCP capture.

Save the working configs before each sheet. On a Cisco device that is `write memory`, and in Packet Tracer use Save as well. If you get lost, reload that copy. Do not start the next sheet on top of a break you have not undone.

My results on every sheet is empty on purpose. Write what you saw. Do not copy the command examples from the runbook into that section. Those examples are not your results.

| Sheet | What you break | Runbook section |
| --- | --- | --- |
| [01](01-no-ip-address.md) | Staff VLAN removed from the trunk | No IP address or a 169.254 address |
| [02](02-wrong-gateway.md) | user01 gateway set to the wrong address | Cannot reach the internet |
| [03](03-dhcp-pool-exhausted.md) | Staff pool left with no free dynamic address | No IP address or a 169.254 address |
| [04](04-duplicate-ip.md) | A second PC set to user01's address | Duplicate IP address |
| [05](05-dns-not-resolving.md) | Staff DNS pointed at an address with no DNS | DNS is not resolving |
| [06](06-wrong-vlan.md) | user01's port moved to the guest VLAN | One VLAN cannot reach another |
| [07](07-slow-network.md) | user01's port forced to 10 Mbps half duplex | The network is slow |
| [08](08-vpn-will-not-connect.md) | OpenVPN port or WAN rule | VPN will not connect |
| [09](09-printer-unreachable.md) | Printer port moved to the staff VLAN | Printer is unreachable |
| [10](10-vlan-cannot-reach-another.md) | Servers VLAN removed from the trunk | One VLAN cannot reach another |
| [11](11-dhcp-handshake.md) | Nothing. Capture Discover, Offer, Request, Ack | No IP address or a 169.254 address |

Sheets 02, 03, 04, 05, and 06 are the five faults from the build plan: wrong gateway, DHCP pool exhausted, duplicate IP, DNS server missing, and wrong VLAN on a port. Sheet 01 is the other way a PC ends up with no address.
