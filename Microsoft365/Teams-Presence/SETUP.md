# Setup guide

Notes: Reconstructed from the original workflow history and recovered report script. These steps describe the required components, but the collector must be implemented and tested in your Azure environment. No production settings are changed by reading this guide.

## Confirmed original outcome

The project owner confirms successful Azure execution, successful retrieval using the Cloud Shell pull script, and combining the retrieved information into a report. Email delivery did not work, so manual retrieval is the documented working path. The public copies retain generic configuration and have not been independently rerun during publication. The combined reporting outcome does not mean all integration steps are automated by the included weekly script.

## 1. Choose the scope

Use an Entra group containing the approved users. Record its object ID privately as GROUP_ID. Decide whether nested groups should be expanded. Exclude service accounts and guests if they are outside the intended scope. Confirm the necessary Microsoft 365 and Azure services are available in your environment.

## 2. Create storage

In Azure, create or select a resource group and a StorageV2 storage account. Disable anonymous blob access and create private containers:

| Container | Contents |
| --- | --- |
| teams-presence | Raw JSON snapshots |
| employee-directory | employee-names.csv |
| management-reports | Generated Excel workbooks |

Choose a globally unique storage account name and keep it in your private configuration. Configure network access so the chosen Azure services can reach storage. A valid identity cannot bypass a storage firewall.

## 3. Configure identities

Enable a system-assigned managed identity on the collector Logic App and on the Automation account used for reports. Record each identity's principal/object ID privately. These are distinct service principals; do not grant permissions to the wrong one. A managed identity does not require a stored client secret.

An authorized Entra administrator must assign Microsoft Graph application roles to the calling service principal. Assign only the roles required by the operations implemented:

| Operation | Graph application permission |
| --- | --- |
| Read presence snapshots | Presence.Read.All |
| Read employee group membership | GroupMember.Read.All |
| Read fuller employee directory information | User.Read.All, when required by the chosen fields/API |
| Optional Teams usage report collection | Reports.Read.All |

The original history recorded all four permissions. They are not all necessary for the storage-only weekly runbook. For managed identities, these are Graph app-role assignments on the service principal, not delegated permissions from an interactive user login. See Microsoft's managed identity permission instructions below.

Separately grant Azure Storage data roles at the narrowest practical scope:

- Collector: Storage Blob Data Contributor on teams-presence; directory write access only if it maintains the directory.
- Reporting identity: Storage Blob Data Reader on teams-presence and employee-directory, plus Storage Blob Data Contributor on management-reports.
- Person downloading data: Storage Blob Data Reader on the containers they need.

Resource Contributor alone does not provide blob data access through Entra authentication. Allow role assignments time to propagate.

## 4. Build the Logic App collector

