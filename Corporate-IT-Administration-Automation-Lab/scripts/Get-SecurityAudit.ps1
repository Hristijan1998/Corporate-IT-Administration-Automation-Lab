$ErrorActionPreference = "Continue"

$ProjectPath = Split-Path -Parent $PSScriptRoot
$ReportPath = Join-Path $ProjectPath "reports"
$LogPath = Join-Path $ProjectPath "logs"
New-Item -Path $ReportPath, $LogPath -ItemType Directory -Force | Out-Null

$Results = [System.Collections.Generic.List[object]]::new()

function Add-AuditResult {
    param(
        [string]$Check,
        [string]$Status,
        [string]$Details
    )

    $Results.Add([PSCustomObject]@{
        Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Computer  = $env:COMPUTERNAME
        Check     = $Check
        Status    = $Status
        Details   = $Details
    })
}

try {
    $FirewallProfiles = @(Get-NetFirewallProfile -ErrorAction Stop)
    foreach ($Profile in $FirewallProfiles) {
        $Status = if ($Profile.Enabled) { "PASS" } else { "WARNING" }
        Add-AuditResult -Check "Firewall: $($Profile.Name)" -Status $Status `
            -Details "Enabled: $($Profile.Enabled)"
    }
} catch {
    Add-AuditResult -Check "Windows Firewall profiles" -Status "WARNING" `
        -Details "Could not read firewall profiles: $($_.Exception.Message)"
}

$ServiceNames = @("WinDefend", "wuauserv", "EventLog", "LanmanWorkstation")
foreach ($ServiceName in $ServiceNames) {
    try {
        $Service = Get-Service -Name $ServiceName -ErrorAction Stop
        $Status = if ($Service.Status -eq "Running") { "PASS" } else { "INFO" }
        Add-AuditResult -Check "Service: $ServiceName" -Status $Status `
            -Details "Status: $($Service.Status); StartType: $($Service.StartType)"
    } catch {
        Add-AuditResult -Check "Service: $ServiceName" -Status "INFO" `
            -Details "Service not found or access unavailable"
    }
}

try {
    $Defender = Get-MpComputerStatus -ErrorAction Stop
    $AntivirusStatus = if ($Defender.AntivirusEnabled) { "PASS" } else { "WARNING" }
    Add-AuditResult -Check "Microsoft Defender Antivirus" -Status $AntivirusStatus `
        -Details "Antivirus enabled: $($Defender.AntivirusEnabled); Real-time protection: $($Defender.RealTimeProtectionEnabled)"
} catch {
    Add-AuditResult -Check "Microsoft Defender Antivirus" -Status "INFO" `
        -Details "Defender status could not be queried on this device/session"
}

$ReportFile = Join-Path $ReportPath "security-audit.csv"
$LogFile = Join-Path $LogPath "security-audit.log"
$Results | Export-Csv -Path $ReportFile -NoTypeInformation -Encoding UTF8

$Results | ForEach-Object {
    "{0} | {1} | {2} | {3}" -f `
        $_.Timestamp, $_.Check, $_.Status, $_.Details
} | Add-Content -Path $LogFile -Encoding UTF8

$Results | Format-Table -AutoSize
Write-Host "Security audit report saved to $ReportFile" -ForegroundColor Green
Write-Host "Audit is read-only; it does not change firewall or service settings." -ForegroundColor Yellow
