# Delivery deployment

## Windows with endpoint management
Package the reviewed script as a signed, versioned file in an administrator-writable location. Use an existing approved RMM job to stage the approved notice JSON locally in a protected directory readable by intended users, then run the script with the exact local path in the logged-in user's interactive context. Verify the RMM supports this context; SYSTEM session 0 cannot show the user's popup. Do not bypass execution policy, download arbitrary scripts or grant users write access to the script/notice directory. Pilot with test devices first. Intune can deploy the client files; its normal check-in is not a real-time push channel. A scheduled user-context task can poll a locally staged notice every five minutes if required; secure the task and prevent overlapping runs. Remote users need connectivity to receive new notices. Do not use a public blob, embedded shared secret, or anonymous webhook.

## Teams and Power Automate
Create a restricted Employee Notices list: EventId (unique), Service, Status, Message, Action, ExpiresUtc, AudienceKey, ApprovalStatus, DeliveryStatus. Map AudienceKey to preapproved groups/channels in private configuration. Trigger on approved pending item, check expiry, validate text, post adaptive card in chat or channel with the Teams connector. Build JSON via structured Compose fields, not raw text concatenation. Use the example card for a fictional test. Optionally send a feed notification to approved users; banners depend on Teams settings and connectivity. Mark delivered only as connector accepted, not read. Keep per-channel state; ambiguous failures require reconciliation before retry. A Teams outage can prevent Teams delivery, so retain Windows and approved independent communication routes.

## Controls
Do not request credentials in notices. Avoid executable links and include no sensitive information. Notify on approved material changes only; no repeated reminders by default. Disable the workflow or RMM task for rollback. Keep audit metadata, not individual attention/read tracking.

References:
https://learn.microsoft.com/en-us/connectors/teams/
https://learn.microsoft.com/en-us/power-automate/teams/send-a-message-in-teams
https://learn.microsoft.com/en-us/windows/apps/develop/notifications/
