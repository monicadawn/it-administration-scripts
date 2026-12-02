# IT administration scripts

PowerShell examples for Windows diagnostics and endpoint administration. These examples are based on practical IT troubleshooting tasks and are written to avoid organization-specific settings.

## Quick start: everyday Exchange tasks

[Simple Exchange scripts](Microsoft365/Simple/README.md): connect to your account, add an email alias, or give user 1, user 2, user 3 and others mailbox access. Edit the example emails in a private copy, connect once, then run the task you need.

## Teams presence reporting

[Teams presence setup and reporting](Microsoft365/Teams-Presence/README.md) documents Entra permissions, Azure collection and the original weekly report. Includes [manual Cloud Shell downloads](Microsoft365/Teams-Presence/DOWNLOAD.md) for raw detail and Excel reports when email delivery fails.

## Scripts

- `Diagnostics/Get-WindowsSystemDiagnostics.ps1`: Collect selected Windows events for troubleshooting.
- `Endpoint_Management/Get-BrowserExtensions.ps1`: List Chrome and Edge extension manifests for the current user.
- `Endpoint_Management/Get-LocalAdministratorMembers.ps1`: List members of the built-in Administrators group without changing membership.
- `Endpoint_Management/Prepare-PC-For-NewUser.ps1`: Review Windows and user profiles before reassigning a device; makes no changes.
- `Endpoint_Management/Find-Files.ps1`: Search an explicitly selected folder for matching files.
- `Endpoint_Management/Rename-ComputerFromSerial.ps1`: Preview a serial-based computer name and optionally apply it with confirmation.
- `Diagnostics/Test-WebServiceConnectivity.ps1`: Resolve a supplied hostname and test a TCP port.

- `Microsoft365/Grant-MailboxDelegation.ps1`: Preview or grant Full Access and Send As to one delegate.
- `Microsoft365/Add-MailboxSafeSender.ps1`: Preview or add trusted senders to one mailbox.
- `Microsoft365/Get-EntraUserSummary.ps1`: Read selected properties for one Entra user.
- `Endpoint_Management/Get-TeamsCacheSummary.ps1`: Read Teams cache locations and approximate sizes.
- [Exchange Online setup and safety notes](Microsoft365/README.md).

Each script starts with notes on its purpose, requirements, effects, and an example. Run them on Windows in PowerShell 5.1 or later. Some information may require an elevated session.

Review scripts and test on a non-production device before broader use. Diagnostic output can contain computer names, accounts, or other sensitive information. Review it before sharing. No credentials or tenant-specific values are required by these examples.

The companion [Windows crash diagnostics](https://github.com/monicadawn/windows-crash-diagnostics) repository contains a separate crash report collector.

