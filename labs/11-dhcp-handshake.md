Lab, not production.

# Lab 11. DHCP handshake

Tool: Packet Tracer Simulation mode, or Wireshark on a VM in the pfSense lab. Do not break a VLAN for this sheet. You are only watching a normal lease.

Runbook: [No IP address or a 169.254 address](../runbook/troubleshooting.md#1-no-ip-address-or-a-169254-address), so you remember what a missing handshake looks like on the PC. This sheet is the capture of a handshake that works.

## What the four messages are

You are looking for these, in this order. Write what you saw, not this list, in My results.

1. Discover. The PC does not have an address yet. It broadcasts to ask who can offer one.
2. Offer. The server, or the router acting as the server, offers an address and the options (mask, gateway, DNS, lease).
3. Request. The PC broadcasts that it wants the offered address.
4. Ack. The server confirms it. The PC then uses the address.

## Packet Tracer

1. Pick a staff PC that already works on DHCP.
2. Switch to Simulation. Set the event filter to DHCP only.
3. On the PC, `ipconfig /release` and then `ipconfig /renew`.
4. Click Capture / Forward until the PC has an address again, or use Auto Capture and stop it when the address appears.
5. Open the four DHCP envelopes and note the message type, the source, and the destination.

## Wireshark

Use this on the pfSense lab, or in GNS3, on a PC that gets a lease. Do not capture on a network you do not own.

1. Start a capture on the staff NIC.
2. Filter with `bootp` or `dhcp`.
3. Renew the lease (`ipconfig /renew` or a disconnect and reconnect).
4. Stop the capture. You want one Discover, one Offer, one Request, and one Ack for that renewal. A renewal sometimes skips Discover and starts at Request. If that is what you captured, write that. Do not add a Discover you did not see.
5. Keep the pcap on your machine. You do not have to commit it. If you do commit one later, it should contain only this lab lease.

## My results

Date I did this:

Tool I used (Packet Tracer or Wireshark):

The four messages I actually saw, in order, and who sent each:

Anything that did not match the list of four, such as a renewal with no Discover:

The address the PC ended up with:
