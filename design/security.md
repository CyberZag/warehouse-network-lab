Lab, not production. Fictional site. No passwords in this file.

# Security of the warehouse lab

This is the security view of the same network as [network-design.md](network-design.md). I wrote it so I can explain the controls the way a security engineering seat would ask: what the control is, what it stops, what it does not stop, and where the log goes.

I am not claiming a production deployment or a measured detection rate. There are no alert counts here.

## Segmentation is a control

A VLAN is not a security control by itself. It is a broadcast boundary. The control is the rule that decides which of those networks may start a conversation.

I segment by job, not by which switch the cable lands on.

- Staff PCs, including the dock PCs, share the office VLAN because they use the same file share and the same identity.
- Handheld scanners are their own VLAN because a scanner is a shared device on a floor. It needs the warehouse app and a label printer. It does not need the domain, the cameras, or the internet.
- Corporate Wi-Fi is not the scanner SSID and not the guest SSID. A laptop and a scanner do not sit on one flat wireless network.
- Guest Wi-Fi can reach the internet and its own gateway. It cannot reach RFC1918 addresses inside the lab, and its DNS servers are public so it is not querying `corp.contoso.local`.
- Cameras can reach the NVR and NTP. They cannot reach the internet. A camera that can open an outbound session can send footage somewhere I did not put it.
- Printers and phones can answer the people who use them. They are not general clients.
- The server VLAN is on the core only. The trunk allow-list does not include VLAN 20, so a compromised access switch cannot extend the server VLAN to a floor port.
- The DMZ is a pfSense interface, not a VLAN on `core01`. If the core is the thing that fails, the DMZ is not plugged into it.
- Management addresses are a separate subnet. SSH to a switch from a normal staff PC is denied. `admin01` is the exception, by host, not by "anyone in the office VLAN."

Default is deny. Each ACL ends in an explicit deny for the paths that must not exist, and the implicit deny at the bottom covers what I forgot. Internet access is an explicit permit after those denies, and only on the VLANs that get it: office, corporate Wi-Fi, servers, and guest. Scanners, cameras, printers, and phones do not have that permit.

East-west rules live on the core because the core is the first device that routes between VLANs. Putting the same policy only on pfSense would not see office-to-scanner traffic at all, because that traffic turns around at the core. North-south rules live on pfSense. I also reject guest, scanner, and camera subnets on the firewall so a missing core ACL does not become an outbound path. I do not duplicate the entire matrix in both places. Two full copies drift apart.

The core lists are not stateful. `permit tcp any any established` would not cover UDP and it is easy to get wrong on an SVI, so I permit the return direction I actually need (printers back to staff, NVR back to cameras) instead of pretending the ACL tracks sessions. pfSense does track sessions. A rule there is about who may start the flow.

## Firewall rule rationale

pfSense is the edge. The LAN interface is the transit `/30`, not a user network. User addresses are still visible there because the core routes and does not hide them.

| Rule | Why it exists |
| --- | --- |
| Reject guest sources to RFC1918, then pass guest to any | Visitors get internet. They do not get the warehouse. Reject, not a silent drop, so the lab log shows the test. |
| Reject scanner sources to any on the WAN path | A scanner has no business on the internet. The core already denies it. This is the second copy. |
| Reject camera sources to any on the WAN path | Same reason. Footage stays on the NVR. |
| Pass office, corporate Wi-Fi, and servers to the internet | People browse. Servers patch and resolve external names. |
| Reject everyone except `admin01` toward the management subnet | The firewall should not become a back door onto the switches if someone sources a packet at `10.20.10.0/24`. |
| DMZ may start outbound. DMZ may not start inbound to `10.20.0.0/16` | A lab portal can fetch updates. It cannot open a session to the DC. |
| WAN inbound is deny, plus UDP 1194 for OpenVPN | I do not publish the firewall UI. I do not publish RDP. |
| VPN clients may reach servers, the office VLAN, and printers. Not guest, cameras, scanners, or management | Remote work in this lab is IT and office work. It is not a path onto the floor network or the switches. |
| Split tunnel | The home PC keeps its own internet. I am not hauling that traffic through the lab, and I am not giving the tunnel a route to the guest VLAN. |

