Lab, not production.

# Small-office network lab

Practice lab for Zagros Saeedi, for junior IT and network support. The office is fictional (`contoso.local`). I will build it myself in Cisco Packet Tracer or GNS3, and in pfSense on VirtualBox.

Status: in progress. Design, configs and runbook are written; lab results will be added after I build it.

The exercise sheets and the diagnostic scripts are in the repo. The sheets have an empty My results section. Nothing here is a screenshot or a measured result from a lab I have run.

## Overview

The plan is a 20-person office split into staff, guest, server, printer, and management networks, with DHCP, DNS, routing between those networks, a firewall that keeps guests off the office machines, and a remote-access VPN on pfSense. Packet Tracer (or GNS3) is the switched network. pfSense in VirtualBox is the firewall and the VPN. They do not share a cable. Joining them is an optional later step in GNS3.

The design, the example configs, and the runbook are the plan. They are not a record of a network I have already stood up. If you ask me to walk through this before the results sections are filled in, the honest answer is that the plan is written and the build is not done.

## Skills this lab is for

After I have built it and can explain every step, this is the work it lines up with. It is help-desk and network-tech work, not a claim that I have run this for a company.

- Put staff PCs, the guest network, printers, servers, and the gear we manage on separate networks, and say which port is on which one.
- Hand out addresses with DHCP, and keep a fixed address for a known PC, a server, and a printer.
- Make a name such as `printer01.contoso.local` resolve, and tell a timeout apart from a name that is not on the server.
- Let staff reach the servers and the printers, and keep the guest network off those machines.
- Follow a "no internet" call from the cable and the link light up through the address, the gateway, DNS, and the path off the network.
- Set up a lab firewall and a VPN a home PC can connect to, and tell "the tunnel did not come up" apart from "the tunnel is up and the office does not answer."
- Write the ticket with the commands and the output, so the next person can see what was checked.

## How to use the runbook

The runbook is [runbook/troubleshooting.md](runbook/troubleshooting.md). The headings are symptoms.

1. Match what the user said to a heading. Do not pick a cause first.
2. Start at the first check in that section. The checks go from the cable and the link light up through the VLAN, the address, the gateway, DNS, and the path.
3. Run the command and compare it with the healthy and failed examples. Those examples show what the commands look like. They are not output from this lab.
4. Write the ticket as you go, using [runbook/ticket-template.md](runbook/ticket-template.md). Paste the commands and the output you got. Include the last check that passed and the first one that failed.
5. Change one thing. If it does not help, put it back before you change something else.

The sheets in [labs/](labs/) are the same symptoms with one thing broken on purpose. Fill in My results when you do the sheet. Do not copy the runbook examples into it.

The read-only scripts in [scripts/](scripts/) collect the PC checks (address, gateway ping, DNS lookup, traceroute) into a timestamped file. They do not log into the switch or the firewall. How to run them is in [scripts/README.md](scripts/README.md).

## Topology

```mermaid
flowchart TB
  isp["Lab ISP 172.16.1.1"]
  fw["pfSense fw01"]
  vpn["VPN clients 10.200.0.0/24"]
  rtr["R1 router-on-a-stick"]
  sw["SW1"]
  staff["Staff VLAN 10"]
  guest["Guest VLAN 20"]
  servers["Servers VLAN 30"]
  printers["Printers VLAN 40"]
  mgmt["Management VLAN 99"]

  isp --- fw
  fw --- vpn
  fw --- rtr
  rtr --- sw
  sw --- staff
  sw --- guest
  sw --- servers
  sw --- printers
  sw --- mgmt
```

## Addressing plan

