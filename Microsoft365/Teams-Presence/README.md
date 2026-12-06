# Teams presence collection and reporting

Notes: This project documents a previously used Azure workflow and provides sanitized copies of its retrieval and weekly reporting scripts. Use it to collect Teams status snapshots and review estimated status durations. It does not measure productivity or prove attendance.

Email delivery did not work in the original setup. Manual download through Azure Cloud Shell is the documented retrieval method. No email-delivery component is included.

## Start here

- [Setup guide](SETUP.md): Entra permissions, Azure resources, snapshot format, reporting and verification.
- [Download from Azure Cloud Shell](DOWNLOAD.md): Pull raw JSON details or an existing Excel workbook to your computer without email.
- [Pull-Teams-Presence.sh](Pull-Teams-Presence.sh): Download a UTC month's raw snapshots and package them as a .tar.gz archive.
- [Build-Weekly-Teams-Presence-Report.ps1](Build-Weekly-Teams-Presence-Report.ps1): Original reporting logic with generic storage configuration and opening notes.

## What is included and what is not

The project owner confirms that the original Azure workflow and Cloud Shell pull script ran successfully, and that the retrieved information was combined into a successful report. Email delivery was the part that did not work. The sanitized public copies have not been independently rerun against a live tenant during publication. The exact original Logic App definition was not recovered, so this is a reconstruction guide, not a one-click deployment template. No live status dashboard is included.

The weekly script produces Weekly, Daily, Coverage and Method worksheets. It reads existing snapshots; it does not collect presence, retrieve Teams usage counts, integrate ActivTrak, exclude PTO, create monthly reports, or send email.

Its original categories are Away, Inactive, Other and Unknown. Other includes Offline and must not be relabeled Active. Missing samples are not evidence of absence. Employee totals only cover days on which the employee ID was requested, so always inspect the Coverage worksheet.

## Public and private files

All public configuration uses placeholders. Keep populated copies outside the public checkout. Do not commit employee names, real object IDs, tenant configuration, raw snapshots, generated reports, credentials, or signed download URLs. Restrict Azure data access to authorized people and define a retention period appropriate to your organization.

Downloaded data remains private even when the scripts used to retrieve it are public.

## Reporting v2 extension

See [weekly and rolling reporting](v2/README.md) for the local coverage summary prototype, approved full-day leave exclusions, scheduling and secure report retrieval. The original scripts remain unchanged.
