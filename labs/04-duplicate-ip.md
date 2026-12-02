Lab, not production.

# Lab 04. Duplicate IP

Runbook section 4. One of the five injected faults.

user01 is using `10.20.30.51`. On a spare PC on Fa0/3, set that same address, mask `255.255.255.0`, gateway `10.20.30.1`, and leave user01 on.

Look for a conflict on the PCs, and look at `arp -a` and `show ip arp 10.20.30.51`. `show mac address-table` should show two different MACs on Fa0/2 and Fa0/3. If a table stays empty, write that.

Set the spare PC back to DHCP. Ping `10.20.30.51` from the spare PC and confirm one MAC.

## My results

Date (UTC):

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
