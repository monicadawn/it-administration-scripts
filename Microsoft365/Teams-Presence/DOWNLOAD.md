# Pull Teams details from Azure Cloud Shell

Notes: Use this method when email delivery fails or you need the underlying records. It reads existing blobs and downloads private copies. It does not delete Azure data, run the collector, or generate a report.

The project owner successfully used the original pull script to retrieve the details and combined the information into a report. This is the confirmed manual retrieval workflow used when email delivery did not work. The public script replaces private configuration with a placeholder.

## 1. Open Bash Cloud Shell

Sign in to https://portal.azure.com and open Cloud Shell. Select Bash, not PowerShell. Cloud Shell normally signs Azure CLI in with your account. Check the selected context:

```bash
az account show --query '{subscription:name,tenant:tenantId}' --output table
```

If needed, select the subscription:

```bash
az account set --subscription 'SUBSCRIPTION_ID_HERE'
```

Your account needs Storage Blob Data Reader access for the requested containers, and the storage network rules must permit access. Do not use or share storage keys as a workaround.

## 2. Download a month's raw detail

Download Pull-Teams-Presence.sh from this repository and upload it using Cloud Shell's Manage files or Upload/download files menu. Open/edit the uploaded file and replace STORAGE_ACCOUNT_NAME_HERE with your storage account name. Keep this populated copy private.

Run the file, supplying a UTC month:

```bash
bash Pull-Teams-Presence.sh 2026/11
```

Or omit the month for the current UTC month:

```bash
bash Pull-Teams-Presence.sh
```

The script uses your signed-in identity, downloads teams-presence JSON files under the month prefix, and prints the number of files plus the full path of a .tar.gz archive. It removes its temporary extracted folder after creating the archive. The archive remains available for download.

In Cloud Shell's file menu, choose Download, paste the exact archive path printed by the script, and save it to your computer. Extract it with an archive tool to inspect the original JSON files. Download before closing an ephemeral Cloud Shell session.

These are UTC month folders. A Central reporting period crossing a UTC month boundary may require two months. Do not assume one archive is a complete calendar-month report in local time.

## 3. Download an existing weekly Excel report

Set your storage account locally in the Bash session:

```bash
storage_account='STORAGE_ACCOUNT_NAME_HERE'
```

List available reports first:

```bash
az storage blob list \
  --account-name "$storage_account" \
  --container-name management-reports \
  --prefix weekly/ \
  --auth-mode login \
  --query '[].name' --output tsv
```

Copy an exact path from the result. This example is for the week beginning Monday, November 23, 2026; it only works if that file exists:

```bash
report_blob='weekly/2026-11-23/Teams_Presence.xlsx'
report_download_dir=$(mktemp -d "$HOME/teams-report.XXXXXX")
az storage blob download \
  --account-name "$storage_account" \
  --container-name management-reports \
  --name "$report_blob" \
  --file "$report_download_dir/Teams_Presence.xlsx" \
  --auth-mode login \
  --only-show-errors --output none
printf 'Download this file: %s\n' "$report_download_dir/Teams_Presence.xlsx"
```

Use the Cloud Shell Download menu with the printed path. If no workbook exists, check the reporting runbook job, input snapshots and employee directory. The download command cannot create a missing report.

## 4. Inspect what is available

List raw snapshots for a UTC date without downloading everything:

```bash
az storage blob list \
  --account-name "$storage_account" \
  --container-name teams-presence \
  --prefix '2026/11/24/' \
  --auth-mode login \
  --query '[].{Name:name,Bytes:properties.contentLength}' --output table
```

Within a JSON snapshot, timestampUtc is the observation time, requestedUserIds is the requested roster, and presence contains the returned id, availability and activity values. IDs can be matched privately to employee-directory/employee-names.csv. Do not publish that mapping or raw output.

## Troubleshooting

| Result | Check |
| --- | --- |
| AuthorizationPermissionMismatch / 403 | Correct identity, blob data role, scope and role propagation; then storage firewall/private endpoint access |
| No matching snapshots | Correct storage account, teams-presence container and UTC month prefix; collector run history |
| Container or blob not found | Exact case-sensitive container/blob name; list available reports first |
| Weekly report absent | Automation job outcome, publish/schedule state, directory CSV and available snapshot dates |
| Archive downloaded but no Excel | Expected: raw JSON archives and generated Excel reports are separate downloads |
| Script syntax errors | Use Bash; save with LF line endings, not Windows CRLF |

Email failure does not establish that collection or report generation failed. Check storage and Automation job results independently. Keep downloaded data out of your public repository and delete local copies when no longer needed under your retention policy.

## References

- [Azure CLI blob operations](https://learn.microsoft.com/en-us/azure/storage/blobs/blob-cli)
- [Cloud Shell file upload and download](https://learn.microsoft.com/en-us/azure/cloud-shell/using-the-shell-window)
