Lab, not production.

# Verification

Run these after the matching part of the build. Paste the output you actually got into the empty block. Leave the block empty until then. The examples in the runbook are illustrations of the commands. Do not copy them into this file.

Write the date above each block you fill in.

## Packet Tracer or GNS3

### VLANs

```text
show vlan brief
```

You want VLANs 10, 20, 30, 40, 99, and 999. Access ports sit in the VLAN from the port map. Trunk ports are often missing from this list. That is normal.

Output:

```text

```

### Trunk

```text
show interfaces trunk
```

You want GigabitEthernet0/1 trunking, native VLAN 999, and allowed VLANs 10, 20, 30, 40, 99, 999.

Output:

```text

```

### Router gateways

```text
show ip interface brief
show ip route
```

You want each subinterface up/up with the gateway from the design, and a connected route for each VLAN subnet.

Output:

```text

```

### DHCP

On the router:

```text
show ip dhcp binding
show ip dhcp pool
```

On user01 and on guest01, `ipconfig /all` or the Packet Tracer equivalent.

You want a staff address and gateway `10.10.10.1` on user01, DNS `10.10.30.10`. You want a guest address and gateway `10.10.20.1` on guest01, DNS `1.1.1.1`.

Output:

```text

```

### DNS

On user01:

```text
nslookup printer01.contoso.local
nslookup printer01.contoso.local 10.10.30.10
```

You want `10.10.40.10` back from `10.10.30.10`.

Output:

```text

```

### Staff can reach a server

On user01:

```text
ping 10.10.30.10
```

Output:

```text

```

### Guest cannot reach a server

On guest01:

```text
ping 10.10.20.1
ping 10.10.30.10
```

The first should work. The second should fail. Then on the router:

```text
show access-lists GUEST-IN
```

The deny line for 10.0.0.0/8 should have increased.

Output:

```text

```

### Management path

From user01, ping `10.10.99.2`. It should fail. From admin01, ping `10.10.99.2`. It should work. This check waits until admin01 has `10.10.10.10`. If you built the Layer 3 switch instead of the router, the switch address is `10.10.99.1`, not `.2`.

Output:

```text

```

## pfSense

### Staff lease and internet

On the staff VM, the address, mask, gateway, and DNS server. Then:

```text
ping 10.10.10.1
ping 1.1.1.1
nslookup example.com
```

If the WAN is on the internal `lab-isp` network, the ping to `1.1.1.1` is expected to fail. Write down which WAN mode you used.

Output:

```text

```

### Guest isolation

On the guest VM:

```text
ping 10.10.20.1
ping 10.10.10.1
```

The first should work. The second should fail. Paste the firewall log line that shows the reject.

Output:

```text

```

### VPN

From the VPN client, after it connects: the tunnel address, the route to the office subnet, and a ping to `10.10.10.1`. On pfSense, the matching row from Status, OpenVPN (the virtual address and the client's real address). No password, and no certificate text.

Output:

```text

```

## Stage C, only if you joined the labs in GNS3

From user01: ping `10.10.1.1`, then ping `1.1.1.1`, then `nslookup example.com`. From guest01: ping `1.1.1.1` should work and ping `10.10.30.10` should fail.

Output:

```text

```
