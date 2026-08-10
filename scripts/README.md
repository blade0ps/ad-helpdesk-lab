# Scripts

PowerShell scripts used in the lab. Both scripts were written and tested against DC01 and are used in the ticket work.

- `New-LabUsers.ps1`: bulk-creates the lab user accounts listed in `users.csv`. Idempotent: accounts that already exist are skipped, so it is safe to re-run. Run on DC01 in an elevated PowerShell with the ActiveDirectory module: `.\New-LabUsers.ps1`. Every account gets the default lab password and is set to change it at first logon.
- `Get-LockedOutUsers.ps1`: reports every locked-out domain account (used in TICKET-002). Run on DC01 in an elevated PowerShell: `.\Get-LockedOutUsers.ps1`.
- `users.csv`: input for New-LabUsers.ps1. Columns: `FirstName,LastName,UserName,OU`. The OU field is quoted because the distinguished name contains commas.

Group memberships are not part of New-LabUsers.ps1. The security groups (GG-IT, GG-Sales, GG-HR) are added separately as part of the onboarding flow (see TICKET-003).
