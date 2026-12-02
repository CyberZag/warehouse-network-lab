Lab, not production.

# Lab 02. Wrong gateway

Runbook section 2. One of the five injected faults.

On user01 set a static address `10.20.30.51/24`, DNS `10.20.20.10`, gateway `10.20.30.254`. That gateway is unused. The mask is still correct, so `10.20.30.0/24` is on-link.

Ping of `10.20.30.1` can still work. Ping of `10.20.20.11` should fail. Use that as the proof. A ping of `1.1.1.1` is only proof if the WAN was working before the change.

Set the PC back to DHCP and renew. Ping `10.20.20.11`.

## My results

Date (UTC):

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
