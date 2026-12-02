Lab, not production.

# Diagram legend

Used by [../design/topology.svg](../design/topology.svg) and [../design/topology.drawio](../design/topology.drawio). Color is a hint. The label is the source of truth, so the drawing still works in black and white.

| Mark | Meaning |
| --- | --- |
| Solid line | A link that is in the lab standard (firewall transit, port-channel, or access) |
| Double line | Two physical links in one LACP port-channel |
| Dashed line | VPN, or the DMZ, which is not on the core |
| Grey box | Lab ISP and the edge firewall |
| Blue box | Core and the office switch |
| Amber box | Warehouse floor |
| Green box | Loading docks |
| Purple box | Servers on VLAN 20 |
| Orange box | DMZ on pfSense |
| Red-brown text | Camera VLAN. No internet. |
| The VLAN number in the name | The third octet of the subnet. VLAN 30 is 10.20.30.0/24. |

SSID names on the drawing: `WH-SCAN` VLAN 40, `WH-CORP` VLAN 50, `WH-GUEST` VLAN 60. AP management is VLAN 10 and is not an SSID.
