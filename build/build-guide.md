Lab, not production.

# Build guide

Order I use for this lab. Packet Tracer or GNS3 for the switches. VirtualBox or Hyper-V for pfSense, the Windows servers, and a client. Packet Tracer cannot run the domain controller, and it cannot share a cable with a VirtualBox VM. GNS3 can host the Cisco images and the firewall together when I want one topology instead of two.

Save after each part that works. On a switch that is `write memory`. In Packet Tracer, also use Save. Captures go in [../design/verification.md](../design/verification.md), not in this guide.

## 0. Names

Read [../design/network-design.md](../design/network-design.md) once before pasting anything. The third octet is the VLAN id. `10.20.30.51` is office VLAN 30. If a pasted line is rejected, write down the line and the message, skip it, and continue. The usual rejects are `power inline` on a non-PoE image, `lldp run` on an old image, `interface range` on a tiny image, and `ip ssh version 2` before the RSA key exists.

## 1. Core and one access switch

GNS3: paste [../configs/core-ios.txt](../configs/core-ios.txt) and [../configs/sw-office-ios.txt](../configs/sw-office-ios.txt). Cable both members of port-channel 1. Cable `dc01` and `file01` to the core access ports in the config, or to the Packet Tracer stand-ins below.

Packet Tracer 3560 as the core, because it only has two gigabit ports:

| Config name | Packet Tracer 3560 |
| --- | --- |
| GigabitEthernet1/0/1 | GigabitEthernet0/1, routed, to the firewall cloud or a later link |
| GigabitEthernet1/0/2 | GigabitEthernet0/2, trunk to sw-office Gi0/1, no port-channel |
| GigabitEthernet1/0/8 | FastEthernet0/8, dc01, VLAN 20 |
| GigabitEthernet1/0/9 | FastEthernet0/9, file01, VLAN 20 |
| GigabitEthernet1/0/10 | FastEthernet0/10, log01, VLAN 20 |
| GigabitEthernet1/0/11 | FastEthernet0/11, nvr01, VLAN 20 |
| GigabitEthernet1/0/4 | FastEthernet0/4, trunk to sw-floor, when you add it |
| GigabitEthernet1/0/6 | FastEthernet0/6, trunk to sw-dock, when you add it |

Skip the port-channel interfaces and the second uplink in Packet Tracer. Put the trunk commands directly on the one physical uplink. Skip `channel-group` on the access switch and trunk only Gi0/1.

Set the local `admin01` secret from the console. Generate the SSH key. Do not put the secret in the file.

Place `user01` on sw-office Fa0/2 and `admin01` on Fa0/1. In Packet Tracer, set them to DHCP only after the DHCP server exists. Until `dc01` is up, a static address in the right VLAN is enough to test routing: `user01` at `10.20.30.51/24`, gateway `10.20.30.1`.

Pass before moving on: `user01` pings `10.20.30.1` and pings `file01`. `show ip route` on the core shows a connected route for VLAN 30 and VLAN 20.

## 2. Floor, dock, and the extra VLANs

Paste [../configs/sw-floor-ios.txt](../configs/sw-floor-ios.txt) and [../configs/sw-dock-ios.txt](../configs/sw-dock-ios.txt) when the core has the ports. Confirm `show etherchannel summary` shows the channel in use, and `show interfaces trunk` shows native VLAN 999 and does **not** list VLAN 20.

If the channel is suspended, the physical ports and the port-channel disagree. The trunk lines in the files are the same on purpose. A single-link lab that still has `channel-group` configured on one side only will not forward. Remove the channel or finish both sides.

## 3. DHCP and DNS on the domain controller

Windows Server evaluation. Static address `10.20.20.10/24`, gateway `10.20.20.1`, DNS `10.20.20.10`. Promote a new forest `corp.contoso.local`. NetBIOS name `CORP`. Install DHCP and authorize it in the domain. Set the server clock to UTC.

