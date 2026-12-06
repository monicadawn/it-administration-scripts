# Microsoft Lists and Power Automate review

Add ReferenceEmployeeObjectId (Text) and CopyAccessRequested (Yes/No) to LifecycleRequests. Create restricted AccessCandidates child list: RequestId, ReferenceObjectId, CandidateKey (unique per request/type/key/right), AccessType, ResourceKey, Right, Eligibility, Selected (default No), Reason, SnapshotTimeUtc, ApprovedRevision. Keep excluded items read-only for reviewers.

1. HR or manager selects reference employee and target role. IT verifies reference identity and obtains authorized inventory.
2. Run compare_access.py privately using normalized snapshot and approved catalog. Import only reviewed candidate metadata into AccessCandidates. If inventory is incomplete, record the limitation and stop automatic recommendation publication.
3. Show department template defaults separately. Reviewer selects specific groups, a compatible license profile and individual mailbox rights. Do not automatically remove existing target access. Validate against current policy, target role, license capacity and conflicts. Review group-derived access before approval.
4. Map selections to overrides.addGroups, overrides.licenseProfile and mailboxes entries in employee-request.example.json. Preserve approved template defaults unless an explicit removal is requested. Reject multiple incompatible license profiles. Select AutoMapping explicitly if FullAccess is requested.
5. Freeze request revision including selected items, requestor, source snapshot timestamp and policy version. HR and IT approve. Any change requires renewed approval.
6. Generate help desk tasks using preview_employee.py; before eventual execution recheck approval, actual target state and current policy. No write runner is implemented.

This is a manual flow design, not an importable Power Automate solution. Restrict source snapshots, candidate lists and links to authorized staff. No passwords or personal mailbox contents are collected.
