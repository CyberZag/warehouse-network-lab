Lab, not production.

# Lab 15. SSH from the wrong PC

Runbook section 12. The local user exists on sw-office, and admin01 is `10.20.30.10`.

From user01, SSH to `10.20.10.11`. It should fail. `show ip access-lists MGMT-VTY` on the switch, and `OFFICE-IN` on the core, are the two places that can deny it. Note which counter moved. If user01 never reaches the switch, the core ACL is the one that counted. If the switch resets the session, the VTY list counted.

From admin01, SSH to `10.20.10.11`. It should reach a prompt. Do not put the password in the sheet.

There is nothing to undo if you did not change a rule. If you did, put the rule back and say so.

## My results

Date (UTC):

What I tested:

Commands and output:

Which list counted the deny:

Verification from admin01:
