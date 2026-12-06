# Read-only tenant service health export. No emails or tenant changes.
param([Parameter(Mandatory)][string]$OutputPath,[switch]$ManagedIdentity)
$ErrorActionPreference='Stop'
Import-Module Microsoft.Graph.Authentication
Import-Module Microsoft.Graph.Devices.ServiceAnnouncement
if(Test-Path -LiteralPath $OutputPath){throw 'Output already exists'}
try {
 if($ManagedIdentity){Connect-MgGraph -Identity -NoWelcome | Out-Null}
 else{Connect-MgGraph -Scopes 'ServiceHealth.Read.All' -ContextScope Process -NoWelcome | Out-Null}
 $issues=@(Get-MgServiceAnnouncementIssue -All | ForEach-Object {
  [ordered]@{id=$_.Id;service=$_.Service;title=$_.Title;status=[string]$_.Status;classification=[string]$_.Classification;isResolved=$_.IsResolved;lastModifiedDateTime=$_.LastModifiedDateTime}
 })
 ConvertTo-Json -InputObject $issues -Depth 5 | Set-Content -LiteralPath $OutputPath -Encoding utf8
} finally {Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null}
