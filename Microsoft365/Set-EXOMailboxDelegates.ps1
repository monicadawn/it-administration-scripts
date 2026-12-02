# PURPOSE: Grant missing Full Access and Send As permissions for the listed mailboxes and delegates.
# SETUP: Install ExchangeOnlineManagement, then edit the mailbox and delegate addresses below.
# PLACEHOLDERS: mailbox@example.com and user1@example.com through user4@example.com are fictional.
# RUN: Run this file in PowerShell and sign in with an authorized Exchange administrator account.
# EFFECT: Every listed delegate receives BOTH permissions on EVERY listed mailbox immediately.
# NOTES: Outlook automapping remains enabled. This original workflow has no preview switch.
# NOTES: Existing allow/deny checks are preserved. A failure can leave one permission applied.
# VERIFY: Review the output and verify both permission types in Exchange after execution.
# PRIVACY: Share this generic copy only; keep populated addresses and output private.
# REVIEW: Only identifying values and comments were changed; not executed against a live tenant here.

<#
.SYNOPSIS
    Grants Full Access (Read and manage) and Send As in Exchange Online.

.EXAMPLE
    .\Set-EXOMailboxDelegates.ps1

    Running the script adds any missing permissions for the addresses below.
    Sign in with an account that can manage Exchange Online mailbox delegation.
#>

& {
    # ==================== EDIT THESE SETTINGS ====================

    # One mailbox address per line. Keep each address in single quotes.
    $Mailboxes = @(
        'mailbox@example.com'
    )

    # Every delegate below gets both permissions on every mailbox above.
    $Delegates = @(
        'user1@example.com'
        'user2@example.com'
        'user3@example.com'
        'user4@example.com'
    )

    # Use $true to enable Outlook automapping when adding Full Access.
    $AutoMapInOutlook = $true

    # ==================== END OF SETTINGS =========================

    $ErrorActionPreference = 'Stop'

    if ($Mailboxes.Count -eq 0 -or $Delegates.Count -eq 0) {
        throw 'Enter at least one mailbox and one delegate in the settings.'
    }

    foreach ($address in ($Mailboxes + $Delegates)) {
        if ($address -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') {
            throw "Check this email address in the settings: '$address'"
        }
    }

    if (-not (Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
        throw 'Install the module first: Install-Module ExchangeOnlineManagement -Scope CurrentUser'
    }

    Import-Module ExchangeOnlineManagement
    Write-Host 'Signing in to Exchange Online...' -ForegroundColor Cyan
    Connect-ExchangeOnline -ShowBanner:$false

    # Resolve every address before granting any permissions.
    $resolvedMailboxes = foreach ($address in ($Mailboxes | Sort-Object -Unique)) {
        $mailbox = Get-EXOMailbox -Identity $address
        if ([string]::IsNullOrWhiteSpace($mailbox.PrimarySmtpAddress)) {
            throw "Could not resolve the mailbox address: $address"
        }
        [string]$mailbox.PrimarySmtpAddress
    }

    $resolvedDelegates = foreach ($address in ($Delegates | Sort-Object -Unique)) {
        $delegate = Get-EXORecipient -Identity $address
        if ([string]::IsNullOrWhiteSpace($delegate.PrimarySmtpAddress)) {
            throw "Could not resolve the delegate address: $address"
        }
        [string]$delegate.PrimarySmtpAddress
    }

    Write-Host 'Adding missing mailbox permissions...' -ForegroundColor Cyan

    $failureCount = 0
    foreach ($mailbox in ($resolvedMailboxes | Sort-Object -Unique)) {
        Write-Host "`nMailbox: $mailbox" -ForegroundColor Cyan

        foreach ($delegate in ($resolvedDelegates | Sort-Object -Unique)) {
            Write-Host "  $delegate" -ForegroundColor Cyan

            try {
                $fullAccess = @()
                try {
                    $fullAccess = @(Get-EXOMailboxPermission -Identity $mailbox -User $delegate |
                        Where-Object { $_.AccessRights -contains 'FullAccess' })
                } catch {
                    # Exchange can return NotFound for a valid delegate with no permission entry.
                    $missingEntry = '"code"\s*:\s*"NotFound"'
                    $missingMessage = 'No permissions were found for the user:\s*' +
                        [regex]::Escape($delegate) + '(?=["\s.]|$)'
                    $errorText = "$($_.Exception.Message) $($_.ErrorDetails.Message)"
                    if ($errorText -notmatch $missingEntry -or $errorText -notmatch $missingMessage) {
                        throw
                    }
                }

                if ($fullAccess | Where-Object { $_.Deny }) {
                    throw 'A Full Access deny entry exists. Review it in Exchange before granting access.'
                }

                if ($fullAccess | Where-Object { -not $_.IsInherited }) {
                    Write-Host '    Full Access: already assigned' -ForegroundColor Green
                } else {
                    Add-MailboxPermission -Identity $mailbox -User $delegate -AccessRights FullAccess -InheritanceType All -AutoMapping $AutoMapInOutlook -Confirm:$false | Out-Null
                    Write-Host '    Full Access: added' -ForegroundColor Green
                }
            } catch {
                $failureCount++
                Write-Host "    Full Access: $($_.Exception.Message)" -ForegroundColor Red
            }

            try {
                $sendAs = @(Get-EXORecipientPermission -Identity $mailbox -Trustee $delegate -AccessRights SendAs)

                if ($sendAs | Where-Object { $_.AccessControlType -eq 'Deny' }) {
                    throw 'A Send As deny entry exists. Review it in Exchange before granting access.'
                }

                if ($sendAs.Count -gt 0) {
                    Write-Host '    Send As: already assigned' -ForegroundColor Green
                } else {
                    Add-RecipientPermission -Identity $mailbox -Trustee $delegate -AccessRights SendAs -Confirm:$false | Out-Null
                    Write-Host '    Send As: added' -ForegroundColor Green
                }
            } catch {
                $failureCount++
                Write-Host "    Send As: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }

    if ($failureCount -gt 0) {
        throw "$failureCount permission check(s) or update(s) failed. See the red lines above."
    }

    Write-Host "`nDone. Both permissions were added or already assigned for every listed delegate." -ForegroundColor Green
}
