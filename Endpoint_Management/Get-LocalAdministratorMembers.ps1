<#
.SYNOPSIS
    Lists members of the built-in Windows Administrators group.
.DESCRIPTION
    Resolves the built-in group by its well-known SID, then reads membership.
    Does not add or remove users or change passwords.
.NOTES
    Requirements: Windows PowerShell 5.1 and the LocalAccounts module.
    Run elevated if needed. Output can identify users and domains; review before
    sharing. Test in your environment before broad use.
.EXAMPLE
    .\Get-LocalAdministratorMembers.ps1
#>
[CmdletBinding()]
param()

try {
    $group = Get-LocalGroup -SID 'S-1-5-32-544' -ErrorAction Stop
    Get-LocalGroupMember -Group $group -ErrorAction Stop |
        Select-Object Name, ObjectClass, PrincipalSource
} catch {
    Write-Error ("Could not read local administrator membership: {0}" -f $_.Exception.Message)
}
