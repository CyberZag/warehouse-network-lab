Lab, not production.

# Lab 03. DHCP pool exhausted

Tool: Packet Tracer or GNS3. Put a spare PC on FastEthernet0/3 before you start. user01 should already have a lease.

Runbook: [No IP address or a 169.254 address](../runbook/troubleshooting.md#1-no-ip-address-or-a-169254-address), check 4.

This is one of the five faults to document: DHCP pool exhausted.

## Save first

On R1:

```text
show ip dhcp binding
show ip dhcp pool STAFF
write memory
```

Paste that binding table into My results before you change anything, so you can see what the clear command drops.

## Break it

On R1, exclude the whole dynamic staff range. This adds a new exclusion. It does not delete the original ones.

```text
configure terminal
ip dhcp excluded-address 10.10.10.50 10.10.10.200
end
clear ip dhcp binding *
```

`clear ip dhcp binding *` drops every lease. Lab only.

On the spare PC on FastEthernet0/3, set DHCP and renew. On user01, renew as well.

## What you should see

The spare PC should not get a staff address. user01 may still get 10.10.10.51 if the reservation matches, because a host reservation can be served from an excluded address. That split, one PC served and one refused, is the thing to notice. `show ip dhcp pool STAFF` should show the new exclusion. Write the leased and excluded lines you actually see.

## Fix it

```text
configure terminal
no ip dhcp excluded-address 10.10.10.50 10.10.10.200
end
```

Renew the spare PC. It should get an address from .50 to .200 other than the reserved ones. Confirm with `show ip dhcp binding`.

## My results

Date I did this:

Bindings before I broke it:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
