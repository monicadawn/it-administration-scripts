# PURPOSE: Add the configured trusted domains to every mailbox returned by Get-Mailbox.
# SETUP: Install/import ExchangeOnlineManagement and replace the example domains below.
# RUN: Run this file in PowerShell and sign in with an authorized Exchange administrator account.
# SCOPE: Tenant-wide mailbox changes are applied immediately; there is no preview switch.
# NOTES: Trust only domains your organization has approved for junk email handling.
# NOTES: The commented OR line is an alternative for user mailboxes only, not a required extra step.
# PRIVACY: The domains are fictional examples. Keep your actual sender list and output private.
# REVIEW: Original commands and scope retained; not executed against a live tenant here.

Connect-ExchangeOnline

$Domains = @(
"sender1.example.com",
"sender2.example.com",
"sender3.example.com",
"sender4.example.com",
"sender5.example.com",
"sender6.example.com",
"sender7.example.com",
"sender8.example.com",
"sender9.example.com",
"sender10.example.com",
"sender11.example.com"
)

Get-Mailbox -ResultSize Unlimited | ForEach-Object {
    Set-MailboxJunkEmailConfiguration $_.UserPrincipalName `
    -TrustedSendersAndDomains @{Add=$Domains}
}



#OR


#$All = Get-Mailbox -RecipientTypeDetails UserMailbox -ResultSize Unlimited; $All | foreach {Set-MailboxJunkEmailConfiguration $_.Name -TrustedSendersAndDomains @{Add="sender8.example.com"}}