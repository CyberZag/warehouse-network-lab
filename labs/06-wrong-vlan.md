Lab, not production.

# Lab 06. Wrong VLAN on a port

Tool: Packet Tracer or GNS3. user01 is on FastEthernet0/2 in VLAN 10 and can ping 10.10.30.10.

Runbook: [One VLAN cannot reach another](../runbook/troubleshooting.md#8-one-vlan-cannot-reach-another), check 1.

This is one of the five faults to document: wrong VLAN on a port.

## Save first

```text
show running-config interface FastEthernet0/2
write memory
```

## Break it

On SW1:

```text
configure terminal
interface FastEthernet0/2
 switchport access vlan 20
 end
```

On user01, release and renew, then `ipconfig /all`.

## What you should see

user01 should get an address in 10.10.20.0/24, gateway 10.10.20.1, DNS 1.1.1.1. Ping of 10.10.20.1 should work. Ping of 10.10.30.10 should fail, because guest traffic is denied. `show vlan brief` should list Fa0/2 under VLAN 20. `show mac address-table` should show the PC's MAC in VLAN 20, not VLAN 10.

The user will often say "I can't reach the server," not "I am on the wrong VLAN." The address in `ipconfig` is what tells you which of those you have.

## Fix it

```text
configure terminal
interface FastEthernet0/2
 switchport access vlan 10
 end
write memory
```

Renew. Ping 10.10.30.10. If the address is not 10.10.10.51, the reservation did not match the MAC. Say so in My results. Do not change the story to claim you got .51 if you did not.

## My results

Date I did this:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