The OpenVPN wizard will offer a pass-any from the tunnel. I leave that unchecked. A pass-any above the rejects makes the rejects dead.

## Switch hardening

These are on the access switches and, where it applies, on the core. The commands are in the IOS files. This is what they are for.

**Port security.** On a PC, phone, printer, or camera port I limit the number of MAC addresses and use `restrict`, so a violation drops the extra MAC and logs it instead of teaching me nothing. Cameras and printers are max 2. A phone plus a PC is max 3. AP trunks do not get port security. An AP bridges every client MAC, and a max of 1 would shut the AP the first time a scanner associated.

**DHCP snooping.** Untrusted ports are the access ports and the AP trunks. Trusted ports are the uplinks toward the core, and on the core the port `dc01` is plugged into. A handheld or a rogue router on the floor cannot answer DHCP for the warehouse. Client VLANs only: 30, 40, 50, 60, 70, 80, 90. I do not snoop VLAN 10 or VLAN 20. Those hosts are static, and snooping them without a binding just creates an outage.

I turn off DHCP option 82 insertion (`no ip dhcp snooping information option`). Windows Server DHCP in this lab is happier without it, and with snooping on both the access switch and the core an option-82 packet arriving on an untrusted uplink gets dropped. The binding table still builds from the lease. If I turn option 82 back on, the core also needs `ip dhcp snooping information option allow-untrusted`.

**Dynamic ARP inspection.** Same VLANs as snooping. Same trust: uplinks trusted, access ports not. DAI checks ARP against the snooping binding. A host that claims someone else's IP fails the check. A camera or printer that is statically addressed and never did DHCP has no binding, so DAI drops its ARP. That is why those devices take a reservation and do DHCP. A one-off static host needs an ARP ACL, which is commented in the core file, not applied.

**BPDU guard and PortFast.** Access ports only. A cable looped between two wall ports, or a small switch someone plugs in under a bench, sends BPDUs and the port goes err-disabled. I do not auto-recover it. I want to see the port down and read `show interfaces status err-disabled` before I bring it back. Trunks and AP trunks do not have BPDU guard from the global default, because that default follows PortFast, and PortFast is not on trunks.

**Root guard** on the core's downlinks. The core is the root. An access switch with a lower priority does not get to take over.

**Unused ports** shut, access VLAN 999, no PoE requirement. A live unused port in VLAN 1 is how an unknown device joins the network.

**Native VLAN 999** with no SVI. I am not using VLAN 1, and I am not using a user VLAN as the native VLAN on a trunk.

## Management plane

- SSH only. `transport input ssh`. HTTP and HTTPS servers on the switches are off.
- VTY access-class permits `10.20.30.10` (`admin01`) and denies the rest.
- The console is open in the lab because the console is the keyboard on the bench. I do not treat that as the remote path, and I do not copy an open console into a network I do not control.
- There is no enable secret and no user password in the repo. I set those on the device.
- I do not configure SNMP v2c with community `public`. SNMP stays off until I have a reason and a v3 credential that is not in git.
- `login block-for` is in the hardening checklist as a follow-on. I do not put it in the base paste. It will lock the VTY while I am testing.
- 802.1X and `aaa new-model` are in a separate file for the same reason.
- NTP is `dc01`, and the timezone on the network gear is UTC so the firewall, the switches, and the collector can be lined up. I can convert to local time when I write a change record.
- Management traffic from the switches is limited by `MGMT-IN`: syslog, NTP, DNS, RADIUS to the DC, and the return path to `admin01`.

pfSense management stays on the LAN side. The WAN rule set does not pass 443 to the firewall.

## Logging and the SIEM path

`log01` at `10.20.20.12` is the collector.

| Source | What it sends | Why I want it |
| --- | --- | --- |
| Access switches and the core | Syslog, informational and up | ACL denies, DHCP snooping drops, port-security, err-disable, and admin logins. ACL log messages are informational, so a trap of "warnings" would hide them. |
| pfSense | Firewall log for the reject rules, and OpenVPN events | Guest and camera tests, VPN failures, WAN denies |
| Windows servers | Security and System | Failed logons, new accounts, DHCP server events, the directory |
| APs | Association and admin logs, if the AP can syslog to `log01` | A scanner SSID full of unknown clients |