| VLAN | Name | Subnet | Gateway | DHCP |
| --- | --- | --- | --- | --- |
| 10 | Staff | 10.10.10.0/24 | 10.10.10.1 | .50 to .200, reservations for admin01 and user01 |
| 20 | Guest | 10.10.20.0/24 | 10.10.20.1 | .50 to .200, public DNS, no reservations |
| 30 | Servers | 10.10.30.0/24 | 10.10.30.1 | small pool, dns01 and file01 reserved |
| 40 | Printers | 10.10.40.0/24 | 10.10.40.1 | small pool, two printers reserved |
| 99 | Management | 10.10.99.0/24 | 10.10.99.1 | none, static only |

The transit link between pfSense and the router is 10.10.1.0/30 (10.10.1.1 and 10.10.1.2). The VPN pool is 10.200.0.0/24, which does not overlap the office. The full plan, including DNS names, firewall rules, and why a /24 was used, is in [design/network-design.md](design/network-design.md).

## What is in this repo

| Path | What it is |
| --- | --- |
| [design/network-design.md](design/network-design.md) | VLANs, IP plan, DHCP, DNS, routing, VPN, guest rules, build order |
| [design/verification.md](design/verification.md) | Commands to run after the build. The output blocks are empty |
| [configs/](configs/) | Example Cisco IOS configs and the pfSense checklist. Lab only |
| [runbook/troubleshooting.md](runbook/troubleshooting.md) | Troubleshooting by symptom |
| [runbook/ticket-template.md](runbook/ticket-template.md) | Ticket format |
| [scripts/](scripts/) | Read-only diagnostic scripts for Windows and Linux |
| [labs/](labs/) | Break-and-fix sheets, plus a DHCP capture sheet |

## Build, in short

1. Read the design.
2. Build the Cisco part from [configs/switch-ios.txt](configs/switch-ios.txt) and [configs/router-ios.txt](configs/router-ios.txt). Test staff-to-server, then guest-to-server (that ping should fail).
3. Build pfSense from [configs/pfsense-checklist.md](configs/pfsense-checklist.md). Test a staff lease, guest isolation, and one VPN session.
4. Do the sheets in [labs/](labs/). Fill in My results.
5. Paste real command output into [design/verification.md](design/verification.md).

There is no internet path inside Packet Tracer alone. A failed ping to a public address there is expected. Write that down instead of calling it a fault.

## Verification

The commands for each step are in [design/verification.md](design/verification.md). Output is blank until I run them. I will not paste the examples from the runbook into that file.

## Troubleshooting log

The five injected faults are labs [02](labs/02-wrong-gateway.md) (wrong gateway), [03](labs/03-dhcp-pool-exhausted.md) (DHCP pool exhausted), [04](labs/04-duplicate-ip.md) (duplicate IP), [05](labs/05-dns-not-resolving.md) (DNS server missing), and [06](labs/06-wrong-vlan.md) (wrong VLAN on a port). The log is the My results section on each sheet. Those sections are empty until I do the work. The other sheets cover a missing address, a slow port, the VPN, the printer, a VLAN missing from the trunk, and a DHCP capture.

## Tools

Free tools. I will write the version here after I install each one.

- Cisco Packet Tracer, or GNS3 with an IOS image I am allowed to use. Version:
- VirtualBox. Version:
- pfSense CE. Version:
- Wireshark. Version:
- Windows and Linux, for the diagnostic scripts.

## How this repo was written

An AI assistant in Cursor drafted the design, the example configs, the runbook, the exercise sheets, and the diagnostic scripts. I wanted a plan and a checklist before I build. I have not built the lab yet. Screenshots, command output, My results, and the notes below are mine to write after I configure the devices and run the commands. Until those sections have my output in them, this repo is a plan, not proof of the work.

## What broke and how I fixed it

I will add at least three real entries after I build the lab. Each one has to be something that actually failed, with the command output that showed it. Empty entries do not count, and I will not fill them from a lab I have not run.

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

## What I would do differently

Not written yet. I will fill this in after the build, from the choices I would change once I have done the work.

## Resume

No resume line yet. I will not add one until I have built the lab, run it, filled in the results myself, and can explain every step.
