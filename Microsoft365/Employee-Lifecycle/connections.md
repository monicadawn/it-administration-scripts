# Connections and permissions

| Connection | Purpose | Required for pilot |
|---|---|---|
| SharePoint / Microsoft Lists | Request intake, approvals evidence, tasks, audit | Yes |
| Power Automate Approvals | HR and IT authorization | Yes |
| Office 365 Outlook | Notifications to approved internal recipients | Yes |
| Microsoft Teams | Private IT task notifications | Optional |
| Azure Automation | Run controlled PowerShell jobs | Optional until execution stage |
| Microsoft Graph / Entra ID | Account and access discovery; later approved changes | Optional until execution stage |
| Exchange Online PowerShell | Approved mailbox delegation and retention review | Optional |
| Intune / Graph | Device inventory and enrollment review | Optional |
| Planner | Technician task board | Optional |
| NinjaOne / other RMM | Equipment and endpoint tasks | Optional |

Use solution connection references and environment variables for private site IDs, group IDs, tenant ID and approved recipient groups. Separate request intake identity from execution identity. Never store passwords or access tokens in lists, flow outputs, examples or Git.

## Graph permissions by operation
Read-only discovery: User.Read.All; GroupMember.Read.All for membership; Organization.Read.All or LicenseAssignment.Read.All as appropriate for licensing reads; DeviceManagementManagedDevices.Read.All for Intune managed device inventory. Verify endpoint-specific permission and delegated role requirements before enabling.

Execution is not implemented in this release. For later approved execution, verify current least-privilege permissions for each endpoint: User.ReadWrite.All for creating standard users, User.EnableDisableAccount.All plus User.Read.All for accountEnabled updates, User.RevokeSessions.All for revocation, LicenseAssignment.ReadWrite.All for direct license assignments, GroupMember.ReadWrite.All for ordinary static group membership. Exclude role-assignable groups and privileged accounts from standard automation. Application permissions may have tenant-wide reach; isolate identities by function, use managed identity, admin consent and approval gates. Avoid Directory.ReadWrite.All and Global Administrator as defaults.

Exchange requires separate RBAC and authentication configuration; Graph permissions alone do not grant mailbox delegation. Intune licensing and connector licensing depend on tenant configuration. Azure Automation connector is premium. Check DLP and conditional access.

References:
https://learn.microsoft.com/en-us/graph/permissions-reference
https://learn.microsoft.com/en-us/graph/api/user-assignlicense
https://learn.microsoft.com/en-us/graph/api/user-revokesigninsessions
https://learn.microsoft.com/en-us/connectors/azureautomation/
https://learn.microsoft.com/en-us/power-automate/get-started-approvals
