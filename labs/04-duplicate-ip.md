Lab, not production.

# Lab 04. Duplicate IP address

Tool: Packet Tracer or GNS3. user01 is using 10.10.10.51, by reservation or by a static address you set for this exercise. A spare PC is on FastEthernet0/3.

Runbook: [Duplicate IP address](../runbook/troubleshooting.md#4-duplicate-ip-address).

This is one of the five faults to document: duplicate IP.

## Save first

Save the simulator file. Note user01's MAC from `ipconfig /all`.

## Break it

On the spare PC, set the adapter to static:

| Field | Value |
| --- | --- |
| Address | 10.10.10.51 |
| Mask | 255.255.255.0 |
| Gateway | 10.10.10.1 |
| DNS | 10.10.30.10 |

Leave user01 powered on at the same address.

## What you should see

One or both PCs should report an address conflict. `arp -a` on either PC, and `show ip arp 10.10.10.51` on R1, may show one MAC and then the other if you ping and look again. `show mac address-table` should show two different MACs on Fa0/2 and Fa0/3. `show ip dhcp conflict` may show 10.10.10.51. If a command stays empty, write that. An empty conflict table is a result.

## Fix it

Set the spare PC back to DHCP and renew. user01 keeps 10.10.10.51. Ping 10.10.10.51 from the spare PC, then `arp -a`, and confirm a single MAC.

If R1 still lists a conflict and the spare PC cannot get a lease, clear that one address only:

```text
clear ip dhcp conflict 10.10.10.51
```

## My results

Date I did this:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
