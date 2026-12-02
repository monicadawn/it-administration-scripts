# Simple Exchange Online tasks

Three short scripts with editable values at the top. These are new examples reviewed against Microsoft documentation, not tested against a live tenant.

## Start here

1. Copy the scripts to a private working folder outside your public Git checkout before entering real addresses.
2. Open PowerShell with a version supported by your ExchangeOnlineManagement module.
3. Install the module once if needed:

```powershell
Install-Module ExchangeOnlineManagement -Scope CurrentUser
```

4. Edit `Connect-Exchange.ps1`, replacing `admin@example.com` with your authorized administrator sign-in email.
5. From the folder containing the scripts, run:

```powershell
.\Connect-Exchange.ps1
```

Complete Microsoft's sign-in and MFA prompts. No password is stored in the script. Check the displayed account and tenant before making changes.

## Add an alias

Edit `Add-EmailAlias.ps1`:

```powershell
$Mailbox = 'mailbox@example.com'
$Alias = 'alias@example.com'
```

Replace both addresses, then run `.\Add-EmailAlias.ps1` in the connected window. The script adds an address without replacing existing addresses or changing the primary address. Use an accepted tenant domain and an unused address. Directory-synchronized addresses may need changes in the source directory. Sending from aliases is a separate setting.

## Add users as mailbox delegates

Edit `Add-MailboxDelegates.ps1` with the mailbox and the users you approve:

```powershell
$Mailbox = 'mailbox@example.com'
$Users = @(
    'user1@example.com'
    'user2@example.com'
    'user3@example.com'
)
```

Add or remove user lines as needed. Replace every example address, then run `.\Add-MailboxDelegates.ps1`.

This grants **Full Access and Send As** to each listed user, with Outlook automapping enabled. It applies immediately and prints the permission entries for review. It does not resolve existing deny permissions. If a command fails, earlier changes are not rolled back. Permission changes may take time to appear in clients.

For the existing workflow that checks for missing grants, see [Set-EXOMailboxDelegates.ps1](../Set-EXOMailboxDelegates.ps1).

## Finish

```powershell
Disconnect-ExchangeOnline -Confirm:$false
```

The scripts reject unchanged example.com placeholders. Your account needs permission to perform the selected task. Do not upload populated copies, screenshots of account details, or command output.

## Microsoft references

- [Connect to Exchange Online](https://learn.microsoft.com/powershell/exchange/connect-to-exchange-online-powershell)
- [Add mailbox email addresses](https://learn.microsoft.com/exchange/recipients-in-exchange-online/manage-user-mailboxes/add-or-remove-email-addresses)
- [Manage mailbox permissions](https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-permissions-for-recipients)
