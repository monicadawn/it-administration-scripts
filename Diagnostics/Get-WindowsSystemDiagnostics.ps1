<#
.SYNOPSIS
    Collects recent Windows diagnostic events.
.DESCRIPTION
    Reads selected Windows event logs and returns events for troubleshooting.
    Does not change system settings. Event messages may contain sensitive data.
.NOTES
    Requirements: Windows PowerShell 5.1 or later. Run elevated for full access.
    Review output before sharing. Test in your environment before broad use.
.EXAMPLE
    .\Get-WindowsSystemDiagnostics.ps1 -MaxEvents 50
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 1000)]
    [int]$MaxEvents = 50
)

$queries = @(
    @{ Name = 'System errors'; Filter = @{ LogName = 'System'; Level = 1, 2 } },
    @{ Name = 'Disk events'; Filter = @{ LogName = 'System'; ProviderName = 'disk' } },
    @{ Name = 'NTFS events'; Filter = @{ LogName = 'System'; ProviderName = 'Ntfs' } },
    @{ Name = 'Hardware events'; Filter = @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-WHEA-Logger' } },
    @{ Name = 'Application crashes'; Filter = @{ LogName = 'Application'; Id = 1000, 1002 } }
)
foreach ($query in $queries) {
    try {
        Get-WinEvent -FilterHashtable $query.Filter -MaxEvents $MaxEvents -ErrorAction Stop |
            Select-Object @{Name='Category'; Expression={ $query.Name }}, TimeCreated, Id, ProviderName, Message
    } catch {
        Write-Warning ("Unable to retrieve {0}: {1}" -f $query.Name, $_.Exception.Message)
    }
}
