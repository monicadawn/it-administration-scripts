# Teams report access and calendar connections

Create a restricted SharePoint library called Availability Reports. Add it as a tab in a private management Team. Separate HR leave administration from report readers. Never grant broad employee access to individual presence reports.

Create a Report Requests list with Mode (Weekly/Rolling90/Custom), StartDate, EndDate, Status, ReportLink and JobId. Restrict request creation to authorized managers. Power Automate trigger: item created. Validate dates, authorize requester and cap window at 90 days. Azure Automation Create job: select Build-Presence-Window and pass parameters. Poll job status with a bounded timeout; retrieve job output only after success. Verify returned blob path begins v2/ and matches expected report type. Use Azure Blob connector Get blob content, then SharePoint Create file with unique filename. Update request status and link only after verified upload. On failure record error without exposing credentials. Use restricted connector identities and confirm licensing. Do not use public webhooks or SAS links.

For calendar sync, use scheduled Get items from HR-approved PTO and holiday lists, enable pagination, select the exact CSV columns documented in calendars.md, then Create CSV table and upload to report-config/pto.csv and holidays.csv. Serialize export and reporting jobs so both files are complete before report generation. Keep prior versions and fail closed if export fails. Full-day leave only; do not infer PTO from Teams status.

For weekly automation schedule the original source workbook first, then the new runbook only after source completion is verified. Schedule rolling90 daily if desired. Source weeks must exist, including the current week for a midweek request; otherwise the Quality sheet flags missing workbooks. A custom date request does not generate missing source data.

References:
https://learn.microsoft.com/en-us/connectors/azureautomation/
https://learn.microsoft.com/en-us/azure/automation/shared-resources/schedules
https://learn.microsoft.com/en-us/sharepoint/dev/business-apps/power-automate/sharepoint-connector-actions-triggers

These are manual flow setup instructions, not imported or deployed flows.
