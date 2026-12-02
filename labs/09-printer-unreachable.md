Lab, not production.

# Lab 09. Printer unreachable

Runbook section 7. user01 can ping `10.20.80.10` before you start.

On sw-office Fa0/7, move printer01 into VLAN 30. Leave the printer address at `10.20.80.10`.

```text
interface FastEthernet0/7
 switchport access vlan 30
```

From user01, ping `10.20.80.10` and look up `printer01.corp.contoso.local` against `10.20.20.10`. The name should still be right if DNS was not touched. The ping should fail. The MAC should show in VLAN 30.

A guest that cannot print is not this fault.

Put Fa0/7 back to VLAN 80. Confirm the printer address and ping it from user01.

## My results

Date (UTC):

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
