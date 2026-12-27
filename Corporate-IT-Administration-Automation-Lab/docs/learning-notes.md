# Learning Notes

## PowerShell concepts used

- Variables (`$Name`) store values.
- Cmdlets such as `Get-CimInstance`, `Get-NetIPConfiguration`, and `Get-Service` query Windows.
- `Where-Object` filters objects.
- `foreach` processes each item in a collection.
- `[PSCustomObject]` creates a structured record.
- `Export-Csv` writes records into a spreadsheet-friendly file.
- `try/catch` handles errors that can be caught.
- Functions such as `Add-NetworkResult` reduce repeated code.
- `Join-Path` creates paths without hardcoding separators.
- `Test-Path` checks whether a file or folder exists.

## Status meanings

- `PASS`: the check observed the expected condition.
- `WARNING`: the check could not confirm the expected condition or found a condition worth reviewing.
- `FAIL`: a required local condition was not detected.
- `INFO`: informational result; not necessarily a problem.

## Suggested interview explanation

"I built a PowerShell toolkit that inventories a Windows endpoint, tests basic network connectivity, audits selected firewall and service states, and exports timestamped CSV reports and logs. I separated each function into a script and added an orchestration script, error handling, and documentation. The toolkit is read-only and its results need to be interpreted in context."
