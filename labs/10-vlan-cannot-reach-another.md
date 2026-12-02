Lab, not production.

# Lab 10. Office cannot reach the file server

Runbook section 8. Different cause from lab 06. user01 stays in VLAN 30 and keeps a working gateway.

On core01, insert a deny in front of `OFFICE-IN`. Sequence 1 is before the DHCP permits, which is fine for this test because the PC already has a lease.

```text
ip access-list extended OFFICE-IN
 1 deny ip any host 10.20.20.11 log
```

From user01: ping `10.20.30.1` (works), ping `10.20.20.1` (the server gateway should still work), ping `10.20.20.11` (fails). `show access-lists OFFICE-IN` should show a match on sequence 1. If the counter stays at zero, the packet is not hitting this list. Write that instead of forcing the story.

Remove it:

```text
ip access-list extended OFFICE-IN
 no 1
```

Ping `10.20.20.11` again.

## My results

Date (UTC):

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
