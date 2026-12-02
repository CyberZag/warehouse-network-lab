Lab, not production.

# Verification

What I want to see is described in words. The output blocks are where a session capture goes. I do not paste an example and call it the lab.

Write the date in UTC on the line above any block you fill in.

## Switching

### VLANs on the core

```text
show vlan brief
```

VLAN 10, 20, 30, 40, 50, 60, 70, 80, 90, and 999 exist. VLAN 1 is not the management VLAN.

Output:

```text

```

### Trunks

On each access switch and on the core:

```text
show interfaces trunk
show etherchannel summary
```

Native VLAN 999. Allowed list includes 10, 30, 40, 50, 60, 70, 80, 90, 999. VLAN 20 is not on an access-switch trunk. The port-channel is up if both links are cabled. A one-link Packet Tracer build says so here instead of pretending the channel exists.

Output:

```text

```

### Gateways

```text
show ip interface brief
show ip route
```

Each SVI `.1` is up. `0.0.0.0/0` points at `10.20.1.1` when the firewall link is up. If that link is down, the default route is absent and VLAN-to-VLAN still works.

Output:

```text

```

## DHCP and DNS

On dc01:

```powershell
Get-DhcpServerv4Scope
Get-DhcpServerv4Lease -ScopeId 10.20.30.0
```

On sw-office:

```text
show ip dhcp snooping binding
```

On user01, the address is in `10.20.30.0/24`, mask `255.255.255.0`, gateway `10.20.30.1`, DNS `10.20.20.10`.

On a guest client, the address is in `10.20.60.0/24`, DNS `1.1.1.1` or `1.0.0.1`, and the domain name is not `corp.contoso.local`.

Output:

```text

```

```text
nslookup file01.corp.contoso.local 10.20.20.10
nslookup example.com 10.20.20.10
```

The first name returns `10.20.20.11`. The second returns a public address when the DC can reach a forwarder. If the WAN has no upstream, the second lookup fails and the first should still work.

Output:

```text

```

## Segmentation

From user01: ping `10.20.20.11` works. Ping `10.20.40.1` fails (office does not route into the scanner VLAN).

From a guest address: ping `10.20.60.1` works. Ping `10.20.20.11` fails. `show access-lists GUEST-IN` on the core shows the deny counter move.

From a camera address: ping `10.20.20.13` works. Ping `1.1.1.1` fails.

From user01: SSH to `10.20.10.11` fails. From admin01 at `10.20.30.10`: SSH to `10.20.10.11` reaches a login.

Output:

```text

```

## Directory and files

On a domain-joined client, a logon with a daily account in `Role-Office`, then access to `\\file01.corp.contoso.local\office`. An account that is not in `Res-Share-Office-Modify` does not get that share. `dc01` answers at `10.20.20.10`.

```text
nltest /dsgetdc:corp.contoso.local
```

or, on the DC, `dcdiag` with the summary you actually got.

Output:

```text

```

## Firewall and VPN

WAN mode used (NAT, or `lab-isp`):

From the office VLAN, when the WAN has an upstream: ping `1.1.1.1`, then `nslookup example.com`.

From the VPN client after it connects: tunnel address in `10.200.0.0/24`, a route to `10.20.20.0/24`, ping `10.20.20.10` works, ping `10.20.60.1` fails. No password and no certificate text in the paste.

Output:

```text

```

## Logging

One guest deny as it arrived on `log01`, or the pfSense firewall log line for that deny. One switch syslog line (an interface up, or a snooping message) from the same session.

Output:

```text

```

## Hardening spot checks

The table in [../build/hardening-checklist.md](../build/hardening-checklist.md) is the list. Paste the commands that were not obvious from a tick, especially snooping trust, DAI VLANs, and the VTY ACL.

Output:

```text

```
