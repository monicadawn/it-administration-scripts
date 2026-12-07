# Microsoft 365 Outage Assistant

Tenant-specific read-only service health monitoring with incident change detection. Start with fictional data: python compare.py previous.example.json current.example.json. Run python -m unittest -v. The example produces one new incident. Tests are supplied but not executed in a tenant.

## Live collection
Install Microsoft.Graph.Authentication and Microsoft.Graph.Devices.ServiceAnnouncement. For an authorized interactive test, run ./Get-ServiceIssues.ps1 -OutputPath ./private/current.json (create private directory first). ServiceHealth.Read.All requires appropriate admin consent and delegated access. For unattended Azure Automation use managed identity with the Microsoft Graph application role ServiceHealth.Read.All assigned by an authorized administrator. Do not grant Global Admin or Mail.Send to the collector. The script writes a private JSON snapshot, not a notification. Keep tenant details out of GitHub.

## Next steps
See deployment.md for alerting and helpdesk.md for incident correlation. The local Python comparison is a reference implementation; the Power Automate flow reproduces its logic, not a deployed integration. Microsoft incident feeds may lag; no alert does not guarantee service health.

Official documentation: https://learn.microsoft.com/en-us/graph/api/serviceannouncement-list-issues?view=graph-rest-1.0

## Employee pop-up notifications

See [notifications](notifications/README.md) for interactive Windows popups, Teams cards, approved audience targeting, expiry, duplicate suppression and deployment/testing instructions. Windows popup and Teams routes are not live-tested or guaranteed delivery.
