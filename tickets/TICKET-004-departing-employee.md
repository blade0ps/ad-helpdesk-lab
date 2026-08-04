# TICKET-004: Departing employee account disabled and moved

| Field | Value |
| --- | --- |
| Ticket ID | INC-004 |
| Priority | Medium |
| Category | Account Management |
| Status | Resolved |
| Requester | Nina Petrova (HR) |
| Technician | C. Thomas |

## Issue reported

HR (Nina Petrova) submitted the standard offboarding form: Victor Salas (vsalas), last day is today. Account needs to be disabled and moved out of the active structure by end of day so he cannot log in after he leaves.

## Troubleshooting steps

1. Pulled the account's current state before touching it:

   ```powershell
   Get-ADUser vsalas -Properties Enabled, DistinguishedName
   ```

   ```
   Enabled=True
   DistinguishedName=CN=Victor Salas,OU=Sales,OU=Staff,DC=corp,DC=lablocal
   ```

2. Disabled the account. This stops logon immediately and keeps the account and its history for audit:

   ```powershell
   Disable-ADAccount -Identity vsalas
   ```

3. Moved the account to the Disabled-Users OU so the active OUs only contain accounts that can log in:

   ```powershell
   Move-ADObject -Identity 'CN=Victor Salas,OU=Sales,OU=Staff,DC=corp,DC=lablocal' -TargetPath 'OU=Disabled-Users,DC=corp,DC=lablocal'
   ```

   Note: the first move attempt using the samAccountName failed to resolve after the disable ("Cannot find an object with identity"), so the full distinguished name was used instead.

4. Verified the final state:

   ```
   Enabled=False
   DistinguishedName=CN=Victor Salas,OU=Disabled-Users,DC=corp,DC=lablocal
   ```

5. Confirmed authentication is now rejected:

   ```
   Test bind as CORP\vsalas with his existing password: rejected (account disabled)
   ```

## Root cause

Standard offboarding: employee's last day reached, account must be disabled and removed from the active OU structure.

## Resolution

Account disabled and moved to OU=Disabled-Users. Group memberships (GG-Sales) were left in place deliberately: a disabled account cannot use them, and keeping them preserves the audit trail of what he had access to. Memberships can be cleaned up at a later audit once HR confirms he is gone for good.

## Verification

- Account state shows Enabled=False and the new OU location.
- Test authentication with his existing password is rejected.
- Confirmed with HR that the offboarding form is satisfied.

## Escalation conditions

Escalate if: the account is a shared or service login (disabling it could break a process), licensing or mailbox retention questions come up (that is the M365 side, not AD), or the request arrives after the last day with the user still needing access (needs manager approval, not just the HR form).