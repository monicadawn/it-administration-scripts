# PURPOSE: Build the original weekly Teams presence workbook from private Azure blobs.
# RUN: Azure Automation PowerShell 7.4 with managed identity and storage data permissions.
# REQUIREMENTS: Az.Accounts, Az.Storage, ImportExcel; see SETUP.md.
# EDIT: Replace STORAGE_ACCOUNT_NAME_HERE in a private copy before publishing the runbook.
# INPUT: teams-presence snapshots and employee-directory/employee-names.csv.
# OUTPUT: management-reports/weekly/YYYY-MM-DD/Teams_Presence.xlsx; no email is sent.
# NOTES: WeekStart must be a Monday; omitted means the previous reporting week.
# NOTES: Original calculations retained: Other includes Offline, not just active states.
# NOTES: Not an attendance measure. Review Coverage and Method before interpreting totals.
# REVIEW: Sanitized source copy; not executed in Azure during public preparation.

param(
    [string]$WeekStart,
    [switch]$AllowOverwrite
)

$ErrorActionPreference = 'Stop'
Import-Module Az.Accounts
Import-Module Az.Storage
Import-Module ImportExcel

$central = [TimeZoneInfo]::FindSystemTimeZoneById('Central Standard Time')
$today = [TimeZoneInfo]::ConvertTimeFromUtc([datetime]::UtcNow, $central).Date
if ($WeekStart) {
    $monday = [datetime]::ParseExact($WeekStart, 'yyyy-MM-dd', [cultureinfo]::InvariantCulture)
    if ($monday.DayOfWeek -ne 'Monday') { throw 'WeekStart must be a Monday in yyyy-MM-dd format.' }
} else {
    $daysSinceMonday = (([int]$today.DayOfWeek + 6) % 7)
    $monday = $today.AddDays(-7 - $daysSinceMonday)
}

Disable-AzContextAutosave -Scope Process | Out-Null
Connect-AzAccount -Identity -SkipContextPopulation | Out-Null
$context = New-AzStorageContext -StorageAccountName 'STORAGE_ACCOUNT_NAME_HERE' -UseConnectedAccount
$work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $work | Out-Null
$inputFile = Join-Path $work 'snapshot.json'
$workbook = Join-Path $work 'Teams_Presence.xlsx'
$daily = [Collections.Generic.List[object]]::new()
$coverage = [Collections.Generic.List[object]]::new()

