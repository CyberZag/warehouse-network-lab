Lab, not production.

# Lab 03. DHCP pool exhausted

Runbook section 1, the lease check. One of the five injected faults.

Write down `Get-DhcpServerv4Lease -ScopeId 10.20.30.0` before you change anything.

On dc01, exclude the dynamic office range:

```powershell
Add-DhcpServerv4ExclusionRange -ScopeId 10.20.30.0 -StartRange 10.20.30.50 -EndRange 10.20.30.200
```

Put a spare PC on sw-office Fa0/3 and renew. user01 may still get `10.20.30.51` if that reservation is outside the logic of a free dynamic address. The spare PC should not get an office address. Record what each one actually received.

Undo:

```powershell
Remove-DhcpServerv4ExclusionRange -ScopeId 10.20.30.0 -StartRange 10.20.30.50 -EndRange 10.20.30.200
```

Renew the spare PC. It should get an address from the office scope.

## My results

Date (UTC):

Leases before the change:

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
