# Deployment acceptance tests

All tests are planned, not executed in a tenant.

| Scenario | Expected result |
|---|---|
| Sunday schedule | Prior Monday-Friday dates in Central time |
| Failed leave export | No report published |
| Failed Azure job | IT alert, no delivery |
| Missing source week | Hold for quality review |
| Successful job | Workbook in restricted library, pending delivery record |
| Duplicate weekly run | Existing report key reconciled, no duplicate mail |
| Link email | Authorized recipient opens workbook; unauthorized account denied |
| Attachment test | Fictional workbook opens correctly |
| Shared mailbox denied | NeedsReview, report remains accessible |
| Email timeout | No blind retry; reconcile message trace |
| Queue update failure after send | Sending item reviewed manually |
| Unauthorized request | Rejected, no report generated |

Record run IDs, actual results and evidence without committing employee information.
