# Windows PowerShell 5.1, run in the signed-in user's interactive session.
# Reads an IT-approved local JSON notice; never downloads or executes remote code.
param([Parameter(Mandatory)][string]$NoticePath)
$ErrorActionPreference='Stop'
if(-not [Environment]::UserInteractive -or [Diagnostics.Process]::GetCurrentProcess().SessionId -eq 0){throw 'Interactive user session required'}
$n=Get-Content -LiteralPath $NoticePath -Raw | ConvertFrom-Json
if($n.eventId -notmatch '^[A-Za-z0-9._-]{1,100}$' -or $n.status -notin @('Investigating','Identified','Monitoring','Resolved')){throw 'Invalid notice'}
foreach($key in 'service','message','action'){
 if($n.$key -isnot [string] -or [string]::IsNullOrWhiteSpace($n.$key) -or $n.$key.Length -gt 400){throw "Invalid $key"}
}
$expiry=[datetimeoffset]::ParseExact($n.expiresUtc,'yyyy-MM-ddTHH:mm:ssZ',[cultureinfo]::InvariantCulture,[Globalization.DateTimeStyles]::AssumeUniversal)
if($expiry -le [datetimeoffset]::UtcNow){Write-Output 'Expired';return}
$state=Join-Path $env:LOCALAPPDATA 'ITOutageNotices'
New-Item -ItemType Directory -Path $state -Force | Out-Null
$marker=Join-Path $state ($n.eventId+'.seen')
try{$claim=[IO.File]::Open($marker,[IO.FileMode]::CreateNew);$claim.Dispose()}catch [IO.IOException]{if(Test-Path -LiteralPath $marker){Write-Output 'Already displayed or attempted';return};throw}
try {
 $shell=New-Object -ComObject WScript.Shell
 $body="$($n.service) - $($n.status)`n`n$($n.message)`n`n$($n.action)"
 $null=$shell.Popup($body,30,'IT Service Notice',64)
 Write-Output 'Popup attempted'
}catch{Remove-Item -LiteralPath $marker -Force;throw}
