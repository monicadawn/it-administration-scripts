# PURPOSE: Add one email alias to an existing Exchange Online mailbox.
# FIRST: Run Connect-Exchange.ps1 in this same PowerShell window.
# EDIT: Replace both example addresses below.
# RUN: .\Add-EmailAlias.ps1
# EFFECT: Adds an alias immediately, keeping the primary address and existing aliases.
# NOTES: The alias domain must belong to your tenant and the address must be available.
# NOTES: This is for cloud-managed mailboxes; use your source directory for synced addresses.
# NOTES: Does not enable sending from aliases or create a separate mailbox.
# PRIVACY: Keep populated copies and command output out of the public repository.

$Mailbox = 'mailbox@example.com'
$Alias = 'alias@example.com'

if ($Mailbox -like '*@example.com' -or $Alias -like '*@example.com') {
    throw 'Replace both example addresses before running.'
}

Get-Mailbox -Identity $Mailbox -ErrorAction Stop | Out-Null
Set-Mailbox -Identity $Mailbox -EmailAddresses @{Add="smtp:$Alias"} -ErrorAction Stop

# Show the primary address and aliases so you can verify the result.
Get-Mailbox -Identity $Mailbox -ErrorAction Stop |
    Format-List DisplayName, PrimarySmtpAddress, EmailAddresses
