Lab, not production.

# Lab 11. DHCP handshake

Do not break a VLAN for this sheet. Capture one lease.

The four messages, when the client has no lease, are Discover (client broadcast), Offer (server or relay), Request (client), Ack (server confirms the options). A renew sometimes starts at Request and has no Discover. If that is what you captured, say so. Do not add a Discover you did not see.

Packet Tracer: Simulation, filter DHCP, `ipconfig /release` and `ipconfig /renew` on an office PC, step until the address is back.

Wireshark, only on this lab: filter `bootp` or `dhcp`, renew, stop. Keep the pcap on your machine. You do not have to commit it.

## My results

Date (UTC):

Tool:

Messages I saw, in order, and who sent each:

Address the PC ended with:
