# Email delivery with Office 365 Outlook

## Queue
Create a restricted SharePoint list Delivery Queue: ReportKey (unique text), FileIdentifier (text), FileLink (hyperlink), Status (Pending/Sending/Sent/NeedsReview), SentAt (date/time), AttemptCount (number), LastError (text). Use an approved internal recipient group maintained by IT, not addresses from report requests.

## Flow B
1. Recurrence every 15 minutes; concurrency 1. Get items filtered to Pending, enable pagination. Process sequentially.
2. Update item to Sending and increment AttemptCount before sending. Get file metadata using FileIdentifier; require nonzero size and correct library. Require report quality approval if source weeks are missing or roster coverage is unreconciled.
3. Default: Office 365 Outlook Send an email (V2), To approved group, subject report period, body link to existing restricted file. Do not create anonymous or organization-wide sharing links. Optional: Send an email from a shared mailbox (V2), with authorized mailbox access and send permissions.
4. Optional attachment only if policy permits: SharePoint Get file content using identifier, attachment Name = filename, Content = File Content dynamic value. Do not double encode base64. Check tenant and connector message size limits; use link-only for oversized files.
5. On successful action update SentAt and Status Sent. This means connector accepted the message, not proof of inbox delivery.
6. On failed/timed out send mark NeedsReview and notify IT through an independent channel. Disable automatic retries on the send action where configurable; ambiguous failures can send duplicates. Never automatically reset Sending to Pending. Check run history and Exchange message trace before manual requeue. A failure after sending but before updating the queue requires reconciliation too.

## Troubleshooting
403: check mailbox delegation and connection identity. 401: repair expired connection. Missing/corrupt attachment: use actual file content, not path or metadata; test opening received workbook. No inbox delivery: check Exchange message trace, quarantine, transport rules and group restrictions. If send succeeds but queue update fails, reconcile before retrying.

References:
https://learn.microsoft.com/en-us/connectors/office365/
https://learn.microsoft.com/en-us/microsoft-365/community/power-automate-send-sharepoint-files-as-attachments
