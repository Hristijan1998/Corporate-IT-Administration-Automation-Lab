# Testing

These are safe manual smoke tests for the project scripts.

1. Run the scripts from PowerShell 7 on Windows.
2. Confirm that the expected CSV files are created under `reports`.
3. Open the CSV files and verify that each row has a timestamp, check name, status, and details.
4. For network tests, a `WARNING` may mean ICMP is blocked, DNS is unavailable, or the network restricts the target. It does not automatically prove the computer is broken.
5. The security audit is read-only. Review results before drawing conclusions.

## Suggested smoke-test commands

```powershell
Test-Path ..\reports\system-inventory.csv
Test-Path ..\reports\network-diagnostics.csv
Test-Path ..\reports\security-audit.csv
```

These checks confirm file existence, not whether every test passed.
