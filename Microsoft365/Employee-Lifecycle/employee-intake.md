# Employee intake and approval

HR and department managers submit requests through a restricted Microsoft Lists form. HR and IT approve the exact request revision. The existing help desk is the destination for IT tasks. Department templates provide defaults; individual overrides are explicit and approved. Routine approved operations are the automation target; preserve and review departing employee mailboxes before conversion.

## Onboarding form
Required: employee ID, first name, last name, display name, job title, department, manager, requested UPN, usage location, start date/time with timezone, department template. Include equipment, license override, group additions/removals, and shared mailboxes. Never collect passwords. Use a Mailbox Requests child list with one row per mailbox: RequestId, MailboxAddress, FullAccess, SendAs, SendOnBehalf, AutoMapping. Select mailboxes from the IT-maintained approved catalog. Full Access is not a sending permission. AutoMapping applies to individual Full Access grants; do not silently change an existing grant's automapping.

## Offboarding form
Require existing verified Entra object ID, employee ID, effective date/time and HR authorization. Capture successor, direct mailbox rights to remove, preservation review owner and equipment recovery. Inventory group-based access separately. Preserve mailbox and OneDrive; do not automatically convert, delete, wipe or release licenses. Access revocation can proceed at the authorized time independently of the preservation review.

## Approval and execution
Freeze request and child records into an approved revision before generating an execution plan. HR verifies employee and timing, IT verifies licenses, allowed groups, mailbox rights, identity and exceptions. Changes require new approval. Submit a separate task for each step to the existing help desk; use immutable RequestId + StepKey for deduplication. Record outcomes, verify current state before retries, and stop dependent actions on errors. This release is a preview and task design, not a deployed workflow.
