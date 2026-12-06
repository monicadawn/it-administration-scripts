# Weekly and rolling 90-day reporting extension

This additive prototype reads normalized Daily worksheet CSV exports from the existing report. It produces coverage totals, not productivity scores. No live tenant connection is required.

Run from v2:
```sh
python report.py --daily daily.example.csv --holidays holidays.example.csv --pto pto.example.csv --end 2026-12-25 --mode weekly --output demo-summary.csv
```
Use --mode rolling90 for 90 calendar days ending on the specified date (inclusive), with weekdays included. Weekly requires a Friday end date. Output opens in Excel. For real use, combine Daily exports across the requested dates, without duplicate employee/day rows. This prototype only summarizes rows present in the input; absent days are not counted or inferred. Inspect original Coverage sheets and reconcile expected roster/day coverage before relying on results.

Approved full-day PTO and company holidays exclude entire existing daily rows, without double counting overlaps. Partial days, changing schedules and historical roster reconciliation require a future interval-level implementation. Other includes Offline; never treat it as active work. Keep individual records private; use aggregate coverage for operational planning, not employee rankings or disciplinary decisions.

See automation.md for scheduling and retrieval, and calendars.md for approved leave integration. The existing Excel generator is unchanged.
