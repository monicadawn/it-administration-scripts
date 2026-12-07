# Read-only reference inventory

## Microsoft Graph / Entra
Use Microsoft Graph PowerShell with a scoped authorized read identity. Resolve the reference and target by immutable Entra object ID. Inventory direct memberships using Get-MgUserMemberOf -UserId <id> -All; resolve each group to inspect groupTypes, membershipRule, onPremisesSyncEnabled, isAssignableToRole and securityEnabled. Review transitive memberships separately; never copy them as direct grants. Treat unknown metadata as ineligible. Check directory role/PIM exposure separately with appropriate read permissions and exclude privileged access. Read licenseAssignmentStates and assignedLicenses; distinguish direct and group assignments and map approved SKU IDs to private license profile keys. Review available capacity and usage location before assignment.

Use endpoint-specific permissions, typically User.Read.All and GroupMember.Read.All, with Group.Read.All where required for metadata; license and role discovery may require additional read permissions. Verify official permissions and delegated roles. Do not grant write access to the discovery identity.

## Exchange Online
Use ExchangeOnlineManagement under read-only scoped RBAC. Enumerate approved shared mailboxes, inspect Get-MailboxPermission (direct FullAccess excluding inherited/deny), Get-RecipientPermission (direct SendAs excluding deny), and GrantSendOnBehalfTo via Get-Mailbox. Resolve trustee identity rather than comparing display names. Review group-derived access separately. Exclude sensitive mailboxes and ordinary personal mailboxes. AutoMapping is not reliably discoverable from these commands. Normalize verified results into reference.example.json format using a private catalog; never claim incomplete inventory is complete.

The current module does not implement live collection; these are manual discovery instructions. Store snapshots privately with retention and audit controls. Never commit real identifiers or access inventories.

References:
https://learn.microsoft.com/en-us/graph/api/user-list-memberof
https://learn.microsoft.com/en-us/graph/api/resources/licenseassignmentstate
https://learn.microsoft.com/en-us/graph/api/resources/group
https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-permissions-for-recipients
