# Exchange Online mailbox examples

These PowerShell examples require the ExchangeOnlineManagement module, an authenticated Exchange Online session, and an appropriately authorized administrator. Use fictional values when sharing examples. The preview examples below do not store credentials or automatically select every mailbox.

## Simple everyday tasks

Start with [these three short scripts](Simple/README.md) to connect to Exchange, add one alias, or grant Full Access and Send As to a list of users for one mailbox. They use editable example emails and apply changes immediately.

## Original workflows, sanitized copies

These three files preserve the source scripts' commands and behavior. Identifying values were replaced with fictional examples, and notes were added at the beginning. They apply changes immediately, unlike the separate preview examples below.

- [Set-EXOMailboxDelegates.ps1](Set-EXOMailboxDelegates.ps1): Edit the mailbox and delegate arrays. Grants missing Full Access and Send As for every listed combination, with the original permission checks and automapping enabled.
- [Add_Safe_Senders.ps1](Add_Safe_Senders.ps1): Replace the fictional domains. Updates all mailboxes returned by the original query. Review the tenant-wide scope before running.
- [Clear_Outlook_signatures.ps1](Clear_Outlook_signatures.ps1): Attempts a signature backup, removes local signatures and default signature registry values, and force-closes Outlook. Make a separate verified backup first because the original script suppresses copy errors.

Keep populated private copies, signature backups and account-specific output outside this public repository. These copies were reviewed as text, not executed in Windows or Exchange here.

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

## New operations projects

- [Service Health Outage Assistant](Service-Health/README.md): read-only tenant incident collection, change detection and notification setup.
- [Employee Lifecycle](Employee-Lifecycle/README.md): approval-first onboarding, role change and offboarding design.
