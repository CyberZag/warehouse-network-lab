Lab, not production.

# Lab 08. VPN will not connect

Runbook section 6. Do this only after one successful connection. Breaking a VPN that has never worked does not teach the difference.

Write down the WAN mode and the remote host and port. Do not copy the password or the client profile into this sheet.

Pick one.

A. Set the client remote port to 1195. Leave the firewall rule on 1194.

B. Disable the WAN pass for UDP 1194. Leave the client on 1194.

The client should time out or fail the TLS handshake. It should not say the password was wrong. Ping of the firewall WAN address should still work.

Put the port or the rule back. Connect. Ping `10.20.20.10` from the client.

## My results

Date (UTC):

Which break, A or B:

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
