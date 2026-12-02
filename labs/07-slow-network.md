Lab, not production.

# Lab 07. Slow port

Runbook section 5.

Record `show interfaces FastEthernet0/2` speed and duplex before the change.

```text
interface FastEthernet0/2
 speed 10
 duplex half
```

Ping the gateway 20 times from user01. Read the status line and the error counters.

Packet Tracer may renegotiate or may not count late collisions. If the counters stay at zero, write that. Do not invent CRC numbers.

```text
interface FastEthernet0/2
 speed auto
 duplex auto
```

Ping 20 times again after the port comes back.

## My results

Date (UTC):

Speed and duplex before:

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
