[CmdletBinding()]
param(
    [switch]$SkipInventory,
    [switch]$SkipNetwork,
    [switch]$SkipSecurity
)

$ErrorActionPreference = "Continue"
$ProjectPath = Split-Path -Parent $PSScriptRoot
$LogPath = Join-Path $ProjectPath "logs"
New-Item -Path $LogPath -ItemType Directory -Force | Out-Null
$RunLog = Join-Path $LogPath "assessment-run.log"

function Write-RunLog {
    param([string]$Message, [string]$Level = "INFO")
    $Line = "{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    Add-Content -Path $RunLog -Value $Line -Encoding UTF8
    Write-Host $Line
}

$Tasks = @(
    @{ Name = "System inventory"; File = "Get-SystemInventory.ps1"; Skip = [bool]$SkipInventory },
    @{ Name = "Network diagnostics"; File = "Test-NetworkConnectivity.ps1"; Skip = [bool]$SkipNetwork },
    @{ Name = "Security audit"; File = "Get-SecurityAudit.ps1"; Skip = [bool]$SkipSecurity }
)

Write-RunLog "Starting IT assessment on $env:COMPUTERNAME"

foreach ($Task in $Tasks) {
    if ($Task.Skip) {
        Write-RunLog "Skipping $($Task.Name)" "INFO"
        continue
    }

    $ScriptPath = Join-Path $PSScriptRoot $Task.File
    if (-not (Test-Path $ScriptPath)) {
        Write-RunLog "Script not found: $ScriptPath" "ERROR"
        continue
    }

    try {
        Write-RunLog "Starting $($Task.Name)"
        & $ScriptPath
        if ($?) {
            Write-RunLog "Finished $($Task.Name)"
        } else {
            Write-RunLog "$($Task.Name) returned a non-success status; review its output" "WARNING"
        }
    } catch {
        Write-RunLog "$($Task.Name) failed: $($_.Exception.Message)" "ERROR"
    }
}

Write-RunLog "IT assessment run completed"
Write-Host "Run log saved to $RunLog" -ForegroundColor Green
