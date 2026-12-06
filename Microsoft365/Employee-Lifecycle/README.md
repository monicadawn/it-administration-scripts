# Employee lifecycle automation

A staged Microsoft 365 onboarding, job change and offboarding workflow for small IT teams. This initial design is approval-first, with no live account changes.

Onboarding: HR approved start date, manager, role template, license capacity, account creation, group access, device enrollment, equipment and welcome ticket. Avoid emailing initial passwords. Require secure enrollment and MFA.

Role changes: compare approved desired access against current access; approve additions and removals separately. Record exceptions and avoid removing emergency access.

Offboarding: verify effective time and authorization, block sign-in and revoke sessions, preserve data under retention/legal hold, transfer approved mailbox and OneDrive access, recover equipment, review licenses only after preservation requirements are satisfied. Never automatically delete mailboxes, users or data. Preserve audit records.

Use stable employee IDs, immutable request IDs, approval history, retry-safe actions, a dry run and a restricted audit log. HR owns lifecycle triggers; IT owns technical execution. Microsoft Lists and Power Automate can track steps, with separate least-privilege Graph identities for read and write actions.

See checklist.csv for the initial task template. No provisioning or deprovisioning script has been deployed.
