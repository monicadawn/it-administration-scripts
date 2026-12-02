<#
.SYNOPSIS
    Preview or add trusted senders to one Exchange Online mailbox.
.DESCRIPTION
    Requires an existing Exchange Online PowerShell connection. Takes one mailbox
    and one or more explicit email addresses or domains. Preview is the default;
    -Apply requests changes with confirmation. Existing entries are retained.
.NOTES
    Trusting senders can increase exposure to unwanted or spoofed email. Verify
    sender identity and organizational policy. Review Microsoft documentation and
    test with a non-production mailbox. This does not select all mailboxes.
.EXAMPLE
    .\Add-MailboxSafeSender.ps1 -Mailbox 'MAILBOX@EXAMPLE.COM' -Sender 'sender.example.org'
#>
[CmdletBinding(SupportsShouldProcess=$true, ConfirmImpact='High')]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Mailbox,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Sender,
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
if ($Mailbox -match '(?i)EXAMPLE\.COM' -or $Sender -contains 'sender.example.org') { throw 'Replace the example mailbox and sender with verified values.' }
if (-not (Get-Command Get-EXOMailbox -ErrorAction SilentlyContinue)) { throw 'Connect to Exchange Online before running this script.' }
$resolved = Get-EXOMailbox -Identity $Mailbox -ErrorAction Stop
if (-not $resolved.PrimarySmtpAddress) { throw 'Mailbox could not be resolved.' }
$target = [string]$resolved.PrimarySmtpAddress
Write-Host "Mailbox: $target"
Write-Host "Senders: $($Sender -join ', ')"
if (-not $Apply) { Write-Host 'Preview only. Use -Apply after verifying the entries.'; return }
if ($PSCmdlet.ShouldProcess($target, "Add trusted senders: $($Sender -join ', ')")) {
    Set-MailboxJunkEmailConfiguration -Identity $target -TrustedSendersAndDomains @{Add=$Sender} -ErrorAction Stop
    Write-Host 'Change submitted. Verify the safe senders list.'
}
