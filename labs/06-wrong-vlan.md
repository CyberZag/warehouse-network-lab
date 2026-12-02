Lab, not production.

# Lab 06. Wrong VLAN on a port

Runbook section 8, the address check. One of the five injected faults.

```text
show running-config interface FastEthernet0/2
```

On sw-office:

```text
interface FastEthernet0/2
 switchport access vlan 60
 no switchport voice vlan
```

Renew user01.

The address should come from `10.20.60.0/24`, DNS `1.1.1.1`. Ping of `10.20.60.1` should work. Ping of `10.20.20.11` should fail, and `GUEST-IN` should count the deny. The MAC should be learned in VLAN 60. People report this as "I cannot open the share."

Put the port back to access VLAN 30 and voice VLAN 90. Renew. Ping file01.

## My results

Date (UTC):

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
