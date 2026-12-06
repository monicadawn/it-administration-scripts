# Copy Employee Access

Review an existing employee's access to simplify onboarding or a role change. This module compares a normalized private reference snapshot with an IT-approved policy catalog and produces selectable candidates. Every candidate defaults to unselected. It never grants access, copies passwords, MFA factors, admin roles, personal mailbox contents, or device data.

## Quick start
Run from this directory:
```
python compare_access.py reference.example.json policy.example.json
python -m unittest -v
```
The fictional sample recommends two static groups, one direct license profile and two direct shared mailbox rights. Administrative roles, privileged groups, group-assigned licenses and sensitive mailbox rights are excluded. Tests are supplied, not yet executed. The source and policy are normalized inputs, not a live Graph export.

## Workflow
Select an existing employee by verified Entra object ID. Retrieve authorized read-only inventory using discovery.md. Review department defaults alongside the proposed candidates; select only necessary access. Compare selected items to the target employee's current access to avoid duplicate grants. Convert approved selections to explicit onboarding overrides and mailbox request rows, then freeze the complete revision for HR and IT approval. Never treat source access or a suggested match as approval. Send approved IT tasks to the existing help desk. Use separate approval for privileged or exceptional access.

The comparator is deliberately conservative: unknown flags, dynamic/synced groups, inherited access, role-assignable groups and sensitive mailboxes do not qualify for routine copying. The approved policy catalog must be independently maintained by IT. Group memberships can confer indirect access; review their actual effects, including PIM and nested membership. License profiles are private mappings, not actual SKU IDs.

See discovery.md and workflow.md. No live connectors, account changes or integration deployment are included.
