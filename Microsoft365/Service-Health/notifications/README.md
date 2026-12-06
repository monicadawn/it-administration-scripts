# Employee outage notifications

Two delivery routes: interactive Windows message box (local PowerShell script) and Teams adaptive card (manual Power Automate setup). No live delivery connector is included. Windows message boxes are not native notification-center toasts.

## Test locally
Open Windows PowerShell as the signed-in standard user. Run .\Show-OutagePopup.ps1 -NoticePath .\notice.example.json from this folder under your organization's approved script policy. The fictional notice expires far in the future for repeatable testing; production notices must expire promptly. The box closes after 30 seconds or dismissal. Repeating the same event ID is suppressed for that Windows profile. To retest, change the fictional event ID. A display attempt is not proof of reading.

## Production workflow
IT reviews Microsoft incident details and approves a short employee-safe notice, audience, workaround and expiry. Use a stable event ID for each approved material update. Send new incidents and verified resolution updates; do not notify for every poll. Never expose private admin-center incident details or credentials. Send only to affected groups, with an explicit approved company-wide option. Use a separate route for critical service failures.

See deployment.md and test-plan.md. Do not treat a Teams or Windows notice as guaranteed delivery.
