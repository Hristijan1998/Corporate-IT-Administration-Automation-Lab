# Corporate IT Administration & Automation Lab

A PowerShell 7 portfolio project for Windows endpoint inventory, network troubleshooting, basic security configuration auditing, and repeatable reporting.

## Features

- Windows hardware and OS inventory
- Disk capacity and network configuration summary
- Network adapter, gateway, DNS, and TCP port 443 checks
- Read-only Windows Firewall, selected service, and Microsoft Defender status audit
- CSV reports and append-only text logs
- One orchestration script to run the modules
- Documentation and manual smoke-test guidance

## Requirements

- Windows 10/11
- PowerShell 7 recommended
- Network access for DNS and external TCP checks
- Some security details may require an elevated PowerShell session

No virtual machine is required for the initial version.

## Quick start

Open PowerShell 7 and move into the project folder:

```powershell
Set-Location "$HOME\Corporate-IT-Administration-Automation-Lab\scripts"
```

Run the complete assessment:

```powershell
.\Invoke-ITAssessment.ps1
```

Run individual modules:

```powershell
.\Get-SystemInventory.ps1
.\Test-NetworkConnectivity.ps1
.\Get-SecurityAudit.ps1
```

Skip a module during a full run:

```powershell
.\Invoke-ITAssessment.ps1 -SkipSecurity
```

## Output

Reports are saved in `reports/`:

- `system-inventory.csv`
- `network-diagnostics.csv`
- `security-audit.csv`

Logs are saved in `logs/`:

- `network-diagnostics.log`
- `security-audit.log`
- `assessment-run.log`

## Safety

The scripts are designed to inspect and report. They do not intentionally change firewall rules, Windows services, or network configuration. Always review scripts before using them on other computers. Do not publish sensitive host or network details in a public repository.

## Project structure

```text
Corporate-IT-Administration-Automation-Lab/
├── scripts/
├── reports/
├── logs/
├── docs/
├── tests/
├── .gitignore
└── README.md
```

## Roadmap

- Add Pester unit tests if Pester is installed
- Add optional HTML summary report
- Add authorized remote endpoint inventory
- Add GitHub Actions static checks for PowerShell scripts
