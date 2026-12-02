Lab, not production.

# Lab 01. No IP address

Tool: Packet Tracer or GNS3, after user01 has a normal staff address.

Runbook: [No IP address or a 169.254 address](../runbook/troubleshooting.md#1-no-ip-address-or-a-169254-address).

## Save first

On SW1 and R1, `write memory`. Save the simulator file under a second name.

## Break it

This takes VLAN 10 off the trunk. Every staff PC loses the router, not only user01. That is acceptable in the lab. Do not do it on a network someone is using.

On SW1, set the allowed list without VLAN 10. This form works even when the image has no `remove` keyword.

```text
configure terminal
interface GigabitEthernet0/1
 switchport trunk allowed vlan 20,30,40,99,999
 end
```

If your image accepts it, `switchport trunk allowed vlan remove 10` is the same change.

On user01:

```text
ipconfig /release
ipconfig /renew
ipconfig /all
```

## What you should see

The renew should fail. A Windows-style PC ends up with a 169.254 address, mask 255.255.0.0, and no gateway. Packet Tracer sometimes shows 0.0.0.0 instead. Write the address this PC actually shows.

`show interfaces trunk` should no longer list VLAN 10 as allowed.

## Fix it

Work the runbook from the first check. Put the VLAN back only after you have seen the failed check.

```text
configure terminal
interface GigabitEthernet0/1
 switchport trunk allowed vlan 10,20,30,40,99,999
 end
write memory
```

`switchport trunk allowed vlan add 10` is the same fix when the image accepts `add`.

Renew the address on user01 again. Confirm the gateway is 10.10.10.1 and ping it.

## My results

Date I did this:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
