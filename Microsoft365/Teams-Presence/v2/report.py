"""Aggregate normalized daily coverage by reporting period; full-day approved leave only."""
import argparse
import csv
from datetime import date, timedelta
from collections import defaultdict

def window(end, mode):
    if mode == 'weekly':
        if end.weekday() != 4:
            raise ValueError('Weekly end date must be Friday')
        return end-timedelta(days=4), end
    return end-timedelta(days=89), end

def summarize(daily, holidays, pto, start, end):
    totals = defaultdict(lambda: dict(ScheduledMinutes=0, KnownMinutes=0, UnknownMinutes=0, ExcludedDays=0, ReportedDays=0))
    seen = set()
    for row in daily:
        day = date.fromisoformat(row['DateCentral'])
        if not start <= day <= end or day.weekday() >= 5:
            continue
        key = (row['EmployeeId'], day)
        if key in seen:
            raise ValueError('Duplicate employee/day')
        seen.add(key)
        t = totals[row['EmployeeId']]
        if day in holidays or key in pto:
            t['ExcludedDays'] += 1
            continue
        known = sum(float(row[k]) for k in ('AwayMinutes','InactiveMinutes','OtherMinutes'))
        unknown = float(row['UnknownMinutes'])
        import math
        if not all(math.isfinite(x) and x >= 0 for x in [known,unknown]):
            raise ValueError('Invalid minutes')
        t['ScheduledMinutes'] += known+unknown
        t['KnownMinutes'] += known
        t['UnknownMinutes'] += unknown
        t['ReportedDays'] += 1
    return [dict(EmployeeId=k, **v, CoveragePercent=round(100*v['KnownMinutes']/v['ScheduledMinutes'],2) if v['ScheduledMinutes'] else '') for k,v in sorted(totals.items())]

def read(path):
    with open(path, newline='', encoding='utf-8-sig') as f:
        return list(csv.DictReader(f))

def main():
    p = argparse.ArgumentParser(description=__doc__)
    for arg in ('daily','holidays','pto','end','output'):
        p.add_argument('--'+arg, required=True)
    p.add_argument('--mode', choices=['weekly','rolling90'], required=True)
    a = p.parse_args()
    start,end = window(date.fromisoformat(a.end),a.mode)
    holidays = {date.fromisoformat(r['Date']) for r in read(a.holidays)}
    pto = {(r['EmployeeId'],date.fromisoformat(r['Date'])) for r in read(a.pto) if r['Status']=='Approved'}
    rows = summarize(read(a.daily),holidays,pto,start,end)
    with open(a.output,'x',newline='',encoding='utf-8') as f:
        w = csv.DictWriter(f,fieldnames=['EmployeeId','ScheduledMinutes','KnownMinutes','UnknownMinutes','ExcludedDays','ReportedDays','CoveragePercent'])
        w.writeheader()
        w.writerows(rows)

if __name__ == '__main__':
    main()
