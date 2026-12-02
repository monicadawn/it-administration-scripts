<#
.SYNOPSIS
    Checks DNS resolution and TCP connectivity to a specified service.
.DESCRIPTION
    Resolves the supplied host and tests a single TCP port. Generates network
    traffic to the specified host; it does not change network settings.
.NOTES
    Requires Windows PowerShell 5.1 and the DnsClient and NetTCPIP modules.
    Use only with systems you are authorized to test. Results can reveal network
    addresses and should be reviewed before sharing.
.EXAMPLE
    .\Test-WebServiceConnectivity.ps1 -ComputerName 'example.com' -Port 443
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$ComputerName,
    [ValidateRange(1, 65535)]
    [int]$Port = 443
)
try {
    $dns = @(Resolve-DnsName -Name $ComputerName -ErrorAction Stop |
        Where-Object { $_.IPAddress } | Select-Object -ExpandProperty IPAddress -Unique)
} catch {
    Write-Warning ("DNS lookup failed: {0}" -f $_.Exception.Message)
    $dns = @()
}
try {
    $test = Test-NetConnection -ComputerName $ComputerName -Port $Port -WarningAction SilentlyContinue -ErrorAction Stop
    [pscustomobject]@{
        ComputerName = $ComputerName
        Port = $Port
        ResolvedAddresses = $dns -join ', '
        RemoteAddress = [string]$test.RemoteAddress
        TcpTestSucceeded = $test.TcpTestSucceeded
    }
} catch {
    Write-Error ("Connection test failed: {0}" -f $_.Exception.Message)
}
