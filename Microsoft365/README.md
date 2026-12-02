# Exchange Online mailbox examples

These PowerShell examples require the ExchangeOnlineManagement module, an authenticated Exchange Online session, and an appropriately authorized administrator. Use fictional values when sharing examples. Neither script stores credentials or automatically selects every mailbox.

## Connect

```powershell
Install-Module ExchangeOnlineManagement -Scope CurrentUser
Connect-ExchangeOnline
```

## Mailbox delegation

`Grant-MailboxDelegation.ps1` previews selected Full Access and Send As permissions for one mailbox and one delegate. Replace the example addresses with actual approved recipients. Review existing allow and deny entries before using `-Apply`. Full Access and Send As are separate operations, and a failure may leave only one grant in place. Verify both afterward. Automapping defaults to off; specify `-AutoMapping` when needed for Full Access.

```powershell
.\Grant-MailboxDelegation.ps1 -Mailbox 'MAILBOX@EXAMPLE.COM' -Delegate 'USER@EXAMPLE.COM' -FullAccess -SendAs
```

See [Microsoft's recipient permissions guidance](https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-permissions-for-recipients).

## Safe senders

`Add-MailboxSafeSender.ps1` previews adding verified senders or domains to one mailbox. Add `-Apply` to request the change after review. Safe-sender entries affect junk email handling; confirm organizational policy first.

```powershell
.\Add-MailboxSafeSender.ps1 -Mailbox 'MAILBOX@EXAMPLE.COM' -Sender 'sender.example.org'
```

See [Microsoft's safe sender documentation](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-mailboxjunkemailconfiguration).

Test in a non-production tenant or with test mailboxes first. The scripts have not been tested in a live Exchange tenant.
