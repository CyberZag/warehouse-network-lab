#Requires -Version 5.1
<#
.SYNOPSIS
    Collect a read-only network diagnostic report.

.DESCRIPTION
    Writes IP configuration, a gateway ping, a DNS lookup, and a traceroute
    to a timestamped text file. Does not release a DHCP lease, flush DNS,
    or change routes. A failed ping is written into the report. The script
    still exits 0 when the file is written.

    Targets Windows PowerShell 5.1 and PowerShell 7 on Windows. The lookup
    and trace commands are the Windows programs ipconfig, ping, nslookup,
    and tracert.

.PARAMETER DnsName
    Name to resolve. The default is example.com, a documentation name, so
    the script works before corp.contoso.local exists.

.PARAMETER TraceTarget
    Traceroute target. Defaults to DnsName when omitted.

.PARAMETER OutputDirectory
    Folder for the report. The default is "reports" under the current
    directory.

.EXAMPLE
    .\net-diag.ps1

.EXAMPLE
    .\net-diag.ps1 -DnsName dc01.corp.contoso.local -OutputDirectory C:\lab\reports

.NOTES
    Lab, not production. Read-only.
#>
[CmdletBinding()]
param(
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$DnsName = 'example.com',

    [Parameter()]
    [string]$TraceTarget,

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$OutputDirectory = 'reports'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Continue'

function Add-ReportText {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Text,

        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    [System.IO.File]::AppendAllText(
        $Path,
        ($Text + [System.Environment]::NewLine)
    )
}

function Invoke-ReportedCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Title,

        [Parameter(Mandatory = $true)]
        [string[]]$Command,

        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    Add-ReportText -Text '' -Path $Path
    Add-ReportText -Text ('--- ' + $Title + ' ---') -Path $Path
    Add-ReportText -Text ('+ ' + ($Command -join ' ')) -Path $Path

    $output = $null
    try {
        if ($Command.Count -eq 1) {
            $output = & $Command[0] 2>&1
        }
        else {
            $arguments = @($Command[1..($Command.Count - 1)])
            $output = & $Command[0] @arguments 2>&1
        }
    }
    catch {
        Add-ReportText -Text ('Command failed: ' + $_.Exception.Message) -Path $Path
        return
    }

    if ($null -eq $output) {
        Add-ReportText -Text '(no output)' -Path $Path
    }
    else {
        foreach ($item in @($output)) {
            if ($item -is [System.Management.Automation.ErrorRecord]) {
                Add-ReportText -Text ($item.ToString()) -Path $Path
            }
            else {
                Add-ReportText -Text ([string]$item) -Path $Path
            }
        }
    }

    Add-ReportText -Text ('Exit code: ' + $LASTEXITCODE) -Path $Path
}

if ([string]::IsNullOrWhiteSpace($TraceTarget)) {
    $TraceTarget = $DnsName
}

try {
    if (-not (Test-Path -LiteralPath $OutputDirectory)) {
        New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
    }
}
catch {
    Write-Error -Message ('Could not create output directory: ' + $_.Exception.Message)
    exit 1
}

$resolvedDirectory = (Resolve-Path -LiteralPath $OutputDirectory).Path
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$reportPath = Join-Path -Path $resolvedDirectory -ChildPath ('net-diag-' + $stamp + '.txt')

try {
    Add-ReportText -Text 'Warehouse network lab diagnostic report' -Path $reportPath
    Add-ReportText -Text 'Lab, not production. Read-only. IPv4 lab checks.' -Path $reportPath
    Add-ReportText -Text ('Started: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss K')) -Path $reportPath
    Add-ReportText -Text ('Computer: ' + $env:COMPUTERNAME) -Path $reportPath

    Add-ReportText -Text '' -Path $reportPath
    Add-ReportText -Text '===== IP configuration =====' -Path $reportPath
    Invoke-ReportedCommand -Title 'ipconfig /all' -Command @('ipconfig.exe', '/all') -Path $reportPath

    Add-ReportText -Text '' -Path $reportPath
    Add-ReportText -Text '===== Default gateway =====' -Path $reportPath

    $gateway = $null
    try {
        $defaultRoutes = @(
            Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop
        )
        if ($defaultRoutes.Count -gt 0) {
            $routeTable = $defaultRoutes |
                Format-Table -Property DestinationPrefix, NextHop, RouteMetric, InterfaceAlias -AutoSize |
                Out-String
            Add-ReportText -Text $routeTable.TrimEnd() -Path $reportPath
            $chosen = $defaultRoutes | Sort-Object -Property RouteMetric | Select-Object -First 1
            $gateway = [string]$chosen.NextHop
        }
        else {
            Add-ReportText -Text 'No IPv4 default route was returned.' -Path $reportPath
        }
    }
    catch {
        Add-ReportText -Text ('Could not read the routing table: ' + $_.Exception.Message) -Path $reportPath
    }

    if ([string]::IsNullOrWhiteSpace($gateway) -or $gateway -eq '0.0.0.0') {
        $gateway = $null
        Add-ReportText -Text 'Gateway used for the ping: not found' -Path $reportPath
    }
    else {
        Add-ReportText -Text ('Gateway used for the ping: ' + $gateway) -Path $reportPath
    }

    Add-ReportText -Text '' -Path $reportPath
    Add-ReportText -Text '===== Ping default gateway =====' -Path $reportPath
    if ($null -eq $gateway) {
        Add-ReportText -Text 'Skipped. No IPv4 default gateway was found.' -Path $reportPath
    }
    else {
        # -n 4: four probes. -w 2000: wait up to 2000 ms for each reply.
        Invoke-ReportedCommand -Title 'ping gateway' -Command @('ping.exe', '-n', '4', '-w', '2000', $gateway) -Path $reportPath
    }

    Add-ReportText -Text '' -Path $reportPath
    Add-ReportText -Text '===== DNS lookup =====' -Path $reportPath
    Add-ReportText -Text ('Name: ' + $DnsName) -Path $reportPath
    Invoke-ReportedCommand -Title 'nslookup' -Command @('nslookup.exe', $DnsName) -Path $reportPath

    Add-ReportText -Text '' -Path $reportPath
    Add-ReportText -Text '===== Traceroute =====' -Path $reportPath
    Add-ReportText -Text ('Target: ' + $TraceTarget) -Path $reportPath
    Add-ReportText -Text 'Numeric output (-d) so a DNS problem does not stall the trace.' -Path $reportPath
    # -d: do not resolve hop names. -h 10: at most 10 hops. -w 2000: 2000 ms per hop.
    Invoke-ReportedCommand -Title 'tracert' -Command @('tracert.exe', '-d', '-h', '10', '-w', '2000', $TraceTarget) -Path $reportPath

    Add-ReportText -Text '' -Path $reportPath
    Add-ReportText -Text ('Finished: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss K')) -Path $reportPath
    Add-ReportText -Text 'A failed ping or lookup above is a finding. It is not a script failure.' -Path $reportPath
}
catch {
    Write-Error -Message ('Could not write the report: ' + $_.Exception.Message)
    exit 1
}

Write-Output ('Report written to ' + $reportPath)
exit 0
