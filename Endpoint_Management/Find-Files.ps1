<#
.SYNOPSIS
    Searches a selected folder for files matching a name pattern.
.DESCRIPTION
    Searches recursively and returns file paths, sizes, and modification dates.
    It does not modify files. Access-denied warnings may indicate incomplete results.
.NOTES
    Windows PowerShell 5.1 or later. Search only locations you are authorized to access.
    Paths in the output can contain sensitive information. Review before sharing.
.EXAMPLE
    .\Find-Files.ps1 -Path 'C:\Users\Example\Documents' -Name '*invoice*'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$Path,
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$Name
)
if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
    throw 'The supplied path is not an accessible directory.'
}
Get-ChildItem -LiteralPath $Path -Recurse -File -Filter $Name -ErrorAction Continue |
    Select-Object FullName, Length, LastWriteTime
