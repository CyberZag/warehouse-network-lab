Lab, not production.

# Lab 07. Slow network

Tool: Packet Tracer or GNS3. user01 is on FastEthernet0/2 and can ping 10.10.10.1.

Runbook: [The network is slow](../runbook/troubleshooting.md#5-the-network-is-slow).

## Save first

```text
show interfaces FastEthernet0/2
write memory
```

Copy the duplex and speed line into My results before you change it.

## Break it

On SW1:

```text
configure terminal
interface FastEthernet0/2
 speed 10
 duplex half
 end
```

From user01, ping the gateway 20 times. Then on SW1:

```text
show interfaces status
show interfaces FastEthernet0/2
```

## What you should see

The status line for Fa0/2 should no longer show a negotiated full duplex at 100 Mbps. Read the duplex, the speed, and the error counters (CRC, input errors, collisions, late collisions).

Packet Tracer often does not build a real duplex mismatch, because the PC side may follow the switch or may not count late collisions. If the counters stay at zero, write that. A result of "the port is 10/half and the counters did not climb" is valid. Do not type error numbers you did not see.

## Fix it

```text
configure terminal
interface FastEthernet0/2
 speed auto
 duplex auto
 end
write memory
```

Ping the gateway 20 times again. Record the duplex line after the port recovers. It can take a few seconds to renegotiate.

## My results

Date I did this:

Duplex and speed before I broke it:

What I changed to break it:

Commands I ran, in order:

Output I actually got:

Root cause, in one sentence:

What I changed to fix it:

Verification command and output:

What I would paste into the ticket:
