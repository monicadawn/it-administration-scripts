#!/usr/bin/env bash
# PURPOSE: Pull raw Teams presence JSON from Azure Storage without email delivery.
# EDIT: Replace STORAGE_ACCOUNT_NAME_HERE below with your private storage account name.
# REQUIREMENTS: Azure Cloud Shell Bash; signed-in identity with Storage Blob Data Reader.
# RUN: bash Pull-Teams-Presence.sh YYYY/MM (UTC month); omit month for current UTC month.
# OUTPUT: A .tar.gz archive path to download using the Cloud Shell file menu.
# EFFECT: Reads Azure blobs only. Temporary extracted files are removed; archive is retained.
# PRIVACY: Archive contains employee presence data. Do not commit it to GitHub.
# NOTES: This downloads detail only, not the Excel report. See DOWNLOAD.md for both methods.
set -euo pipefail

# Run in Azure Cloud Shell (Bash). Pass a UTC month, or omit it for the current UTC month.
# Example: bash Pull-Teams-Presence.sh 2026/11
month=${1:-$(date -u +%Y/%m)}
if [[ ! "$month" =~ ^[0-9]{4}/(0[1-9]|1[0-2])$ ]]; then
  printf 'Enter a UTC month in YYYY/MM format.\n' >&2
  exit 2
fi

report_dir=$(mktemp -d "$HOME/teams-presence.XXXXXX")
trap 'rm -rf -- "$report_dir"' EXIT
az storage blob download-batch \
  --account-name STORAGE_ACCOUNT_NAME_HERE \
  --source teams-presence \
  --destination "$report_dir" \
  --auth-mode login \
  --pattern "$month/*.json" \
  --only-show-errors \
  --output none

count=$(find "$report_dir" -type f -name '*.json' | wc -l)
if (( count == 0 )); then
  printf 'No snapshots found for UTC month %s.\n' "$month" >&2
  exit 1
fi
tar -czf "${report_dir}.tar.gz" -C "$report_dir" .
printf 'Snapshots downloaded: %s\nDownload this archive: %s\n' "$count" "${report_dir}.tar.gz"
