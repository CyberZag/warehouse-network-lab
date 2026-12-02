Lab, not production.

# Warehouse network lab

My lab for a small distribution warehouse: an office, a warehouse floor, loading docks, and a server room. The domain is `corp.contoso.local`. The edge is pfSense. A Layer 3 core routes between VLANs. Access switches sit in each area, with wireless for the handheld scanners and PoE for the cameras, phones, and APs.

I use this as the network I build and operate in the lab, and as the write-up I would walk through for a security engineering seat: segmentation, why each firewall rule exists, switch hardening, the management plane, and logging. It is a lab. It is not a network I run for a company.

Session output goes in [design/verification.md](design/verification.md) and in the My results section of each sheet under [labs/](labs/). Those sections are for captures from the lab. I do not type command output or counts that did not come from a session.

## What this lab is

Staff PCs and dock PCs share a VLAN. Scanners, corporate Wi-Fi, guest Wi-Fi, cameras, printers, phones, servers, and switch management do not. Guest Wi-Fi can reach the internet and nothing inside. Cameras can reach the recorder and NTP, and they cannot reach the internet. Scanners can reach the lab app and a label printer. The server VLAN is on the core only, so a floor switch cannot extend it. The DMZ, when I use it, hangs off the firewall rather than off the core.

The directory is Active Directory on `dc01`: DNS and DHCP for the site, file shares on `file01`, and syslog on `log01`. 802.1X against NPS is written up and left out of the base paste, because turning it on badly locks the switches.

## Skills this lab is for

Plain work, the kind a help-desk or network seat asks about, and the security angle I want to be able to explain.

- Read an address and say which VLAN it is, and which switch port it should be on.
- Hand out addresses from Windows DHCP, with the core only relaying, and keep a known address for a PC, a printer, or a camera.
- Tell a DNS timeout apart from a name the server does not have.
- Say which devices may talk, and which denials are on purpose.
- Follow a "no internet" or "scanner cannot update inventory" report from the link light up through the VLAN, the address, the gateway, and DNS.
- Harden an access port: port security, DHCP snooping, dynamic ARP inspection, BPDU guard, SSH only from the admin PC.
- Say what a log line on the collector is for, and what this lab does not detect.

## Topology

```mermaid
flowchart TB
  isp["Lab ISP 172.16.1.1"]
  fw["fw01 pfSense"]
  dmz["DMZ VLAN 100"]
  vpn["VPN 10.200.0.0/24"]
  core["core01 Layer 3"]
  servers["Servers VLAN 20"]
  swo["sw-office"]
  swf["sw-floor"]
  swd["sw-dock"]

  isp --- fw
  fw --- dmz
  fw --- vpn
  fw --- core
  core --- servers
  core --- swo
  core --- swf
  core --- swd
```

The drawing is [design/topology.svg](design/topology.svg). The source is [design/topology.drawio](design/topology.drawio). The legend is [templates/diagram-legend.md](templates/diagram-legend.md).

## Addressing

Every client and server VLAN is a /24, mask `255.255.255.0`. The third octet matches the VLAN number. DHCP for the client VLANs comes from `dc01`. Gateways are the core. The full table, with reservations, is in [design/network-design.md](design/network-design.md).

| VLAN | Name | Subnet | Gateway | Purpose |
| --- | --- | --- | --- | --- |
| 10 | Management | 10.20.10.0/24 | 10.20.10.1 | Switches and APs. No DHCP |
| 20 | Servers | 10.20.20.0/24 | 10.20.20.1 | DC, files, logs, NVR, PBX |
| 30 | Office | 10.20.30.0/24 | 10.20.30.1 | Office and dock PCs |
| 40 | Scanners | 10.20.40.0/24 | 10.20.40.1 | Handhelds |
| 50 | Corp Wi-Fi | 10.20.50.0/24 | 10.20.50.1 | Staff laptops |
| 60 | Guest | 10.20.60.0/24 | 10.20.60.1 | Guest Wi-Fi, public DNS |
| 70 | Cameras | 10.20.70.0/24 | 10.20.70.1 | CCTV. No internet |
| 80 | Printers | 10.20.80.0/24 | 10.20.80.1 | Printers and label printers |
| 90 | Voice | 10.20.90.0/24 | 10.20.90.1 | Phones |
| 100 | DMZ | 10.20.100.0/24 | 10.20.100.1 on fw01 | Optional portal. Not on the core |

Transit between the firewall and the core is `10.20.1.0/30`. The VPN pool is `10.200.0.0/24`, outside `10.20.0.0/16`.

## How I use the runbook

[runbook/troubleshooting.md](runbook/troubleshooting.md) is organized by symptom: no address, no internet, DNS, duplicate IP, slow, VPN, printer, VLAN to VLAN, scanner, camera, phone, and SSH.

1. Match the report to a heading. Do not pick a cause first.
2. Start at the first check. Link, then VLAN, then address, then gateway, then name, then the path.
3. Write the ticket with [runbook/ticket-template.md](runbook/ticket-template.md) as you go. Paste what the command printed.
4. Change one thing. Put it back if it was not the fault.

The sheets in [labs/](labs/) are the same faults, broken on purpose, plus a DHCP capture. [build/build-guide.md](build/build-guide.md) is the order I build in. [build/hardening-checklist.md](build/hardening-checklist.md) is the list I tick on the gear.

The scripts in [scripts/](scripts/) are read-only. They write a timestamped report with the address, a gateway ping, a DNS lookup, and a traceroute. They do not log into the switches.

## Where the rest of it is

| Path | What it is |
| --- | --- |
| [design/network-design.md](design/network-design.md) | VLANs, IP plan, wireless, PoE, uplinks, directory, ACL matrix |
| [design/security.md](design/security.md) | Segmentation, rule rationale, hardening, management plane, logging, threat model |
| [design/verification.md](design/verification.md) | Checks, with space for session output |
| [configs/](configs/) | IOS for the core and the three access switches, pfSense checklist, optional 802.1X |
| [templates/](templates/) | Port map, asset inventory, change record, diagram legend |
| [labs/](labs/) | Fault-injection sheets |

## Known limits

One firewall, one core. I am not running CARP or a second core. 802.1X is designed and is not in the base paste. Voice is its own VLAN, and I am not applying a QoS policy. Packet Tracer cannot host the Windows domain or share a cable with the pfSense VM. The [build guide](build/build-guide.md) splits those on purpose.

## Tools

Packet Tracer or GNS3 for the switches, pfSense CE, a Windows Server evaluation for the domain, a syslog listener on `log01`, Wireshark, and a Windows and a Linux client for the diagnostic scripts. I write a version number down when I install it. I do not keep a version in this file that I have not checked.

## How this write-up was organized

An AI assistant helped me organize this documentation. The design is the lab I use. Captures in the verification file and the lab sheets are pasted from sessions. I do not fill those sections with output that did not come from the gear.

## Lab fault log

When something breaks I record it here. An entry needs the command output from that session. I do not write an entry from memory of a lab I did not run.

### 1

- What broke:
- How I found it:
- How I fixed it:

### 2

- What broke:
- How I found it:
- How I fixed it:

### 3

- What broke:
- How I found it:
- How I fixed it:
