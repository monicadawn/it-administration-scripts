# Deploy report automation and email

Build these cloud flows in a test Power Platform solution. These are action-by-action instructions, not an importable solution. Azure Automation and Azure Blob connectors may require premium licensing; check tenant DLP and network access. Use a dedicated licensed connection owner, scoped Azure permissions and a restricted SharePoint library. Never store credentials in Git.

## Flow A: Weekly generation
1. Scheduled cloud flow: weekly Sunday 8 AM, Central Standard Time. Enable trigger concurrency 1.
2. Export approved leave and holidays using the procedure in ../teams-report-library.md; stop on failure.
3. Azure Automation Create job: original weekly runbook. Pass explicit WeekStart (previous Monday); see expressions.md. Wait for completion using connector wait option if available or bounded polling of Get job. Require Completed; fail on other terminal states or timeout.
4. Create job: Build-Presence-Window, StorageAccount from private configuration, Mode Weekly, EndDate previous Friday. Wait and verify success. Read job output, trim whitespace, require exactly one valid report path. Verify it matches the expected period and starts with v2/Weekly/. Do not use arbitrary requester-supplied paths.
5. Azure Blob Get blob content using exact path in management-reports. SharePoint Create file in restricted Availability Reports library with unique filename (use report GUID). Verify file metadata and size. Create delivery queue record with unique ReportKey (mode and period), FileIdentifier, FileLink and Status Pending. If rerunning, reconcile existing queue record and file before creating another. Do not overwrite a delivered report without explicit revision approval.
6. Failure scope configured with run after failed/timed out: alert IT owner with run ID, stage and sanitized error. No success email.

## Flow B: Delivery
See email-delivery.md. Separate delivery from generation so failed mail does not rerun the report.

## Flow C: On demand
Use restricted Report Requests list as described in ../teams-report-library.md. Validate authorized requester, dates and mode. Run window job and publish using steps 4-5 above; use a unique request ID as delivery key. Never accept recipient addresses from request input. Missing source workbooks must be reviewed before distribution; route to IT for approval rather than silently delivering incomplete reports.

## Deployment order
Create lists/library and connections; test email with fictional workbook; test generation manually with explicit dates; test full workflow; enable schedule only after approval. Use test recipients first. Disable flows for rollback, retaining saved reports.
