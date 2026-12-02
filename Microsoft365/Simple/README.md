# Simple Exchange Online tasks

Short scripts with editable values at the top. These are new examples reviewed against Microsoft documentation, not tested against a live tenant.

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

## Allow sending from aliases and show From

[Enable-AliasSending.ps1](Enable-AliasSending.ps1) enables sending from aliases for the **entire Exchange Online tenant**, then sets **Always show From** for the selected mailbox in Outlook on the web. It does not change the primary email address or set a default sender.

1. Connect using `Connect-Exchange.ps1`.
2. Make sure the alias already exists, using `Add-EmailAlias.ps1` if needed.
3. Edit the mailbox and alias in a private copy of `Enable-AliasSending.ps1`.
4. Run `.\Enable-AliasSending.ps1`. The script applies changes immediately and displays the before/after settings.
5. Allow up to 60 minutes for alias sending to take effect, then reopen Outlook.

### Select the alias in Outlook

- **Outlook on the web:** Open Settings > Mail > Compose and reply (labels may vary). Under **Addresses to send from**, select the alias if that list is available and save. Create a message and select the alias in **From**; if needed, use **Other email address**.
- **New Outlook:** Check Settings > Mail > Compose and reply for **Always show From**, then choose the alias in a new message. Available controls vary by build.
- **Classic Outlook:** Create a message, choose **Options > From**, then use the From dropdown or **Other email address** to enter the alias. The script's web setting does not configure classic Outlook.
- **Shared mailbox aliases:** Microsoft's current guidance supports sending through Outlook on the web using **Open another mailbox**, with appropriate delegation. It does not support shared-mailbox alias sending in the Outlook desktop client.

Enabling the tenant setting does not automatically check every alias in every client's From list. The user still selects the sending address. Send a test message and confirm the recipient sees the intended address. Tenant domain restrictions and mail flow policies still apply.

The script was reviewed against Microsoft documentation, not run against a live tenant. The commands are independent; if the mailbox preference fails, alias sending may already be enabled.

References:
- [Microsoft Exchange team's alias sending guidance](https://techcommunity.microsoft.com/blog/exchange/sending-from-email-aliases-%E2%80%93-general-availability/4562543)
- [Outlook on the web mailbox preferences](https://learn.microsoft.com/en-us/powershell/module/exchangepowershell/set-mailboxmessageconfiguration)

## Finish

```powershell
Disconnect-ExchangeOnline -Confirm:$false
```

The scripts reject unchanged example.com placeholders. Your account needs permission to perform the selected task. Do not upload populated copies, screenshots of account details, or command output.

## Microsoft references

- [Connect to Exchange Online](https://learn.microsoft.com/powershell/exchange/connect-to-exchange-online-powershell)
- [Add mailbox email addresses](https://learn.microsoft.com/exchange/recipients-in-exchange-online/manage-user-mailboxes/add-or-remove-email-addresses)
- [Manage mailbox permissions](https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-permissions-for-recipients)
