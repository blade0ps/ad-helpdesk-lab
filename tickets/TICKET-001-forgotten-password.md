# TICKET-001: User forgot her password

| Field | Value |
| --- | --- |
| Ticket ID | INC-001 |
| Priority | Low |
| Category | Account Management |
| Status | Resolved |
| Requester | Susan Kim (skim) |
| Technician | C. Thomas |

## Issue reported

Susan called the desk: "I locked myself out. I keep typing my password and it says it's wrong." She needed back in before her 2 PM client call.

## Troubleshooting steps

1. Checked the account state first to rule out a lockout:

   ```powershell
   Get-ADUser skim -Properties Enabled, LockedOut
   ```

   Account was enabled and not locked. The password was simply forgotten, not the account locked.

2. Reset the password from the helpdesk account:

   ```powershell
   Set-ADAccountPassword -Identity skim -Reset -NewPassword (ConvertTo-SecureString 'TempLab2026!' -AsPlainText -Force)
   Set-ADUser skim -ChangePasswordAtLogon $true
   ```

   The reset stamped a new password timestamp on the account:

   ```
   pwdLastSet: 134431617757077529
   ```

3. Verified the new password actually authenticates before handing it back. Temporarily cleared the change-at-logon flag, ran a test bind with the temp password, then restored the flag so Susan gets prompted to set her own:

   ```
   Test bind as CORP\skim with the new password: OK (Secure)
   ```

## Root cause

User forgot her password and typed it incorrectly several times. The account was never locked (fewer than five failed attempts), so this was a straight forgotten-credential reset.

## Resolution

Password reset to a temporary one (TempLab2026!) with must-change-at-next-logon enabled, so Susan sets her own password when she signs back in.

## Verification

- pwdLastSet updated on the account immediately after the reset (timestamp above).
- Test authentication with the new password succeeded before handing it to the user.
- Susan logged in, changed to her own password, and confirmed she was back in before her client call.

## Escalation conditions

Escalate to Tier 2 if: the account is also locked out (handle the lockout first, then reset), the reset fails to take, or the user reports the new password failing on more than one machine (points at a cached credential or sync issue, not AD).