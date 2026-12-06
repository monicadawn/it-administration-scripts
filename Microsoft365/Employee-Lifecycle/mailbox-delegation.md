# Shared mailbox delegation

Use ExchangeOnlineManagement and appropriately scoped Exchange RBAC. Pilot interactively, then configure app-only authentication or managed identity for approved unattended execution. Microsoft Graph user/group permissions alone do not grant Exchange mailbox delegation.

Read existing direct permissions with Get-MailboxPermission, Get-RecipientPermission and Get-Mailbox (GrantSendOnBehalfTo). Verify employee object identity and mailbox recipient type; separately evaluate group-based access. Only apply approved differences. Example commands for an authorized administrator after review, with privately verified $Mailbox and $Employee:

```powershell
Add-MailboxPermission -Identity $Mailbox -User $Employee -AccessRights FullAccess -InheritanceType All -AutoMapping:$true
Add-RecipientPermission -Identity $Mailbox -Trustee $Employee -AccessRights SendAs -Confirm:$false
Set-Mailbox -Identity $Mailbox -GrantSendOnBehalfTo @{Add=$Employee}
```

Approved removal equivalents:
```powershell
Remove-MailboxPermission -Identity $Mailbox -User $Employee -AccessRights FullAccess -InheritanceType All -Confirm:$false
Remove-RecipientPermission -Identity $Mailbox -Trustee $Employee -AccessRights SendAs -Confirm:$false
Set-Mailbox -Identity $Mailbox -GrantSendOnBehalfTo @{Remove=$Employee}
```

Do not remove unrelated trustees or grant a successor every departing employee permission automatically. Verify each operation and record audit evidence. AutoMapping is not independently observable reliably from standard mailbox permission output; changing it on existing access requires separate review. These commands are references, not a deployed runner.

References: https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-permissions-for-recipients and https://learn.microsoft.com/en-us/powershell/exchange/app-only-auth-powershell-v2
