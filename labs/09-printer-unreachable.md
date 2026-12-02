Lab, not production.

# Lab 09. Printer unreachable

Tool: Packet Tracer or GNS3. printer01 is on FastEthernet0/12 at 10.10.40.10, and user01 can ping that address.

Runbook: [Printer is unreachable](../runbook/troubleshooting.md#7-printer-is-unreachable).

## Save first

```text
show running-config interface FastEthernet0/12
write memory
```

## Break it

On SW1, move the printer into the staff VLAN. Leave the printer's address at 10.10.40.10.

```text
configure terminal
interface FastEthernet0/12
 switchport access vlan 10
 end
```

From user01:

```text
ping 10.10.40.10
nslookup printer01.contoso.local 10.10.30.10
```

## What you should see

The name still returns 10.10.40.10 if you did not touch DNS. The ping should fail. The printer is on VLAN 10 with an address that belongs on VLAN 40, so staff send the ping to the router, and the printer is not on that subnet anymore.

`show vlan brief` should show Fa0/12 in VLAN 10. `show mac address-table interface FastEthernet0/12` should show the printer MAC in VLAN 10.

A guest that cannot ping the printer is not this fault. Guest isolation already blocks that. Use a staff PC for the test.

## Fix it

```text
configure terminal
interface FastEthernet0/12
 switchport access vlan 40
 end
write memory
```

Confirm the printer is still 10.10.40.10 with gateway 10.10.40.1. Ping it from user01.

## My results

Date I did this:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
