<#
.SYNOPSIS
    Lists locally installed Chrome and Edge extensions for the current user.
.DESCRIPTION
    Reads extension manifests in the current user's browser profiles. Names that
    use browser localization tokens may be shown as tokens. Browsers may have
    installed extensions that are disabled; this script does not report state.
.NOTES
    Requirements: Windows PowerShell 5.1 or later. No changes are made.
    Profile names and extension information may be sensitive. Review output
    before sharing and test in your environment before broad use.
.EXAMPLE
    .\Get-BrowserExtensions.ps1
#>
[CmdletBinding()]
param()

$roots = @(
    @{ Browser = 'Chrome'; Path = (Join-Path $env:LOCALAPPDATA 'Google\Chrome\User Data') },
    @{ Browser = 'Edge'; Path = (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\User Data') }
)
foreach ($root in $roots) {
    if (-not (Test-Path -LiteralPath $root.Path)) { continue }
    foreach ($profile in Get-ChildItem -LiteralPath $root.Path -Directory -ErrorAction SilentlyContinue) {
        $extensions = Join-Path $profile.FullName 'Extensions'
        if (-not (Test-Path -LiteralPath $extensions)) { continue }
        foreach ($extension in Get-ChildItem -LiteralPath $extensions -Directory -ErrorAction SilentlyContinue) {
            foreach ($version in Get-ChildItem -LiteralPath $extension.FullName -Directory -ErrorAction SilentlyContinue) {
                $manifest = Join-Path $version.FullName 'manifest.json'
                if (-not (Test-Path -LiteralPath $manifest)) { continue }
                try {
                    $data = Get-Content -LiteralPath $manifest -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                    [pscustomobject]@{
                        Browser = $root.Browser
                        Profile = $profile.Name
                        Name = $data.name
                        Version = $data.version
                        ExtensionId = $extension.Name
                    }
                } catch {
                    Write-Warning ("Could not read manifest for extension {0}." -f $extension.Name)
                }
            }
        }
    }
}
