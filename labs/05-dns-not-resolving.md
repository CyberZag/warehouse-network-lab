Lab, not production.

# Lab 05. DNS is not resolving

Tool: Packet Tracer or GNS3. user01 can ping 10.10.30.10 and can resolve printer01.contoso.local before you start.

Runbook: [DNS is not resolving](../runbook/troubleshooting.md#3-dns-is-not-resolving).

This is one of the five faults to document: DNS server missing.

## Save first

On user01, paste a working `nslookup printer01.contoso.local` into My results so you have a before. Save the simulator file.

## Break it

Point the staff pools at an address with no DNS server. Change the reservation pool as well as the network pool. The reservation does not inherit options.

On R1:

```text
configure terminal
ip dhcp pool STAFF
 dns-server 10.10.30.99
ip dhcp pool STAFF-USER01
 dns-server 10.10.30.99
end
```

On user01, `ipconfig /release` and `ipconfig /renew`, then:

```text
ping 10.10.30.10
nslookup printer01.contoso.local
nslookup printer01.contoso.local 10.10.30.10
```

## What you should see

The ping of dns01 by IP should still work. The plain nslookup should time out or query 10.10.30.99. The lookup forced to 10.10.30.10 should still return 10.10.40.10, because you did not delete the record. That difference is the point. `ipconfig /all` should show DNS server 10.10.30.99.

Optional second pass, only if the first one is written up: put the pool back, delete the printer01 A record on dns01, and run the lookup again. You should get a name error from a server that answered, which is a different message from the timeout. Put the record back when you are done.

## Fix it

```text
configure terminal
ip dhcp pool STAFF
 dns-server 10.10.30.10
ip dhcp pool STAFF-USER01
 dns-server 10.10.30.10
end
```

Renew on user01. Repeat both nslookup commands. Also fix STAFF-ADMIN01 if you use that PC and it still shows the bad server.

## My results

Date I did this:

Lookup before I broke it:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