try {
    $directoryFile = Join-Path $work 'employee-names.csv'
    Get-AzStorageBlobContent -Context $context -Container 'employee-directory' -Blob 'employee-names.csv' -Destination $directoryFile -Force | Out-Null
    $employeeNames = @{}
    foreach ($employee in (Import-Csv -LiteralPath $directoryFile)) {
        $id = ([string]$employee.ObjectId).Trim()
        $name = ([string]$employee.DisplayName).Trim()
        if ($id -and $name) { $employeeNames[$id] = $name }
    }
    if (!$employeeNames.Count) {
        throw 'employee-names.csv must contain ObjectId and DisplayName columns and at least one valid row.'
    }

    foreach ($offset in 0..4) {
        $day = $monday.AddDays($offset)
        $start = [TimeZoneInfo]::ConvertTimeToUtc($day.AddHours(6), $central)
        $end = [TimeZoneInfo]::ConvertTimeToUtc($day.AddHours(19), $central)
        $plannedMinutes = ($end - $start).TotalMinutes
        $dateLabel = $day.ToString('yyyy-MM-dd')
        $samples = [Collections.Generic.SortedDictionary[datetime, object]]::new()
        $roster = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)

        for ($utcDay = $start.Date; $utcDay -le $end.Date; $utcDay = $utcDay.AddDays(1)) {
            $prefix = $utcDay.ToString('yyyy/MM/dd/', [cultureinfo]::InvariantCulture)
            foreach ($blob in (Get-AzStorageBlob -Context $context -Container 'teams-presence' -Prefix $prefix)) {
                if ($blob.Name -notmatch '/(\d{6})-[^/]+\.json$') { continue }
                $blobTime = $utcDay.Add([TimeSpan]::ParseExact($Matches[1], 'hhmmss', [cultureinfo]::InvariantCulture))
                if ($blobTime -lt $start -or $blobTime -gt $end) { continue }

                Get-AzStorageBlobContent -Context $context -Container 'teams-presence' -Blob $blob.Name -Destination $inputFile -Force | Out-Null
                $snapshot = Get-Content -LiteralPath $inputFile -Raw | ConvertFrom-Json
                $timestamp = [datetimeoffset]::Parse($snapshot.timestampUtc, [cultureinfo]::InvariantCulture).UtcDateTime
                if ($timestamp -lt $start -or $timestamp -gt $end) { continue }
                $records = @{}
                foreach ($id in $snapshot.requestedUserIds) { [void]$roster.Add($id) }
                foreach ($record in $snapshot.presence) {
                    if ($record.id) { $records[$record.id] = $record }
                }
                $samples[$timestamp] = $records
            }
        }

        $totals = @{}
        foreach ($id in $roster) {
            $totals[$id] = @{ Away = 0.0; Inactive = 0.0; Other = 0.0 }
        }
        $times = @($samples.Keys)
        $covered = 0.0
        for ($index = 1; $index -lt $times.Count; $index++) {
            $minutes = ($times[$index] - $times[$index - 1]).TotalMinutes
            if ($minutes -gt 7.5) { continue }
            $covered += $minutes
            foreach ($entry in $samples[$times[$index - 1]].GetEnumerator()) {
                if (!$totals.ContainsKey($entry.Key)) { continue }
                $presence = $entry.Value
                if ($presence.activity -eq 'Inactive' -or $presence.availability -eq 'Inactive') {
                    $totals[$entry.Key].Inactive += $minutes
                } elseif ($presence.availability -in @('Away', 'BeRightBack')) {
                    $totals[$entry.Key].Away += $minutes
                } elseif ($presence.availability -and $presence.availability -ne 'PresenceUnknown') {
                    $totals[$entry.Key].Other += $minutes
                }
            }
        }
        foreach ($id in ($roster | Sort-Object)) {
            $counts = $totals[$id]
            $known = $counts.Away + $counts.Inactive + $counts.Other
            $employeeName = $employeeNames[$id]
            if (!$employeeName) { $employeeName = 'Name unavailable' }
            $daily.Add([pscustomobject]@{
                DateCentral = $dateLabel
                EmployeeName = $employeeName
                EmployeeId = $id
                AwayMinutes = [math]::Round($counts.Away, 2)
                InactiveMinutes = [math]::Round($counts.Inactive, 2)
                OtherMinutes = [math]::Round($counts.Other, 2)
                UnknownMinutes = [math]::Round($plannedMinutes - $known, 2)
                CoveragePercent = [math]::Round(100 * $known / $plannedMinutes, 2)
            })
        }
        $coverage.Add([pscustomobject]@{
            DateCentral = $dateLabel
            Snapshots = $samples.Count
            EmployeeIdsSeen = $roster.Count
            CollectorMinutesCovered = [math]::Round($covered, 2)
            CollectorMinutesUnknown = [math]::Round($plannedMinutes - $covered, 2)
        })
    }

    if (!$daily.Count) { throw 'No employee presence snapshots found in the requested reporting window.' }
    $weekly = foreach ($group in ($daily | Group-Object EmployeeId | Sort-Object Name)) {
        $row = [ordered]@{ EmployeeName = $group.Group[0].EmployeeName; EmployeeId = $group.Name; DaysSeen = $group.Count }
        foreach ($column in @('AwayMinutes', 'InactiveMinutes', 'OtherMinutes', 'UnknownMinutes')) {
            $row[$column] = [math]::Round(($group.Group | Measure-Object -Property $column -Sum).Sum, 2)
        }
        [pscustomobject]$row
    }

    $weekly | Sort-Object EmployeeName, EmployeeId | Export-Excel -Path $workbook -WorksheetName 'Weekly' -AutoSize -AutoFilter -FreezeTopRow
    $daily | Sort-Object DateCentral, EmployeeName, EmployeeId | Export-Excel -Path $workbook -WorksheetName 'Daily' -AutoSize -AutoFilter -FreezeTopRow
    $coverage | Export-Excel -Path $workbook -WorksheetName 'Coverage' -AutoSize -AutoFilter -FreezeTopRow
    @(
        [pscustomobject]@{ Method = 'Monday through Friday, 6 a.m. to 7 p.m. Central, including holidays.' }
        [pscustomobject]@{ Method = 'Estimates use the earlier snapshot between adjacent samples no more than 7.5 minutes apart. Missing time is unknown.' }
        [pscustomobject]@{ Method = 'Inactive takes priority. Away includes Be Right Back. Presence describes Teams status.' }
        [pscustomobject]@{ Method = 'Employee totals cover days on which that ID was requested. See Coverage for days with no snapshots.' }
    ) | Export-Excel -Path $workbook -WorksheetName 'Method' -AutoSize

    $weekLabel = $monday.ToString('yyyy-MM-dd')
    $destination = "weekly/$weekLabel/Teams_Presence.xlsx"
    if ($AllowOverwrite) {
        Set-AzStorageBlobContent -Context $context -Container 'management-reports' -Blob $destination -File $workbook -Force | Out-Null
    } else {
        $existing = Get-AzStorageBlob -Context $context -Container 'management-reports' -Prefix $destination |
            Where-Object Name -eq $destination
        if ($existing) { throw "Report already exists at $destination. Use AllowOverwrite to replace it." }
        Set-AzStorageBlobContent -Context $context -Container 'management-reports' -Blob $destination -File $workbook -Confirm:$false | Out-Null
    }
    Write-Output "Report saved to management-reports/$destination"
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force
}
