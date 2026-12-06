# Pilot acceptance tests

All tests are planned, not executed.
- Fictional notice displays in logged-in standard user session.
- Session 0 refuses to run; no hidden popup.
- Same event ID does not repeat; new approved ID displays.
- Expired or malformed notice rejected or skipped.
- Popup closes after timeout or dismissal.
- Offline device receives only a still-valid notice after reconnect.
- Only targeted pilot users receive the notice.
- Teams connector posts example card; disabled banners are not treated as delivery failure.
- Teams unavailable: independent route still works if connected.
- Resolved notice requires approval and a new event ID.
- Rollback disables future jobs; no device restart required.
