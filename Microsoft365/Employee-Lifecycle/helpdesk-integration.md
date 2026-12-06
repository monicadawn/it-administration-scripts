# Existing help desk integration

Link: https://github.com/monicadawn/ai-agent-instructions/tree/agentops-evaluation/helpdesk

Use the restricted lifecycle list as authority for approvals and the existing help desk list as task system. Map lifecycle RequestId + StepKey to a unique LifecycleTaskKey column in help desk. Create separate tickets for identity/license, mailbox delegation, equipment and verification. Category access for identity and delegation, device for equipment, email for mailbox preservation, other for coordination. Route to approved IT queue and assign using existing skill/availability workflow, with manual overrides. Preserve one owner and due time; do not expose HR-sensitive details in broad Planner boards or Teams channels. Use restricted link rather than copying the employee payload. Track task status and evidence back to lifecycle record; ticket closure alone never authorizes account changes. Reconcile duplicate keys before retry.

Power Automate SharePoint Create item can create tickets after approved revision is frozen. No live connection or automated account execution is included. Test with fictional requests.
