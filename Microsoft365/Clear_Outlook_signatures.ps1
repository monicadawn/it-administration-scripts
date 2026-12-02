# PURPOSE: Back up and remove local Outlook signatures and clear default signature registry values.
# RUN: Run as the affected Windows user. Save Outlook work first; the script force-closes Outlook.
# BACKUP: Attempts to copy signatures to Desktop/Old-Outlook-Signatures-Backup before removal.
# CAUTION: Original error handling suppresses copy errors and does not verify backup success.
# CAUTION: Make a separate verified copy of needed signatures before running this script.
# SCOPE: Current user only, local Signatures folder and Office 16.0 Outlook profile registry keys.
# NOTES: No user-specific configuration is required. Signature redeployment requires your own setup.
# PRIVACY: Backup files may contain real names, addresses and phone numbers; do not commit them.
# REVIEW: Original commands retained; only notes and generic display text changed. Not run here.

# Clear local Outlook signatures for the logged-in user
$SigPath = "$env:APPDATA\Microsoft\Signatures"
$BackupPath = "$env:USERPROFILE\Desktop\Old-Outlook-Signatures-Backup"

Write-Host "Backing up existing Outlook signatures..."

if (Test-Path $SigPath) {
    New-Item -ItemType Directory -Path $BackupPath -Force | Out-Null
    Copy-Item "$SigPath\*" $BackupPath -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$SigPath\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Old signatures backed up to: $BackupPath"
} else {
    Write-Host "No local signature folder found."
}

Write-Host "Clearing Outlook default signature registry settings..."

$OfficeVersions = @("16.0")

foreach ($Version in $OfficeVersions) {
    $ProfilesPath = "HKCU:\Software\Microsoft\Office\$Version\Outlook\Profiles"

    if (Test-Path $ProfilesPath) {
        Get-ChildItem $ProfilesPath -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
            Remove-ItemProperty -Path $_.PSPath -Name "New Signature" -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path $_.PSPath -Name "Reply-Forward Signature" -ErrorAction SilentlyContinue
        }
    }
}

Write-Host "Closing Outlook..."
Stop-Process -Name OUTLOOK -Force -ErrorAction SilentlyContinue

Write-Host "Old Outlook signatures cleared. Reopen Outlook and use your configured signature-management process to apply the new signature."