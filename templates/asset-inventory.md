Lab, not production.

# Asset inventory

Lab gear only. The address is the one in the design. The serial, the real MAC, and the date I last confirmed it stay blank until I have the device in front of me.

| Name | Role | Area | VLAN | Address | MAC | Switch port | Confirmed |
| --- | --- | --- | --- | --- | --- | --- | --- |
| fw01 | Edge firewall, VPN, DMZ | IT room | transit, DMZ | 10.20.1.1 and 10.20.100.1 | | n/a | |
| core01 | Layer 3 core | IT room | all SVIs | 10.20.x.1 and 10.20.1.2 | | n/a | |
| sw-office | Office access | Office | 10 | 10.20.10.11 | | core Po1 | |
| sw-floor | Floor access | Warehouse floor | 10 | 10.20.10.12 | | core Po2 | |
| sw-dock | Dock access | Loading docks | 10 | 10.20.10.13 | | core Po3 | |
| dc01 | AD DS, DNS, DHCP, NTP | IT room | 20 | 10.20.20.10 | | core server port | |
| file01 | Shares and lab scanner app | IT room | 20 | 10.20.20.11 | | core server port | |
| log01 | Syslog collector | IT room | 20 | 10.20.20.12 | | core server port | |
| nvr01 | Camera recorder | IT room | 20 | 10.20.20.13 | | core server port | |
| pbx01 | Phone system, optional | IT room | 20 | 10.20.20.14 | | core server port | |
| portal01 | DMZ lab host, optional | DMZ | 100 | 10.20.100.10 | | fw01 DMZ | |
| ap-office | AP | Office | 10 | 10.20.10.21 | | sw-office Fa0/9 | |
| ap-floor-1 | AP | Floor | 10 | 10.20.10.22 | | sw-floor Fa0/9 | |
| ap-floor-2 | AP | Floor | 10 | 10.20.10.23 | | sw-floor Fa0/10 | |
| ap-dock | AP | Docks | 10 | 10.20.10.24 | | sw-dock Fa0/7 | |
| admin01 | IT PC | Office | 30 | 10.20.30.10 | | sw-office Fa0/1 | |
| user01 | Staff PC | Office | 30 | 10.20.30.51 | | sw-office Fa0/2 | |
| dock01 | Dock PC | Docks | 30 | 10.20.30.60 | | sw-dock Fa0/1 | |
| scanner01 | Handheld | Floor | 40 | 10.20.40.51 | | Wi-Fi WH-SCAN | |
| printer01 | Office printer | Office | 80 | 10.20.80.10 | | sw-office Fa0/7 | |
| label-floor | Label printer | Floor | 80 | 10.20.80.20 | | sw-floor Fa0/5 | |
| label-dock | Label printer | Docks | 80 | 10.20.80.21 | | sw-dock Fa0/3 | |
| cam-office | Camera | Office | 70 | 10.20.70.10 | | sw-office Fa0/11 | |
| cam-floor-1 | Camera | Floor | 70 | 10.20.70.11 | | sw-floor Fa0/11 | |
| cam-dock-1 | Camera | Docks | 70 | 10.20.70.20 | | sw-dock Fa0/4 | |

Domain: `corp.contoso.local`, same `OU=Corp` tree as [windows-domain-helpdesk-lab](https://github.com/CyberZag/windows-domain-helpdesk-lab). `dc01` is `10.20.20.10` on VLAN 20 and stays in the Domain Controllers container. Role groups `Role-Office`, `Role-Warehouse`, and `Role-VPN` are members of `Res-Share-Office-Modify`, `Res-Share-Warehouse-Modify`, and `Res-VPN-Access`. Scanner identity: `gmsa-wms$`. Admin accounts use the tier suffix (`.t0`, `.t1`, `.t2`). No passwords in this table.
