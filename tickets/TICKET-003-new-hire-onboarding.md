# TICKET-003: New hire onboarding

| Field | Value |
| --- | --- |
| Ticket ID | INC-003 |
| Priority | Medium |
| Category | Account Management |
| Status | Resolved |
| Requester | James Okafor (HR) |
| Technician | C. Thomas |

## Issue reported

HR (James Okafor) submitted the onboarding form: Alicia Gonzalez starts Monday in Sales. She needs an account before her start date, plus access to the Sales share.

## Troubleshooting steps

1. Added the new hire to the bulk-creation input file, `scripts/users.csv`:

   ```
   Alicia,Gonzalez,agonzalez,"OU=Sales,OU=Staff,DC=corp,DC=lablocal"
   ```

2. Ran the bulk creation script on DC01. The script skips accounts that already exist, so the run also proves there was no duplicate or stale account for her:

   ```powershell
   .\New-LabUsers.ps1
   ```

   Output:

   ```
   SKIP   ohaddad (already exists)
   SKIP   gliu (already exists)
   SKIP   treyes (already exists)
   SKIP   malvarez (already exists)
   SKIP   dpatel (already exists)
   SKIP   skim (already exists)
   SKIP   mbell (already exists)
   SKIP   aroy (already exists)
   SKIP   npetrova (already exists)
   SKIP   jokafor (already exists)
   SKIP   hbrandt (already exists)
   SKIP   vsalas (already exists)
   CREATE agonzalez -> OU=Sales,OU=Staff,DC=corp,DC=lablocal

   Done. Created: 1  Skipped: 12
   ```

3. Added her to the Sales security group. This group controls both access to the Sales share and the S: drive mapping at logon:

   ```powershell
   Add-ADGroupMember -Identity 'GG-Sales' -Members 'agonzalez'
   ```

4. Verified the account landed correctly:

   ```powershell
   Get-ADUser agonzalez -Properties Enabled, DistinguishedName, Description, MemberOf |
       Format-List SamAccountName, Enabled, DistinguishedName, Description, MemberOf
   ```

   ```
   SamAccountName    : agonzalez
   Enabled           : True
   DistinguishedName : CN=Alicia Gonzalez,OU=Sales,OU=Staff,DC=corp,DC=lablocal
   Description       : Lab account created by New-LabUsers.ps1
   MemberOf          : {CN=GG-Sales,OU=Groups,DC=corp,DC=lablocal}
   ```

   GG-Sales membership after the add: malvarez, dpatel, skim, mbell, aroy, vsalas, agonzalez (7 members).

## Root cause

Standard new-hire onboarding: no existing account for the new hire, and department group access needed to be set up before her start date.

## Resolution

Account created in the Sales OU with the bulk script, added to GG-Sales. The default lab password was issued with "user must change password at next logon," so Alicia sets her own password at first sign-in. The S: drive (Sales share) maps automatically at logon through GPO-MappedDrives because she is a GG-Sales member.

## Verification

- Account enabled, correct OU, and tagged as script-created (output above).
- GG-Sales membership confirmed.
- Must-change-at-logon confirmed via the account creation settings in the script.

## Escalation conditions

Escalate if the hire needs access beyond their department (shared resources, admin tooling): that needs manager approval, not just the HR form. Escalate to Tier 2 if account creation or the group add fails, which would point at an OU or group structure problem (see doc 04).