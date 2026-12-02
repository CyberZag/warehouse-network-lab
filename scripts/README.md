# Diagnostic scripts

Lab, not production.

Two read-only scripts collect the same four checks into a timestamped text file:

1. IP configuration
2. Ping of the default gateway
3. A DNS lookup
4. A traceroute

`net-diag.ps1` is for Windows. `net-diag.sh` is for Linux. They do not release a DHCP lease, flush the DNS cache, or change routes. Run them from the PC that has the problem, not from the router.

Exit code 0 means the report file was written. It does not mean the network is healthy. Read the report. A failed ping is recorded there on purpose.

The default lookup name is `example.com`, which is a documentation name, so the script works before `corp.contoso.local` exists. When the lab DNS server is up, pass `dc01.corp.contoso.local`.

Reports are written to a `reports/` directory under the current directory. That directory is listed in `.gitignore` because a report contains addresses from the machine you ran it on. Copy a report into a ticket, or into a lab sheet, when you want to keep it.

## Windows

From the repo folder, in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\net-diag.ps1
```

Look up a lab name, and choose the folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\net-diag.ps1 -DnsName dc01.corp.contoso.local -OutputDirectory .\reports
```

If you would rather allow local scripts for your user instead of bypassing the policy once:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
.\scripts\net-diag.ps1
```

The script uses `ipconfig.exe`, `ping.exe`, `nslookup.exe`, and `tracert.exe`, plus `Get-NetRoute` for the gateway. It needs Windows PowerShell 5.1 or PowerShell 7 on Windows.

## Linux

```bash
chmod +x scripts/net-diag.sh
./scripts/net-diag.sh
./scripts/net-diag.sh -n dc01.corp.contoso.local -o reports
```

Help:

```bash
./scripts/net-diag.sh -h
```

The script uses `ip`, `ping`, and `nslookup` when they are installed. If `nslookup` is missing it tries `dig`, then `getent hosts`. If `traceroute` is missing it tries `tracepath`. On Ubuntu those tools come from `iproute2` (usually already installed), `iputils-ping`, `bind9-dnsutils`, and `traceroute` or `iputils-tracepath`.

`ping -W 2` waits two seconds per probe. That flag is the iputils ping used on Linux.

## What a report contains

The file name looks like `net-diag-20261212-093015.txt`. The time is when the script started. Sections, in order:

- IP configuration (`ipconfig /all` on Windows, `ip addr` and `ip route` on Linux)
- The default gateway it selected, and the route it read
- Four pings to that gateway
- The DNS lookup, including `/etc/resolv.conf` on Linux when it is readable
- A numeric traceroute, at most 10 hops, so a broken DNS name does not make the trace look slow

There is no sample report in this repo. Run the script and use the file it writes.

## What this does not do

- It does not log into the switch, the router, or pfSense.
- It does not scan the network.
- It does not check a printer port or a VPN. Those steps are in the runbook, because they depend on which thing is broken.