Create a recurrence-triggered workflow. Use managed identity authentication with Microsoft Graph as the HTTP audience/resource (https://graph.microsoft.com). Implement this sequence:

1. List user members of GROUP_ID. Follow every @odata.nextLink. Explicitly handle nested groups if required.
2. Build a list of user object IDs, not email addresses.
3. POST to https://graph.microsoft.com/v1.0/communications/getPresencesByUserId with a JSON body containing an ids array. Batch at most 650 IDs per request.
4. Preserve the raw availability and activity fields. Handle throttling and transient failures with retries; do not replace failed requests with Offline.
5. Combine the returned records into the snapshot envelope below. requestedUserIds records everyone requested, even when a response is missing.
6. Write a uniquely named JSON blob to teams-presence using an authorized storage connection. Avoid overlapping runs and duplicate timestamp records.
7. Inspect run history and alert on failed collection/storage operations.

The recovered report expects this structure. Values below are synthetic:

```json
{
  "timestampUtc": "2026-01-05T12:00:00Z",
  "requestedUserIds": ["00000000-0000-0000-0000-000000000001"],
  "presence": [
    {
      "id": "00000000-0000-0000-0000-000000000001",
      "availability": "Available",
      "activity": "Available"
    }
  ]
}
```

Use UTC blob names matching YYYY/MM/DD/HHMMSS-unique-id.json. Example: 2026/01/05/120000-sample.json. The original report uses both the name and timestampUtc to select records. Other schemas require report changes.

## 5. Configure timing

The original reporting window is Monday through Friday, 06:00 through 19:00 Central, including holidays. Collect every five minutes during that window. A recurrence plus a Central-time weekday/hour condition is one implementation. Include the closing 19:00 sample so the prior interval can be counted. Use a time zone that observes daylight saving time; store snapshot times in UTC.

After-hours collection every 15–30 minutes was discussed but is not confirmed in the recovered implementation. The included report ignores after-hours data and skips adjacent intervals longer than 7.5 minutes. Do not change the polling interval without reviewing the report's assumptions.

## 6. Create the name directory

Upload a private employee-names.csv to employee-directory with ObjectId and DisplayName columns. Each ObjectId must match a snapshot user ID. Refresh the directory when membership changes. A missing name appears as Name unavailable; a missing or empty directory file stops this report.

## 7. Configure the Automation report

Create an Azure Automation PowerShell 7.4 runtime environment and add compatible versions of Az.Accounts, Az.Storage and ImportExcel. Enable the Automation account's managed identity and grant the storage roles from step 3.

Import Build-Weekly-Teams-Presence-Report.ps1 into a PowerShell runbook. Replace STORAGE_ACCOUNT_NAME_HERE in a private copy. Test and publish the runbook using the selected runtime. It authenticates with Connect-AzAccount -Identity; it is not a local interactive-login script.

Test with WeekStart set to a Monday in yyyy-MM-dd format for which snapshots exist. Without WeekStart it selects the previous Monday-to-Friday reporting week. It writes management-reports/weekly/YYYY-MM-DD/Teams_Presence.xlsx, where the date is the week's Monday. Existing reports are protected unless AllowOverwrite is supplied.

Schedule weekly for Monday 07:00 Central, leaving WeekStart unset for automatic selection. The earlier history proposed this schedule; verify it is actually linked and enabled in your deployment. Inspect job output before assuming a file was generated.

## 8. Understand the report

The earlier sample's state is assigned to the interval before the next sample only when the gap is no more than 7.5 minutes. Inactive takes priority; Away includes BeRightBack. Other includes any other nonempty availability except PresenceUnknown, including Offline. Unknown covers the rest of the planned day for users requested that day.

Weekly totals only include days when an ID was requested. Entirely missing days are visible in Coverage but are not automatically inserted as employee rows. Duplicate timestamps overwrite earlier records in the in-memory report collection. Preserve these limitations when interpreting results. The public copy intentionally retains the original calculation logic.

## 9. Retrieve results without email

Email delivery did not work in the original setup. Follow DOWNLOAD.md to obtain raw JSON detail or a generated workbook directly from Azure Storage through Cloud Shell. Downloading snapshots does not generate an Excel report; that requires the reporting runbook.

## 10. Optional usage counts

Teams chat, call and meeting counts require a separate Graph reports collection step with Reports.Read.All. Use getTeamsUserActivityUserDetail with D7 or D30. These are rolling periods, not automatically the same dates as a calendar-week presence report. Preserve the report refresh date and handle masked identities before joining records. Do not infer usage totals from presence snapshots.

Monthly reporting, PTO adjustments, ActivTrak joins and email delivery are not included in this recovered script.

## 11. Verify before relying on reports

- Confirm group membership and returned user counts.
- Observe several consecutive snapshot files and check their UTC timestamps and JSON structure.
- Confirm both available and unavailable/missing responses are handled correctly.
- Test a time range spanning a UTC date boundary and check Central conversion.
- Generate a report for a known week; inspect Coverage and employee directory matching.
- Download both JSON and Excel using the documented manual path.
- Keep reports restricted and periodically review permissions, retention, costs and failed runs.

## Microsoft references

- [Managed identity permissions](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/how-to-assign-app-role-managed-identity-powershell)
- [Logic Apps managed identity authentication](https://learn.microsoft.com/en-us/azure/logic-apps/authenticate-with-managed-identity)
- [Graph presence API](https://learn.microsoft.com/en-us/graph/api/cloudcommunications-getpresencesbyuserid?view=graph-rest-1.0)
- [Teams user activity reports](https://learn.microsoft.com/en-us/graph/api/reportroot-getteamsuseractivityuserdetail?view=graph-rest-1.0)
- [Recurrence and time zones](https://learn.microsoft.com/en-us/azure/logic-apps/concepts-schedule-automated-recurring-tasks-workflows)
- [Blob access using Entra credentials](https://learn.microsoft.com/en-us/azure/storage/blobs/authorize-data-operations-cli)
