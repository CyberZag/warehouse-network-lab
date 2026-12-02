Lab, not production.

# Lab 01. No IP address

Runbook section 1. user01 starts with a working office address.

On sw-office, set the trunk allowed list without VLAN 30. On a port-channel lab, change Port-channel1. On a single-link lab, change GigabitEthernet0/1. Keep both ends the same.

```text
switchport trunk allowed vlan 10,40,50,60,70,80,90,999
```

Release and renew on user01.

The renew should fail. A Windows PC usually lands on `169.254.0.0/16` with no gateway. Packet Tracer sometimes shows `0.0.0.0`. Write what this PC shows. `show interfaces trunk` should not list VLAN 30.

Put the full list back: `10,30,40,50,60,70,80,90,999`. Renew. Gateway `10.20.30.1`, and a ping of that gateway.

## My results

Date (UTC):

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
