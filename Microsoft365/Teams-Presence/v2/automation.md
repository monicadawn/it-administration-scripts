# Scheduling and easy retrieval

## Weekly Excel
Use the existing Build-Weekly-Teams-Presence-Report.ps1 in Azure Automation. Configure its private storage account, managed identity and required modules per SETUP.md. Test with an explicit Monday. Publish and attach a weekly Sunday schedule in Central time; the default script selects the preceding Monday through Friday. Confirm job success and workbook existence in management-reports/weekly/YYYY-MM-DD/Teams_Presence.xlsx. The original workbook does not exclude PTO.

## Rolling 90 days
For the prototype, export the Daily worksheets for all intersecting weeks, concatenate their CSV rows once, and run report.py with rolling90 and an explicit end date. Automating this export and generating a combined Excel workbook remain future work. Do not sum overlapping weekly exports.

## Easy retrieval
Use Azure Storage Explorer or the Azure portal to download completed workbooks from the private management-reports container. Alternatively configure a Power Automate or Logic Apps workflow to copy verified completed reports into a restricted SharePoint library, then post a link to an authorized Teams channel. Confirm connector licensing and storage authentication. Do not expose SAS links or make the container public. Keep individual-level reports restricted; publish only approved aggregate summaries.

References: https://learn.microsoft.com/en-us/azure/automation/manage-runbooks and https://learn.microsoft.com/en-us/cli/azure/storage/blob
