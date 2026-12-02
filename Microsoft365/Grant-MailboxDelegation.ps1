<#
.SYNOPSIS
    Preview or grant Full Access and Send As on one Exchange Online mailbox.
.DESCRIPTION
    Requires an existing Exchange Online PowerShell connection and administrative
    permissions. Targets one explicitly specified mailbox and delegate. Preview
    is the default. -Apply requests the selected grants with confirmation.
    It does not check existing grants or deny entries; inspect them before use.
    The two grants are separate; one may succeed if the other fails.
.NOTES
    Install and connect ExchangeOnlineManagement before running. Granting access
    exposes mailbox contents or permits sending as the mailbox. Verify the tenant,
    exact recipients, existing permissions, and approval before using -Apply.
    Test with non-production accounts first. No credentials are stored here.
.EXAMPLE
    .\Grant-MailboxDelegation.ps1 -Mailbox 'MAILBOX@EXAMPLE.COM' -Delegate 'USER@EXAMPLE.COM' -FullAccess -SendAs
.EXAMPLE
    .\Grant-MailboxDelegation.ps1 -Mailbox 'MAILBOX@EXAMPLE.COM' -Delegate 'USER@EXAMPLE.COM' -FullAccess -SendAs -Apply
#>
[CmdletBinding(SupportsShouldProcess=$true, ConfirmImpact='High')]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Mailbox,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Delegate,
    [switch]$FullAccess,
    [switch]$SendAs,
    [switch]$AutoMapping,
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
if (-not ($FullAccess -or $SendAs)) { throw 'Select -FullAccess, -SendAs, or both.' }
if ($Mailbox -match '(?i)EXAMPLE\.COM' -or $Delegate -match '(?i)EXAMPLE\.COM') { throw 'Replace example addresses with real, verified targets.' }
foreach ($command in @('Get-EXOMailbox','Get-EXORecipient')) {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) { throw 'Connect to Exchange Online before running this script.' }
}
$resolvedMailbox = Get-EXOMailbox -Identity $Mailbox -ErrorAction Stop
$resolvedDelegate = Get-EXORecipient -Identity $Delegate -ErrorAction Stop
if (-not $resolvedMailbox.PrimarySmtpAddress -or -not $resolvedDelegate.PrimarySmtpAddress) { throw 'Could not resolve both recipients.' }
$m = [string]$resolvedMailbox.PrimarySmtpAddress
$d = [string]$resolvedDelegate.PrimarySmtpAddress
Write-Host "Mailbox: $m | Delegate: $d | Full Access: $FullAccess | Send As: $SendAs | Automapping: $AutoMapping"
if (-not $Apply) { Write-Host 'Preview only. Review current permissions, then use -Apply when ready.'; return }
if ($FullAccess -and $PSCmdlet.ShouldProcess("$m / $d", 'Grant Full Access')) {
    Add-MailboxPermission -Identity $m -User $d -AccessRights FullAccess -InheritanceType All -AutoMapping ([bool]$AutoMapping) -Confirm:$false -ErrorAction Stop | Out-Null
    Write-Host 'Full Access grant submitted. Verify the resulting permissions.'
}
if ($SendAs -and $PSCmdlet.ShouldProcess("$m / $d", 'Grant Send As')) {
    Add-RecipientPermission -Identity $m -Trustee $d -AccessRights SendAs -Confirm:$false -ErrorAction Stop | Out-Null
    Write-Host 'Send As grant submitted. Verify the resulting permissions.'
}
