# IT administration scripts

PowerShell examples for Windows diagnostics and endpoint administration. These examples are based on practical IT troubleshooting tasks and are written to avoid organization-specific settings.

## Scripts

- `Diagnostics/Get-WindowsSystemDiagnostics.ps1`: Collect selected Windows events for troubleshooting.
- `Endpoint_Management/Get-BrowserExtensions.ps1`: List Chrome and Edge extension manifests for the current user.
- `Endpoint_Management/Get-LocalAdministratorMembers.ps1`: List members of the built-in Administrators group without changing membership.

Each script starts with notes on its purpose, requirements, effects, and an example. Run them on Windows in PowerShell 5.1 or later. Some information may require an elevated session.

Review scripts and test on a non-production device before broader use. Diagnostic output can contain computer names, accounts, or other sensitive information. Review it before sharing. No credentials or tenant-specific values are required by these examples.

The companion [Windows crash diagnostics](https://github.com/monicadawn/windows-crash-diagnostics) repository contains a separate crash report collector.
