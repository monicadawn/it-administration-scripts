# PURPOSE: Allow sending from aliases and show From for one mailbox in Outlook on the web.
# FIRST: Run Connect-Exchange.ps1 in the same PowerShell window.
# EDIT: Replace the mailbox and its existing alias below.
# RUN: .\Enable-AliasSending.ps1
# SCOPE: SendFromAliasEnabled affects the WHOLE TENANT, not just this mailbox.
# SCOPE: AlwaysShowFrom is changed only for the mailbox below.
# NOTES: Does not add an alias, change the primary address, or set a default sender.
# OUTLOOK: Select the alias under Addresses to send from in web settings if available.
# OUTLOOK: In classic Outlook, show Options > From and select/enter the alias manually.
# NOTES: The web preference is not a classic Outlook desktop configuration setting.
# NOTES: Allow up to 60 minutes for the tenant setting to take effect.
# NOTES: Changes are separate; an error does not roll back earlier successful changes.
# PRIVACY: Keep your populated copy private. No passwords are needed in this file.

$Mailbox = 'mailbox@example.com'
$Alias = 'alias@example.com'

if ($Mailbox -like '*@example.com' -or $Alias -like '*@example.com') {
    throw 'Replace both example addresses before running.'
}

# Verify the alias belongs to this mailbox before changing settings.
$MailboxDetails = Get-Mailbox -Identity $Mailbox -ErrorAction Stop
if (@($MailboxDetails.EmailAddresses | ForEach-Object { $_.ToString() }) -notcontains "smtp:$Alias") {
    throw 'The alias is not on this mailbox. Add it first using Add-EmailAlias.ps1.'
}

# Display the current values before applying changes.
Get-OrganizationConfig -ErrorAction Stop | Format-List SendFromAliasEnabled
Get-MailboxMessageConfiguration -Identity $Mailbox -ErrorAction Stop |
    Format-List AlwaysShowFrom

# Enable alias sending for the organization, and show From for this mailbox on the web.
Set-OrganizationConfig -SendFromAliasEnabled $true -ErrorAction Stop
Set-MailboxMessageConfiguration -Identity $Mailbox -AlwaysShowFrom $true -ErrorAction Stop

# Verify the saved values.
Get-OrganizationConfig -ErrorAction Stop | Format-List SendFromAliasEnabled
Get-MailboxMessageConfiguration -Identity $Mailbox -ErrorAction Stop |
    Format-List AlwaysShowFrom
Write-Host "Next: open Outlook, choose the From field, and select or enter $Alias."
