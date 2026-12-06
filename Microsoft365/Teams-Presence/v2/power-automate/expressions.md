# Power Automate expressions

Rename Compose actions exactly as shown before referencing them. These expressions assume the scheduled flow runs Sunday Central time; add a condition to reject other days or supply explicit dates for manual testing.

LocalNow:
```
convertTimeZone(utcNow(),'UTC','Central Standard Time')
```
Sunday guard:
```
equals(dayOfWeek(outputs('LocalNow')),0)
```
WeekStart:
```
formatDateTime(addDays(outputs('LocalNow'),-6),'yyyy-MM-dd')
```
WeekEnd:
```
formatDateTime(addDays(outputs('LocalNow'),-2),'yyyy-MM-dd')
```
ReportKey:
```
concat('Weekly-',outputs('WeekStart'),'_',outputs('WeekEnd'))
```
Use actual connector dynamic content for job ID, status, output and file identifier; response shapes vary. Do not paste placeholder paths into production.