The SIEM in this lab is whatever reads that collector. That can be the syslog files themselves, or a lab SIEM such as Wazuh fed from the same host. I do not depend on a vendor SOC, and I do not invent dashboards I have not exported.

Questions I actually ask the logs, after a change or a lab fault:

- Did the guest reject increment when guest01 pinged `10.20.20.10`?
- Did DHCP snooping log a server packet on an untrusted port?
- Did a port go err-disabled, and for which reason?
- Did OpenVPN fail on the password, or did it never see UDP 1194?
- Did a Windows logon failure show up for `user01` at the same time the PC lost its address? If yes, it may be the account, not the VLAN.

A capture of any of those lines goes in the verification file or the lab sheet. I do not type a sample log line and call it the lab.

## Threat model

Short model of this lab. Assets, who would abuse them, what I built against it, and what is still true if the control fails.

**Assets.** The warehouse share and the scanner app on `file01`. Directory credentials on `dc01`. Camera footage on `nvr01`. The management plane of the switches and pfSense. Scanner sessions, because a scanner can update inventory.

**People and things in the model.** A visitor on guest Wi-Fi. A handheld that walks out of the building. A contractor laptop. Someone who plugs a small router into a floor port. A camera with a cloud client. A stolen or phished `admin01` password. A trunk or native-VLAN mistake.

| Abuse | What I want to happen | Control in this lab | If the control is off |
| --- | --- | --- | --- |
| Visitor scans the office and the servers | The session never routes | Guest ACL and the firewall reject. Guest DNS is public | They are on a flat network with the PCs |
| Stolen scanner opens a file share or browses the internet | Scanner VLAN can do DNS, HTTPS to `file01`, and raw printing only | `SCANNERS-IN` and the firewall reject | The scanner is a general client |
| Rogue DHCP on the floor | Offers from untrusted ports are dropped | DHCP snooping, trusted only toward the core and `dc01` | Clients take the wrong gateway |
| Host spoofs the file server's IP on a floor port | ARP does not match the binding | DAI on the client VLANs | ARP poisoning works at layer 2 |
| Unknown device on a spare jack | The jack is shut, or port security restricts the extra MAC | Unused ports shut. Port security on the live access ports | The device gets a lease |
| Camera opens a session to the internet | No route and no firewall pass | `CCTV-IN` and the firewall reject. Cameras are not on the office VLAN | Footage can leave |
| Staff PC SSHes to a switch | VTY ACL and `MGMT-IN` | Only `10.20.30.10` | Anyone on the office VLAN is the network team |
| Guest or camera reaches the switches by going around the core | Firewall rejects those sources toward the management subnet | pfSense rule plus the core | One missed ACL is enough |
| Wi-Fi laptop is treated as a trusted PC while 802.1X is off | I do not describe that SSID as equivalent to a wired port | Corporate SSID is a separate VLAN. NPS is a separate, optional build | The ACL still limits it to the staff policy, which is wider than a scanner |
| Native VLAN hops onto a user network | Native VLAN is 999 and has no address | Trunk allow-list and native 999 on both ends | A mismatched native VLAN mixes two networks |
| DMZ host talks to the DC | DMZ is not on the core, and pfSense rejects DMZ to the internal summary | Interface placement and the DMZ rules | The portal is inside the server VLAN |
| Logs exist only on the box that was just wiped or locked | Switches and the firewall copy logs to `log01` | Syslog and Windows log forwarding | I have whatever is still on the device |

**Residual, stated plainly.** One firewall, one core, no second path. 802.1X is designed and not turned on in the base paste. Voice QoS is not configured. I segment voice so a phone is not a PC, and I am not claiming a tested low-latency design. Wireless is autonomous APs, not a controller with rogue-AP containment. There is no measured time-to-detect. The log only helps if `log01` is up and I look at it.

## Hardening list

The box-by-box list I tick in the lab is [../build/hardening-checklist.md](../build/hardening-checklist.md).
