$ErrorActionPreference = "Stop"

$ProjectPath = Split-Path -Parent $PSScriptRoot
$ReportPath = Join-Path $ProjectPath "reports"
New-Item -Path $ReportPath -ItemType Directory -Force | Out-Null

$Computer = Get-CimInstance Win32_ComputerSystem
$OperatingSystem = Get-CimInstance Win32_OperatingSystem
$Processor = Get-CimInstance Win32_Processor | Select-Object -First 1
$MemoryGB = [math]::Round($Computer.TotalPhysicalMemory / 1GB, 2)
$Disks = @(Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3")

$DiskSummary = foreach ($Disk in $Disks) {
    $FreePercent = if ($Disk.Size -gt 0) {
        [math]::Round(($Disk.FreeSpace / $Disk.Size) * 100, 2)
    } else {
        0
    }

    "{0} Free: {1} GB / {2} GB ({3}%)" -f `
        $Disk.DeviceID,
        [math]::Round($Disk.FreeSpace / 1GB, 2),
        [math]::Round($Disk.Size / 1GB, 2),
        $FreePercent
}
$DiskSummary = $DiskSummary -join "; "

$Network = Get-NetIPConfiguration |
    Where-Object { $_.IPv4Address -and $_.NetAdapter.Status -eq "Up" } |
    Select-Object -First 1

$IPAddresses = if ($Network) {
    ($Network.IPv4Address | ForEach-Object { $_.IPAddress }) -join ", "
} else { "Not detected" }

$Gateway = if ($Network -and $Network.IPv4DefaultGateway) {
    $Network.IPv4DefaultGateway.NextHop -join ", "
} else { "Not detected" }

$DNS = if ($Network -and $Network.DNSServer) {
    $Network.DNSServer.ServerAddresses -join ", "
} else { "Not detected" }

$Inventory = [PSCustomObject]@{
    ScanDate        = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Hostname        = $Computer.Name
    Manufacturer    = $Computer.Manufacturer
    Model           = $Computer.Model
    OperatingSystem = $OperatingSystem.Caption
    WindowsVersion  = $OperatingSystem.Version
    BuildNumber     = $OperatingSystem.BuildNumber
    Processor       = $Processor.Name.Trim()
    LogicalCores    = $Processor.NumberOfLogicalProcessors
    RAM_GB          = $MemoryGB
    LastBoot        = $OperatingSystem.LastBootUpTime
    Disks           = $DiskSummary
    IPv4Address     = $IPAddresses
    DefaultGateway  = $Gateway
    DNSServers      = $DNS
}

$OutputFile = Join-Path $ReportPath "system-inventory.csv"
$Inventory | Export-Csv -Path $OutputFile -NoTypeInformation -Encoding UTF8
$Inventory | Format-List
Write-Host "Inventory report saved to $OutputFile" -ForegroundColor Green
