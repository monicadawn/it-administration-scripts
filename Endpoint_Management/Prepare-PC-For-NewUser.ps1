<#
.SYNOPSIS
    Reviews a Windows device before it is assigned to a new user.
.DESCRIPTION
    Shows Windows edition, Entra join status, and local profiles for review.
    This version does not remove profiles, change sign-in settings, run scheduled
    tasks, delete files, or restart the device. It does not accept passwords.
.NOTES
    Requires Windows PowerShell 5.1 and appropriate access to device information.
    Profile paths can contain usernames. Review output before sharing.
    Back up user data and verify the new user can sign in before any cleanup.
.EXAMPLE
    .\Prepare-PC-For-NewUser.ps1 -NewUserEmail 'EMAIL@ADDRESS.COM'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$NewUserEmail
)
Write-Host "Reviewing device for: $NewUserEmail"
try {
    $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
    Write-Host "Windows edition: $($os.Caption)"
} catch { Write-Warning "Could not determine Windows edition: $($_.Exception.Message)" }
try {
    $dsreg = & "$env:SystemRoot\System32\dsregcmd.exe" /status 2>&1
    if ($LASTEXITCODE -ne 0) { throw "dsregcmd exited with code $LASTEXITCODE" }
    $join = $dsreg | Select-String 'AzureAdJoined\s*:' | Select-Object -First 1
    if ($join) { Write-Host ($join.Line.Trim()) } else { Write-Warning 'Entra join status was not found; verify manually.' }
} catch { Write-Warning "Could not check Entra join status: $($_.Exception.Message)" }
Write-Host 'Local user profiles (review only):'
Get-CimInstance -ClassName Win32_UserProfile -ErrorAction Stop |
    Select-Object LocalPath, SID, Loaded, Special
Write-Host 'No changes were made. Confirm data backup and access before removing any profile.'