Build the `OU=Corp` tree from [windows-domain-helpdesk-lab](https://github.com/CyberZag/windows-domain-helpdesk-lab). Leave `dc01` in the Domain Controllers container at `10.20.20.10` on VLAN 20. Admin accounts use the tier suffix (`.t0`, `.t1`, `.t2`) under `OU=Admin`, not a daily login named `admin01`. Then add the warehouse groups and nest each role into its resource group:

```powershell
New-ADGroup -Name Role-Office -GroupScope Global -GroupCategory Security -Path "OU=Roles,OU=Groups,OU=Corp,DC=corp,DC=contoso,DC=local"
New-ADGroup -Name Role-Warehouse -GroupScope Global -GroupCategory Security -Path "OU=Roles,OU=Groups,OU=Corp,DC=corp,DC=contoso,DC=local"
New-ADGroup -Name Role-VPN -GroupScope Global -GroupCategory Security -Path "OU=Roles,OU=Groups,OU=Corp,DC=corp,DC=contoso,DC=local"
New-ADGroup -Name Res-Share-Office-Modify -GroupScope DomainLocal -GroupCategory Security -Path "OU=Resources,OU=Groups,OU=Corp,DC=corp,DC=contoso,DC=local"
New-ADGroup -Name Res-Share-Warehouse-Modify -GroupScope DomainLocal -GroupCategory Security -Path "OU=Resources,OU=Groups,OU=Corp,DC=corp,DC=contoso,DC=local"
New-ADGroup -Name Res-VPN-Access -GroupScope DomainLocal -GroupCategory Security -Path "OU=Resources,OU=Groups,OU=Corp,DC=corp,DC=contoso,DC=local"
Add-ADGroupMember -Identity Res-Share-Office-Modify -Members Role-Office
Add-ADGroupMember -Identity Res-Share-Warehouse-Modify -Members Role-Warehouse
Add-ADGroupMember -Identity Res-VPN-Access -Members Role-VPN
```

The scanner application identity is a gMSA, not a user account. `file01` must already be domain-joined before the principals list will resolve.

```powershell
New-ADServiceAccount -Name gmsa-wms -DNSHostName gmsa-wms.corp.contoso.local -PrincipalsAllowedToRetrieveManagedPassword "file01$" -Path "OU=gMSA,OU=Service,OU=Corp,DC=corp,DC=contoso,DC=local"
Add-ADGroupMember -Identity Role-Warehouse -Members "gmsa-wms$"
```

Set human passwords on the server. Do not write them down here. The KDS root key has to exist before `New-ADServiceAccount` succeeds. The Windows lab script documents that step.

Scopes, one per client VLAN. Set options on the scope, not as server options, so the guest scope does not inherit the domain name.

```powershell
Add-DhcpServerInDC -DnsName dc01.corp.contoso.local -IPAddress 10.20.20.10
Add-DhcpServerv4Scope -Name OFFICE -StartRange 10.20.30.50 -EndRange 10.20.30.200 -SubnetMask 255.255.255.0 -State Active
Set-DhcpServerv4OptionValue -ScopeId 10.20.30.0 -Router 10.20.30.1 -DnsServer 10.20.20.10 -DnsDomain corp.contoso.local
Add-DhcpServerv4ExclusionRange -ScopeId 10.20.30.0 -StartRange 10.20.30.1 -EndRange 10.20.30.49
Add-DhcpServerv4Reservation -ScopeId 10.20.30.0 -IPAddress 10.20.30.10 -ClientId 02-00-00-00-00-10 -Name admin01 -Description admin01
```

Repeat the scope, the options, and the exclusion for scanners (`10.20.40.0`, range `.50-.200`, DNS the DC, no domain name), corp Wi-Fi (`10.20.50.0`), guest (`10.20.60.0`, range `.50-.240`, DNS `1.1.1.1` and `1.0.0.1`, no domain), cameras (`10.20.70.0`, range `.50-.80`, no DNS), printers (`10.20.80.0`, range `.50-.80`), and voice (`10.20.90.0`, range `.50-.150`). Voice option 150, when `pbx01` exists:

```powershell
Set-DhcpServerv4OptionValue -ScopeId 10.20.90.0 -OptionId 150 -Value 10.20.20.14
```

The reservation client id is the MAC the device sends, with hyphens. The placeholder MACs in the design are only placeholders. `Get-DhcpServerv4Lease -ScopeId 10.20.30.0` shows the real one.

On the DC, add the A records from the design for the hosts that are static (the servers, the firewall, the core, the portal). Forwarders: `1.1.1.1` and `9.9.9.9`.

The core already has `ip helper-address 10.20.20.10` on VLANs 30, 40, 50, 60, 70, 80, and 90. There is no helper on VLAN 10 or 20. There is no second DHCP server on pfSense.

Pass: a DHCP client on Fa0/2 gets an office address, gateway `10.20.30.1`, DNS `10.20.20.10`. `show ip dhcp snooping binding` on sw-office shows that port. A guest client gets `10.20.60.x` and DNS `1.1.1.1`.

## 4. Files, logs, NVR, clients

`file01` is `10.20.20.11/24`, gateway `10.20.20.1`, DNS `10.20.20.10`. Join it to the domain. Shares:

- `C:\shares\office` shared as `office`, Modify for `CORP\Res-Share-Office-Modify`
- `C:\shares\warehouse` shared as `warehouse`, Modify for `CORP\Res-Share-Warehouse-Modify` (`Role-Warehouse`, which includes `gmsa-wms$`)

Turn on File and Printer Sharing and ICMP in the Windows firewall on `file01` and `dc01`, or the routing test looks like an ACL problem when it is the host firewall.

`log01` is `10.20.20.12`. Install a syslog listener on UDP 514. The switches already point at it. On pfSense, send the firewall log to the same place after the firewall rules are in.

`nvr01` is `10.20.20.13`. In the lab this can be a VM that answers ping and TCP from the camera VLAN. I am not requiring a camera product.

Join a Windows client as `user01` and put it on the office VLAN. `nslookup file01.corp.contoso.local` should return `10.20.20.11`.

## 5. ACLs

The lists are already in the core file. Test from the design matrix, not from memory:

- `user01` pings `file01` and it works.
- A guest address pings `10.20.60.1` and it works.
- That same guest pings `file01` and it fails. `show access-lists GUEST-IN` shows the 10/8 deny increase.
- A camera address pings `nvr01` and it works. It pings `1.1.1.1` and it fails.
- `user01` SSHes to `10.20.10.11` and it fails. `admin01` at `10.20.30.10` can SSH, after the account exists.

Do not delete a deny because a test failed if that test is supposed to fail.

## 6. Hardening features that bite during the build

DHCP snooping and DAI are in the base paste. A device with a hand-typed static address on VLAN 30, 40, 50, 60, 70, 80, or 90 will fail DAI, because there is no binding. Use DHCP, or a reservation.

Port security on the office ports will restrict a third MAC. A phone and a PC are expected. A USB dock that presents another MAC can trip it. `show port-security interface FastEthernet0/2` and `show interfaces status err-disabled` come before I move the VLAN.

BPDU guard err-disables a port that sees a BPDU. A cable between two access ports does that. Recovery is pull the cable, then `shutdown` and `no shutdown`. I do not enable automatic recovery in this lab.

## 7. pfSense

Follow [../configs/pfsense-checklist.md](../configs/pfsense-checklist.md). Uncheck block-private on the WAN. Static route and outbound NAT for `10.20.0.0/16` before you call the internet broken. Then the VPN, one client, split tunnel.

Pass: from the office VLAN, ping `1.1.1.1` and resolve `example.com` when the WAN has a path out. On the `lab-isp` internal network with no upstream, the public ping fails and that is the WAN mode, not a VLAN fault. Write down which WAN mode you used.

## 8. Optional 802.1X

Only after a console session is open and a spare port is free. NPS role on `dc01`, RADIUS client is the switch's management address, shared secret set on both and not stored here. Paste [../configs/dot1x-optional.txt](../configs/dot1x-optional.txt) and the key on the switch. Enable it on one port. Confirm a user certificate or a user auth works, and confirm the uplink did not change. Then stop. Rolling it onto every port in one change is how the lab locks itself out.

## 9. What I do not finish inside Packet Tracer

The domain, the shares, pfSense, the VPN, and real PoE budgets are VM work. Packet Tracer is the switching lab: VLANs, trunks, SVIs, helpers, ACLs, snooping, DAI, and port security. A failed ping to `1.1.1.1` inside Packet Tracer with no firewall attached is expected.
