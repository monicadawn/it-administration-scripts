# PURPOSE: Give the listed users Full Access and Send As for one mailbox.
# FIRST: Run Connect-Exchange.ps1 in this same PowerShell window.
# EDIT: Replace the mailbox and user1/user2/user3 example email addresses below.
# EDIT: Add or remove user lines as needed; keep one quoted email per line.
# RUN: .\Add-MailboxDelegates.ps1
# EFFECT: Applies permissions immediately. Full Access allows reading/managing mail.
# EFFECT: Send As allows sending as this mailbox. Outlook automapping is enabled.
# NOTES: Targets existing individual users and a user/shared mailbox, not Microsoft 365 groups.
# NOTES: This is a simple grant script, not a permission reconciliation tool.
# NOTES: Review existing allow/deny permissions first. It does not remove deny entries.
# NOTES: If a command fails, earlier changes remain. Review output before retrying.
# PRIVACY: Keep populated copies and command output out of the public repository.

$Mailbox = 'mailbox@example.com'
$Users = @(
    'user1@example.com'
    'user2@example.com'
    'user3@example.com'
)

if (-not $Users.Count -or ($Mailbox -like '*@example.com') -or
    ($Users | Where-Object { $_ -like '*@example.com' })) {
    throw 'Replace the example addresses and list at least one user.'
}

# Resolve all addresses before starting the permission changes.
Get-Mailbox -Identity $Mailbox -ErrorAction Stop | Out-Null
foreach ($User in $Users) {
    Get-Recipient -Identity $User -ErrorAction Stop | Out-Null
}

foreach ($User in ($Users | Sort-Object -Unique)) {
    Write-Host "Adding mailbox permissions for $User"
    Add-MailboxPermission -Identity $Mailbox -User $User -AccessRights FullAccess -InheritanceType All -AutoMapping $true -Confirm:$false -ErrorAction Stop | Out-Null
    Add-RecipientPermission -Identity $Mailbox -Trustee $User -AccessRights SendAs -Confirm:$false -ErrorAction Stop | Out-Null

    # Show both permission entries for review.
    Get-MailboxPermission -Identity $Mailbox -User $User -ErrorAction Stop |
        Format-Table User, AccessRights, Deny, IsInherited
    Get-RecipientPermission -Identity $Mailbox -Trustee $User -ErrorAction Stop |
        Format-Table Trustee, AccessRights, AccessControlType
}
