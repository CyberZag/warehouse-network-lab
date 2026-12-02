Lab, not production.

# Lab 12. Scanner on the wrong SSID

Runbook section 9.

A handheld, or a laptop standing in for one, is associated to `WH-SCAN` and can open `https://10.20.20.11/`. Move it to `WH-GUEST`.

Renew. The address should be in `10.20.60.0/24`. HTTPS to `10.20.20.11` should fail. Ping of `10.20.60.1` should work. That is guest isolation, not a dead server.

Put it back on `WH-SCAN`. Confirm an address in `10.20.40.0/24`. A ping of an office PC should still fail. That remaining failure is the scanner ACL, and it stays. If something is listening on `file01` port 443, test that too. If nothing is listening, attempt the connection anyway and record whether `SCANNERS-IN` counted the permit for TCP 443 or the final deny.

## My results

Date (UTC):

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
