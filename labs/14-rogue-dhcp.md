Lab, not production.

# Lab 14. Rogue DHCP

Runbook section 1, the snooping check.

On an unused access port that is not trusted (sw-office Fa0/8, after you `no shutdown` it and put it in VLAN 30), attach a second DHCP server. In Packet Tracer that is a server with a DHCP pool for `10.20.30.0/24` and a wrong gateway such as `10.20.30.250`.

Renew a client on another VLAN 30 port. With snooping on, the client should still get the DC's options, gateway `10.20.30.1`. `show ip dhcp snooping` may count dropped server packets on the rogue port. Write the counters you saw. If the client takes the rogue gateway, snooping is not doing the job. Do not "fix" that by trusting the rogue port.

Remove the rogue server. Shut Fa0/8 and put it back on VLAN 999.

## My results

Date (UTC):

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
