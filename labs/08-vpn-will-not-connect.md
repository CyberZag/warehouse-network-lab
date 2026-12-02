Lab, not production.

# Lab 08. VPN will not connect

Tool: pfSense, after a VPN client has connected once. If you have never had a successful connection, finish the checklist first. Breaking a VPN that has never worked does not teach the difference.

Runbook: [VPN will not connect](../runbook/troubleshooting.md#6-vpn-will-not-connect).

## Save first

Write down the WAN mode (NAT, or internal network `lab-isp`), the remote host and port in the client, and that Status, OpenVPN, showed the client. Do not copy the password or the client profile into this file.

## Break it

Pick one. Undo it before you try the other.

**A. Wrong port on the client.** Change the client remote port from 1194 to 1195. Leave the firewall alone. Try to connect.

**B. WAN rule disabled.** On pfSense, Firewall, Rules, WAN, disable the pass for UDP 1194. Apply. The client stays on port 1194. Try to connect.

## What you should see

The client should sit until it times out, or report a TLS handshake failure. It should not say the password was rejected. Status, OpenVPN, should not show a new connected client. Ping of the WAN IP from the home PC should still work, which is how you know the PC and the firewall can see each other and the fault is the VPN port.

If you used `lab-isp`, a failed ping to 1.1.1.1 is not part of this fault. That network has no internet.

## Fix it

Put the client port back to 1194 UDP, or re-enable the WAN rule and apply. Connect again. Confirm the status row and a ping from the client to 10.10.10.1 (stage B) or to the address you used the first time it worked.

## My results

Date I did this:

Which break I used, A or B:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
