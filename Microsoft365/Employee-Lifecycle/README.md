# Employee lifecycle automation

A staged Microsoft 365 onboarding, job change and offboarding workflow for small IT teams. This initial design is approval-first, with no live account changes.

Onboarding: HR approved start date, manager, role template, license capacity, account creation, group access, device enrollment, equipment and welcome ticket. Avoid emailing initial passwords. Require secure enrollment and MFA.

Role changes: compare approved desired access against current access; approve additions and removals separately. Record exceptions and avoid removing emergency access.

Offboarding: verify effective time and authorization, block sign-in and revoke sessions, preserve data under retention/legal hold, transfer approved mailbox and OneDrive access, recover equipment, review licenses only after preservation requirements are satisfied. Never automatically delete mailboxes, users or data. Preserve audit records.

Use stable employee IDs, immutable request IDs, approval history, retry-safe actions, a dry run and a restricted audit log. HR owns lifecycle triggers; IT owns technical execution. Microsoft Lists and Power Automate can track steps, with separate least-privilege Graph identities for read and write actions.

See checklist.csv for the initial task template. No provisioning or deprovisioning script has been deployed.

## Implementation starter

- [Connections and permissions](connections.md): required and optional Microsoft 365 connections, permissions and licensing.
- [List schema](list-schema.csv): request, task and audit fields.
- [Power Automate](power-automate.md): approval, task assignment, scheduled dispatch and completion flows.
- [Role templates](role-templates.example.json) and [sample request](request.example.json): fictional configurable examples.
- [plan.py](plan.py): local review-only task plan; run `python plan.py request.example.json role-templates.example.json`.
- [test_plan.py](test_plan.py): five supplied tests; run `python -m unittest -v` from this folder.
- [Deployment questions](deployment-questions.md): private organization configuration decisions.

No account writes, live connectors or tenant testing are included in this starter. Tests have not yet been executed. Start with manual approvals and task tracking.
