#!/usr/bin/env bash
# Download one completed report using signed-in Azure identity.
set -euo pipefail
account=${1:?Storage account required}
blob=${2:?Exact report blob path required}
[[ "$blob" == v2/*.xlsx || "$blob" == weekly/*.xlsx ]] || { echo 'Invalid report path' >&2; exit 2; }
out=$(mktemp -d "$HOME/presence-report.XXXXXX")
az storage blob download --account-name "$account" --container-name management-reports --name "$blob" --file "$out/report.xlsx" --auth-mode login --only-show-errors
printf 'Download: %s/report.xlsx\n' "$out"
