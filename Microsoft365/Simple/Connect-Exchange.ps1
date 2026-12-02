# PURPOSE: Sign in to Microsoft Exchange Online using your administrator account.
# FIRST TIME: Run Install-Module ExchangeOnlineManagement -Scope CurrentUser
# EDIT: Replace admin@example.com below with your administrator sign-in email.
# RUN: .\Connect-Exchange.ps1 and complete the Microsoft sign-in and MFA prompts.
# NEXT: Keep this PowerShell window open for the alias and delegation scripts.
# PRIVACY: Never put passwords in this file. Keep your edited copy private.

$AdminEmail = 'admin@example.com'

if ($AdminEmail -like '*@example.com') {
    throw 'Replace admin@example.com with your administrator sign-in email.'
}

Import-Module ExchangeOnlineManagement -ErrorAction Stop
Connect-ExchangeOnline -UserPrincipalName $AdminEmail -ShowBanner:$false -ErrorAction Stop
Get-ConnectionInformation | Select-Object UserPrincipalName, State, TenantID
