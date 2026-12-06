# Reads completed weekly workbooks and creates a separate Excel report.
# Requires Az.Accounts, Az.Storage, ImportExcel. Run with managed identity.
param(
 [Parameter(Mandatory)][string]$StorageAccount,
 [ValidateSet('Weekly','Rolling90','Custom')][string]$Mode='Weekly',
 [string]$EndDate,
 [string]$StartDate
)
$ErrorActionPreference='Stop'
Import-Module Az.Accounts
Import-Module Az.Storage
Import-Module ImportExcel
$tz=[TimeZoneInfo]::FindSystemTimeZoneById('Central Standard Time')
$today=[TimeZoneInfo]::ConvertTimeFromUtc([datetime]::UtcNow,$tz).Date
if($EndDate){$end=[datetime]::ParseExact($EndDate,'yyyy-MM-dd',[cultureinfo]::InvariantCulture)}
elseif($Mode -eq 'Weekly'){$end=$today.AddDays(-1-(([int]$today.DayOfWeek+1)%7))}
else{$end=$today.AddDays(-1)}
if($end -ge $today){throw 'Use a completed day'}
if($Mode -eq 'Weekly'){if($end.DayOfWeek -ne 'Friday'){throw 'EndDate must be Friday'};$start=$end.AddDays(-4)}
elseif($Mode -eq 'Rolling90'){$start=$end.AddDays(-89)}
else{$start=[datetime]::ParseExact($StartDate,'yyyy-MM-dd',[cultureinfo]::InvariantCulture)}
if($start -gt $end -or ($end-$start).Days -gt 89){throw 'Window must contain 1 to 90 days'}
Disable-AzContextAutosave -Scope Process | Out-Null
Connect-AzAccount -Identity -SkipContextPopulation | Out-Null
$ctx=New-AzStorageContext -StorageAccountName $StorageAccount -UseConnectedAccount
$tmp=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory $tmp | Out-Null
try {
 foreach($name in 'holidays','pto'){
  Get-AzStorageBlobContent -Context $ctx -Container 'report-config' -Blob "$name.csv" -Destination (Join-Path $tmp "$name.csv") -Force | Out-Null
 }
 $holidays=@{}; foreach($r in (Import-Csv (Join-Path $tmp 'holidays.csv'))){$holidays[[datetime]::ParseExact($r.Date,'yyyy-MM-dd',[cultureinfo]::InvariantCulture).ToString('yyyy-MM-dd')]=$true}
 $pto=@{}; foreach($r in (Import-Csv (Join-Path $tmp 'pto.csv'))){if($r.Status -eq 'Approved'){$d=[datetime]::ParseExact($r.Date,'yyyy-MM-dd',[cultureinfo]::InvariantCulture).ToString('yyyy-MM-dd');$pto["$($r.EmployeeId)|$d"]=$true}}
 $rows=[Collections.Generic.List[object]]::new()
 $quality=[Collections.Generic.List[object]]::new()
 $seen=@{}
 $monday=$start.AddDays(-(([int]$start.DayOfWeek+6)%7))
 for($w=$monday;$w -le $end;$w=$w.AddDays(7)){
  $blob="weekly/$($w.ToString('yyyy-MM-dd'))/Teams_Presence.xlsx"
  $found=Get-AzStorageBlob -Context $ctx -Container 'management-reports' -Prefix $blob | Where-Object Name -eq $blob
  if(!$found){$quality.Add([pscustomobject]@{Week=$w.ToString('yyyy-MM-dd');Issue='Missing source workbook'});continue}
  $source=Join-Path $tmp 'source.xlsx'
  Get-AzStorageBlobContent -Context $ctx -Container 'management-reports' -Blob $blob -Destination $source -Force | Out-Null
  foreach($r in (Import-Excel -Path $source -WorksheetName Daily)){
   $d=if($r.DateCentral -is [datetime]){$r.DateCentral}else{[datetime]::ParseExact([string]$r.DateCentral,'yyyy-MM-dd',[cultureinfo]::InvariantCulture)}
   if($d -lt $start -or $d -gt $end){continue}
   $label=$d.ToString('yyyy-MM-dd');$key="$($r.EmployeeId)|$label"
   if($seen.ContainsKey($key)){throw 'Duplicate employee/day'}
   $seen[$key]=$true
   $reason=if($holidays.ContainsKey($label)){'Holiday'}elseif($pto.ContainsKey($key)){'Approved PTO'}else{''}
   $known=[double]$r.AwayMinutes+[double]$r.InactiveMinutes+[double]$r.OtherMinutes
   $unknown=[double]$r.UnknownMinutes
   $rows.Add([pscustomobject]@{Date=$label;EmployeeId=$r.EmployeeId;EmployeeName=$r.EmployeeName;Exclusion=$reason;KnownMinutes=$known;UnknownMinutes=$unknown;IncludedKnownMinutes=$(if($reason){0}else{$known});IncludedUnknownMinutes=$(if($reason){0}else{$unknown})})
  }
 }
 if(!$rows.Count){throw 'No daily records available'}
 $summary=foreach($g in ($rows | Group-Object EmployeeId)){
  $k=($g.Group | Measure-Object IncludedKnownMinutes -Sum).Sum
  $u=($g.Group | Measure-Object IncludedUnknownMinutes -Sum).Sum
  [pscustomobject]@{EmployeeId=$g.Name;EmployeeName=$g.Group[0].EmployeeName;ReportedDays=$g.Count;ExcludedDays=@($g.Group | Where-Object Exclusion).Count;KnownMinutes=$k;UnknownMinutes=$u;CoveragePercent=$(if(($k+$u)-gt 0){[math]::Round(100*$k/($k+$u),2)})}
 }
 $out=Join-Path $tmp 'report.xlsx'
 $summary | Export-Excel -Path $out -WorksheetName Summary -AutoSize -AutoFilter
 $rows | Export-Excel -Path $out -WorksheetName Daily -AutoSize -AutoFilter
 $quality.Add([pscustomobject]@{Week='All';Issue='Only source rows present are counted. Missing employee days require roster reconciliation. Presence is not productivity.'})
 $quality | Export-Excel -Path $out -WorksheetName Quality -AutoSize
 $dest="v2/$Mode/$($start.ToString('yyyy-MM-dd'))_$($end.ToString('yyyy-MM-dd'))/$([guid]::NewGuid()).xlsx"
 Set-AzStorageBlobContent -Context $ctx -Container 'management-reports' -Blob $dest -File $out | Out-Null
 Write-Output $dest
} finally {Remove-Item -LiteralPath $tmp -Recurse -Force}
