Lab, not production.

# Lab 10. One VLAN cannot reach another

Tool: Packet Tracer or GNS3. user01 can ping 10.10.10.1 and can ping 10.10.30.10. This sheet is a different cause from lab 06. The PC stays in the right VLAN. The trunk loses the server VLAN.

Runbook: [One VLAN cannot reach another](../runbook/troubleshooting.md#8-one-vlan-cannot-reach-another).

## Save first

```text
show interfaces trunk
write memory
```

## Break it

On SW1, set the allowed list without VLAN 30.

```text
configure terminal
interface GigabitEthernet0/1
 switchport trunk allowed vlan 10,20,40,99,999
 end
```

`switchport trunk allowed vlan remove 30` is the same change when the image accepts `remove`.

From user01:

```text
ping 10.10.10.1
ping 10.10.30.1
ping 10.10.30.10
```

On R1, while the pings are failing:

```text
show access-lists STAFF-IN
```

## What you should see

Ping of 10.10.10.1 should still work. Ping of 10.10.30.1 and of 10.10.30.10 should fail. `ipconfig` should still show a 10.10.10.x address. The staff ACL deny counters should not be the lines that climb, because the packets toward VLAN 30 are allowed by STAFF-IN and then have no trunk path. `show interfaces trunk` should show VLAN 30 missing.

If a deny counter does climb, write the line. Do not ignore it to match this paragraph.

## Fix it

```text
configure terminal
interface GigabitEthernet0/1
 switchport trunk allowed vlan 10,20,30,40,99,999
 end
write memory
```

Repeat the three pings. All three should work. dns01's own gateway must still be 10.10.30.1. If the router answers and dns01 does not, the server address is a second fault. Fix that separately and say so.

## My results

Date I did this:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
