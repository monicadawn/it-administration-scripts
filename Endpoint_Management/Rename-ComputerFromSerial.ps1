<#
.SYNOPSIS
    Previews or applies a computer name based on BIOS serial number.
.DESCRIPTION
    Uses a user-specified prefix and initials, then fits the name within 15
    characters. It previews by default. Apply requires -Apply and confirmation.
    This changes the computer name and requires a separate restart to take effect.
.NOTES
    Windows PowerShell 5.1 or later; administrator rights are required to apply.
    Serial truncation can produce duplicate names. Verify uniqueness and directory
    policies first. Test in a non-production environment before broader use.
.EXAMPLE
    .\Rename-ComputerFromSerial.ps1 -Prefix 'PC' -Initials 'AB'
.EXAMPLE
    .\Rename-ComputerFromSerial.ps1 -Prefix 'PC' -Initials 'AB' -Apply
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z][A-Za-z0-9]{0,3}$')]
    [string]$Prefix,
    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z0-9]{1,4}$')]
    [string]$Initials,
    [switch]$Apply
)
$serial = (Get-CimInstance -ClassName Win32_BIOS -ErrorAction Stop).SerialNumber
$serial = ([string]$serial) -replace '[^A-Za-z0-9]', ''
if ([string]::IsNullOrWhiteSpace($serial)) { throw 'No usable BIOS serial number was found.' }
$prefix = $Prefix.ToUpperInvariant()
$suffix = '-' + $Initials.ToUpperInvariant()
$maxSerialLength = 15 - $prefix.Length - $suffix.Length
if ($maxSerialLength -lt 1) { throw 'Prefix and initials leave no space for the serial number.' }
if ($serial.Length -gt $maxSerialLength) {
    Write-Warning 'Serial number will be truncated. Check name uniqueness before applying.'
    $serial = $serial.Substring($serial.Length - $maxSerialLength)
}
$newName = $prefix + $serial + $suffix
[pscustomobject]@{ CurrentName = $env:COMPUTERNAME; ProposedName = $newName; RestartRequired = $true }
if (-not $Apply) { Write-Host 'Preview only. Use -Apply to request the rename.'; return }
if ($env:COMPUTERNAME -ieq $newName) { Write-Host 'The computer already has this name.'; return }
if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Rename computer to $newName")) {
    Rename-Computer -NewName $newName -ErrorAction Stop
    Write-Host 'Rename requested. Restart the computer separately after confirming it is safe.'
}
