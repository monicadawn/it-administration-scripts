# Approved PTO and holidays

Create restricted Microsoft Lists for Company Holidays (Date, Label) and Approved Leave (EmployeeId, Date, Status). Use date-only fields in the reporting time zone; one row per full day. HR owns approval and corrections. Do not export medical reasons or personal calendar details. Export the approved records to private CSVs matching the examples, or configure a scheduled Power Automate export to restricted storage. Use a scoped connection and validate date formats and stable employee IDs. An Outlook out-of-office event is not proof of approved PTO. Never infer leave from missing presence.

The prototype supports full-day exclusions only. For partial days, future reporting must intersect actual approved leave intervals with scheduled coverage and sampled intervals. Reconcile roster changes and missing days before publishing. Do not publish raw employee data or real identifiers to GitHub.
