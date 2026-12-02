<#
.SYNOPSIS
    Looks up a single Microsoft Entra user using Microsoft Graph.
.DESCRIPTION
    Reads a user record and returns selected account properties. It signs in
    interactively with the User.Read.All delegated permission; an administrator
    may need to grant consent. It does not change the user or their licenses.
.NOTES
    Requires Windows PowerShell 5.1 or later and Microsoft.Graph.Authentication
    and Microsoft.Graph.Users. Output includes personal information: protect it
    and review before sharing. Only search a tenant you are authorized to access.
    Test in a non-production environment before broad use.
.EXAMPLE
    .\Get-EntraUserSummary.ps1 -UserPrincipalName 'EMAIL@ADDRESS.COM'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$UserPrincipalName
)
Import-Module Microsoft.Graph.Authentication -ErrorAction Stop
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Connect-MgGraph -Scopes 'User.Read.All' -ContextScope Process -NoWelcome -ErrorAction Stop
Get-MgUser -UserId $UserPrincipalName -Property 'displayName,userPrincipalName,accountEnabled,jobTitle,department' -ErrorAction Stop |
    Select-Object DisplayName, UserPrincipalName, AccountEnabled, JobTitle, Department
