# Project Architecture

## Overview

The project is a local, read-only Windows administration toolkit built with PowerShell 7.

## Components

- `Get-SystemInventory.ps1`: collects hardware, operating system, storage, and network configuration data.
- `Test-NetworkConnectivity.ps1`: checks active adapters, IPv4 configuration, gateway response, DNS resolution, and TCP 443 connectivity.
- `Get-SecurityAudit.ps1`: reads Windows Firewall profile status, selected service states, and Microsoft Defender status when available.
- `Invoke-ITAssessment.ps1`: orchestrates the scripts and writes a run log.

## Data flow

1. The operator launches the main script.
2. Each module runs independently.
3. Modules save CSV reports to `reports/`.
4. Modules append diagnostic messages to `logs/`.
5. The operator reviews reports and decides what remediation is appropriate.

## Safety and limitations

- The scripts do not intentionally modify firewall settings, services, or network configuration.
- Run in a normal PowerShell 7 session first; some security information may be unavailable without elevation.
- A failed ping may be caused by ICMP filtering.
- External DNS or TCP tests depend on network access and local policy.
- Results are diagnostic indicators, not a guarantee of security or system health.
- Review scripts before running them on other machines.
