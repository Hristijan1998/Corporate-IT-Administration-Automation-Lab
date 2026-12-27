$ErrorActionPreference = "Continue"

$ProjectPath = Split-Path -Parent $PSScriptRoot
$ReportPath = Join-Path $ProjectPath "reports"
$LogPath = Join-Path $ProjectPath "logs"
New-Item -Path $ReportPath, $LogPath -ItemType Directory -Force | Out-Null

$Results = [System.Collections.Generic.List[object]]::new()

function Add-NetworkResult {
    param(
        [string]$Check,
        [string]$Status,
        [string]$Target,
        [string]$Details
    )

    $Results.Add([PSCustomObject]@{
        Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Computer  = $env:COMPUTERNAME
        Check     = $Check
        Status    = $Status
        Target    = $Target
        Details   = $Details
    })
}

$Adapters = @(Get-NetAdapter -ErrorAction SilentlyContinue |
    Where-Object { $_.Status -eq "Up" })

if ($Adapters.Count -gt 0) {
    Add-NetworkResult -Check "Active network adapter" -Status "PASS" `
        -Target ($Adapters.Name -join ", ") `
        -Details ("Active adapters found: " + $Adapters.Count)
} else {
    Add-NetworkResult -Check "Active network adapter" -Status "FAIL" `
        -Target "Local computer" -Details "No active network adapter detected"
}

$Configurations = @(Get-NetIPConfiguration -ErrorAction SilentlyContinue |
    Where-Object { $_.IPv4Address -and $_.NetAdapter.Status -eq "Up" })
$Configuration = $Configurations | Select-Object -First 1

if ($Configuration) {
    $IP = ($Configuration.IPv4Address | ForEach-Object IPAddress) -join ", "
    Add-NetworkResult -Check "IPv4 configuration" -Status "PASS" `
        -Target $Configuration.InterfaceAlias -Details "IPv4: $IP"

    if ($Configuration.IPv4DefaultGateway) {
        $Gateway = $Configuration.IPv4DefaultGateway.NextHop | Select-Object -First 1
        $GatewayReachable = Test-Connection -ComputerName $Gateway -Count 2 -Quiet `
            -ErrorAction SilentlyContinue

        $GatewayStatus = if ($GatewayReachable) { "PASS" } else { "WARNING" }
        Add-NetworkResult -Check "Default gateway ping" -Status $GatewayStatus `
            -Target $Gateway -Details "Ping response: $GatewayReachable"
    } else {
        Add-NetworkResult -Check "Default gateway" -Status "WARNING" `
            -Target "Local network" -Details "No IPv4 default gateway detected"
    }
} else {
    Add-NetworkResult -Check "IPv4 configuration" -Status "FAIL" `
        -Target "Local computer" -Details "No active adapter with IPv4 address detected"
}

$DnsName = "example.com"
try {
    $DnsResults = @(Resolve-DnsName -Name $DnsName -Type A -ErrorAction Stop)
    $Addresses = ($DnsResults | Where-Object { $_.IPAddress } |
        ForEach-Object IPAddress) -join ", "

    Add-NetworkResult -Check "DNS resolution" -Status "PASS" `
        -Target $DnsName -Details "Resolved IPv4 address(es): $Addresses"
} catch {
    Add-NetworkResult -Check "DNS resolution" -Status "WARNING" `
        -Target $DnsName -Details $_.Exception.Message
}

$TcpTarget = "example.com"
try {
    $TcpResult = Test-NetConnection -ComputerName $TcpTarget -Port 443 `
        -InformationLevel Detailed -WarningAction SilentlyContinue
    $TcpStatus = if ($TcpResult.TcpTestSucceeded) { "PASS" } else { "WARNING" }

    Add-NetworkResult -Check "TCP port 443" -Status $TcpStatus `
        -Target "$TcpTarget`:443" `
        -Details "TCP connection succeeded: $($TcpResult.TcpTestSucceeded)"
} catch {
    Add-NetworkResult -Check "TCP port 443" -Status "WARNING" `
        -Target "$TcpTarget`:443" -Details $_.Exception.Message
}

$ReportFile = Join-Path $ReportPath "network-diagnostics.csv"
$LogFile = Join-Path $LogPath "network-diagnostics.log"
$Results | Export-Csv -Path $ReportFile -NoTypeInformation -Encoding UTF8

$Results | ForEach-Object {
    "{0} | {1} | {2} | {3} | {4}" -f `
        $_.Timestamp, $_.Check, $_.Status, $_.Target, $_.Details
} | Add-Content -Path $LogFile -Encoding UTF8

$Results | Format-Table -AutoSize
Write-Host "Network report saved to $ReportFile" -ForegroundColor Green
