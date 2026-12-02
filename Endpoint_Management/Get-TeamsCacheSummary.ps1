<#
.SYNOPSIS
    Checks whether common Teams cache locations exist for the current user.
.DESCRIPTION
    Reports locations and file sizes without changing or removing files.
    Teams may use additional or different locations depending on version.
.NOTES
    Requires Windows PowerShell 5.1 or later. Folder paths may contain user names;
    review output before sharing. File sizes may be incomplete if access is denied
    or files change while the script is running.
.EXAMPLE
    .\Get-TeamsCacheSummary.ps1
#>
[CmdletBinding()]
param()
$paths = @(
    @{ Name = 'New Teams local cache'; Path = (Join-Path $env:LOCALAPPDATA 'Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams') },
    @{ Name = 'Classic Teams data'; Path = (Join-Path $env:APPDATA 'Microsoft\Teams') }
)
foreach ($item in $paths) {
    $exists = Test-Path -LiteralPath $item.Path
    $files = @()
    if ($exists) { $files = @(Get-ChildItem -LiteralPath $item.Path -File -Recurse -ErrorAction Continue) }
    $size = ($files | Measure-Object -Property Length -Sum).Sum
    [pscustomobject]@{ Name = $item.Name; Path = $item.Path; Exists = $exists; FileCount = $files.Count; ApproximateBytes = [long]$size }
}
