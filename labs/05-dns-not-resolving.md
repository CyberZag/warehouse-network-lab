Lab, not production.

# Lab 05. DNS is not resolving

Runbook section 3. One of the five injected faults.

Before the change, `nslookup file01.corp.contoso.local 10.20.20.10` from user01 should already work. Paste that working lookup into My results so the sheet has a before.

On the office scope, set the DNS server to `10.20.20.99`, which has no DNS service:

```powershell
Set-DhcpServerv4OptionValue -ScopeId 10.20.30.0 -DnsServer 10.20.20.99
```

Renew user01. Ping `10.20.20.10` should still work. A lookup that does not name a server will follow the PC's DNS setting and time out. The same lookup forced to `10.20.20.10` should still return `10.20.20.11`, because the record was not deleted.

Put the scope DNS back to `10.20.20.10`. Renew. Repeat both lookups.

If the reservation has its own DNS option, change that too, or the scope change will not show up on user01.

## My results

Date (UTC):

Lookup before the change:

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
