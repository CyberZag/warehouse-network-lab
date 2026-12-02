Lab, not production.

# Lab 02. Wrong gateway

Tool: Packet Tracer or GNS3. user01 starts on DHCP with a working staff address.

Runbook: [Cannot reach the internet](../runbook/troubleshooting.md#2-cannot-reach-the-internet).

This is one of the five faults to document: wrong gateway.

## Save first

Save the simulator file. You will change the PC, not the router.

## Break it

On user01, set the adapter to static:

| Field | Value |
| --- | --- |
| Address | 10.10.10.51 |
| Mask | 255.255.255.0 |
| Gateway | 10.10.10.254 |
| DNS | 10.10.30.10 |

10.10.10.254 is unused. The mask is still correct, so the PC still treats 10.10.10.0/24 as local.

## What you should see

Ping of another staff address, and ping of 10.10.10.1, can still work. They are on the same subnet and do not use the default gateway. Ping of 10.10.30.10 should fail. Ping of 1.1.1.1 should fail. In Packet Tracer with no pfSense, 1.1.1.1 already fails when the gateway is correct, so use 10.10.30.10 as the proof.

## Fix it

Set user01 back to DHCP. Renew. If the reservation MAC matches, the address returns to 10.10.10.51 with gateway 10.10.10.1. If the MAC does not match, you get a different staff address. Either is fine. Write down which one you got, and ping 10.10.30.10.

## My results

Date I did this:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
