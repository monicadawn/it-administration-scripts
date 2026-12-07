# Build the lifecycle request workflow

Create a private HR/IT SharePoint site and lists from list-schema.csv (manual schema reference, not import package). Restrict HR intake and execution records separately; managers receive only authorized tasks. Enable version history. Do not rely on filtered views for security.

Flow A: on submitted intake, validate request type, unique employee ID, effective time and role template. Resolve existing users by verified object ID, not name. Record an immutable copy of the approved payload in a restricted library. Use Start and wait for an approval assigned to configured HR approver then IT approver. Approval must refer to exact payload version. Reject changes after approval or require reapproval. Do not wait indefinitely; use separate durable approval records for long-running requests.

Flow B: on approved request, create task records using unique TaskKey. Reconcile existing tasks on retries. Assign HR, IT and manager tasks from private mapping. Send notifications via Outlook or private Teams chat with restricted request links; no passwords or unnecessary personal data. Optional Planner board for nonsensitive IT tasks.

Flow C: scheduled dispatcher checks approved requests with effective time reached, checks approval and current version, then alerts IT to execute. Initial release is manual execution only; no account changes are invoked. Privileged accounts, legal holds, hybrid identities and exceptional departures require specialist handling. Do not delay authorized emergency access revocation while waiting for data transfer approval; preserve data separately.

Flow D: completion review checks required tasks and evidence; update request status only after verification. Record failed tasks and alert IT. Never automatically delete accounts or wipe devices. Audit events should be append-only to ordinary users and restricted to authorized staff.

Test with fictional users in a test environment before enabling production. References: https://learn.microsoft.com/en-us/power-automate/modern-approvals and https://learn.microsoft.com/en-us/power-automate/sharepoint-overview
