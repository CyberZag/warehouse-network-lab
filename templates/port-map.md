Lab, not production.

# Port map

This is the port map for the warehouse lab. The "Seen MAC" and "Checked" columns are for a session. I leave them empty in the repo until I have read them off the switch.

Core uplinks use the GNS3 names. The Packet Tracer stand-ins are in the build guide.

## core01

| Port | To | VLAN or mode | Address | Seen MAC | Checked |
| --- | --- | --- | --- | --- | --- |
| Gi1/0/1 | fw01 | routed | 10.20.1.2/30 | | |
| Gi1/0/2-3 | sw-office Po1 | trunk, native 999 | n/a | | |
| Gi1/0/4-5 | sw-floor Po1 | trunk, native 999 | n/a | | |
| Gi1/0/6-7 | sw-dock Po1 | trunk, native 999 | n/a | | |
| Gi1/0/8 | dc01 | 20 access | 10.20.20.10 | | |
| Gi1/0/9 | file01 | 20 access | 10.20.20.11 | | |
| Gi1/0/10 | log01 | 20 access | 10.20.20.12 | | |
| Gi1/0/11 | nvr01 | 20 access | 10.20.20.13 | | |
| Gi1/0/12 | pbx01 | 20 access, shut if unused | 10.20.20.14 | | |
| Gi1/0/13-24 | unused | shut | | | |

## sw-office (10.20.10.11)

| Port | To | VLAN | Seen MAC | Checked |
| --- | --- | --- | --- | --- |
| Gi0/1-2 | core Po1 | trunk, native 999 | | |
| Fa0/1 | admin01, voice 90 | 30 | | |
| Fa0/2 | user01, voice 90 | 30 | | |
| Fa0/3-6 | office PCs, voice 90 | 30 | | |
| Fa0/7 | printer01 | 80 | | |
| Fa0/8 | unused | 999, shut | | |
| Fa0/9 | ap-office | trunk 10, 40, 50, 60 | | |
| Fa0/10 | spare AP | trunk, shut | | |
| Fa0/11 | cam-office | 70 | | |
| Fa0/12-24 | unused | 999, shut | | |

## sw-floor (10.20.10.12)

| Port | To | VLAN | Seen MAC | Checked |
| --- | --- | --- | --- | --- |
| Gi0/1-2 | core Po2 | trunk, native 999 | | |
| Fa0/1-4 | scanner docks | 40 | | |
| Fa0/5 | label-floor | 80 | | |
| Fa0/6 | spare label port | 80, shut | | |
| Fa0/7-8 | unused | 999, shut | | |
| Fa0/9 | ap-floor-1 | trunk 10, 40, 50, 60 | | |
| Fa0/10 | ap-floor-2 | trunk 10, 40, 50, 60 | | |
| Fa0/11-14 | floor cameras | 70 | | |
| Fa0/15-24 | unused | 999, shut | | |

## sw-dock (10.20.10.13)

| Port | To | VLAN | Seen MAC | Checked |
| --- | --- | --- | --- | --- |
| Gi0/1-2 | core Po3 | trunk, native 999 | | |
| Fa0/1 | dock01, voice 90 | 30 | | |
| Fa0/2 | second dock PC, voice 90 | 30 | | |
| Fa0/3 | label-dock | 80 | | |
| Fa0/4-6 | dock cameras | 70 | | |
| Fa0/7 | ap-dock | trunk 10, 40, 50, 60 | | |
| Fa0/8-24 | unused | 999, shut | | |
