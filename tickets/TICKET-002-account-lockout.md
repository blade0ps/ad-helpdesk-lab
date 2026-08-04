# TICKET-002: User locked out after failed logons

| Field | Value |
| --- | --- |
| Ticket ID | INC-002 |
| Priority | Medium |
| Category | Account Management |
| Status | Resolved |
| Requester | Derek Patel (dpatel) |
| Technician | C. Thomas |

## Issue reported

Derek: "My account keeps locking me out. I type my password and it says the account is locked. It happened again about an hour after I got unlocked this morning."

## Troubleshooting steps

1. Confirmed the lockout was real and checked the failed-attempt counter:

   ```powershell
   Get-ADUser dpatel -Properties LockedOut, BadPwdCount
   ```

   Account reported LockedOut=True with BadPwdCount at 5.

2. Checked the domain lockout policy to confirm the threshold behavior:

   ```powershell
   Get-ADDefaultDomainPasswordPolicy -Identity corp.lablocal | Select-Object LockoutThreshold, LockoutDuration
   ```

   Threshold is 5 attempts with a 15 minute reset window, so the account locked after five bad passwords and would only age out on its own after 15 minutes.

3. Ran the standard locked-account report to see who else was affected:

   ```powershell
   .\Get-LockedOutUsers.ps1
   ```

   Output:

   ```
   Name        SamAccountName DistinguishedName                                    Enabled
   ----        -------------- -------------------                                   -------
   Derek Patel dpatel         CN=Derek Patel,OU=Sales,OU=Staff,DC=corp,DC=lablocal True
   ```

   Derek was the only locked account in the domain.

4. Derek was mid-report and could not wait 15 minutes, so unlocked manually:

   ```powershell
   Unlock-ADAccount -Identity dpatel
   ```

5. Verified the unlock took and his credentials work again:

   ```
   Get-ADUser dpatel -Properties LockedOut  ->  LockedOut=False, BadPwdCount=0
   Test bind as CORP\dpatel with his password: OK (Secure)
   ```

## Root cause

Wrong password entered repeatedly until the lockout threshold (5 attempts) was reached. The repeat lockouts earlier that morning pointed at a stale cached credential somewhere on his machine re-using an old password.

## Resolution

Unlocked the account with Unlock-ADAccount and had Derek clear the stale credential (sign out fully and back in once). Account authenticates normally.

## Verification

- LockedOut=False and BadPwdCount reset to 0 after the unlock.
- Test authentication with his existing password succeeded.
- Derek confirmed he logged in without the lockout message and it did not recur.

## Escalation conditions

Escalate to Tier 2 if: the account re-locks within minutes of being unlocked (points at a cached credential or a service/script authenticating as the user with an old password), or if multiple users lock out at the same time (points at a domain-wide issue, not individual user error).