# 04: AD Structure (OUs, Users, Groups, Share, GPOs)

This document covers the Active Directory structure built on DC01 after the domain promotion: organizational units, security groups, user accounts, the Sales department share, the password and lockout policy, and two custom group policy objects. Everything was built with PowerShell against the domain controller, so every step below is reproducible and the output is verbatim from DC01.

![ADUC OU structure](<images/ADUC OU structure.png>)

## Step 1: Organizational Units

Created the OU structure first, before any accounts, so everything lands in the right place from the start:

- `Staff` with three child OUs: `IT`, `Sales`, `HR` (one per department)
- `Disabled-Users` (offboarded accounts get moved here instead of being deleted; see TICKET-004)
- `Groups` (holds the security groups)

```powershell
New-ADOrganizationalUnit -Name 'Staff' -Path 'DC=corp,DC=lablocal'
New-ADOrganizationalUnit -Name 'IT'    -Path 'OU=Staff,DC=corp,DC=lablocal'
New-ADOrganizationalUnit -Name 'Sales' -Path 'OU=Staff,DC=corp,DC=lablocal'
New-ADOrganizationalUnit -Name 'HR'    -Path 'OU=Staff,DC=corp,DC=lablocal'
New-ADOrganizationalUnit -Name 'Disabled-Users' -Path 'DC=corp,DC=lablocal'
New-ADOrganizationalUnit -Name 'Groups' -Path 'DC=corp,DC=lablocal'
```

Validation: `Get-ADOrganizationalUnit -Filter *` returns the full tree:

```
Domain Controllers  OU=Domain Controllers,DC=corp,DC=lablocal
Staff               OU=Staff,DC=corp,DC=lablocal
IT                  OU=IT,OU=Staff,DC=corp,DC=lablocal
Sales               OU=Sales,OU=Staff,DC=corp,DC=lablocal
HR                  OU=HR,OU=Staff,DC=corp,DC=lablocal
Disabled-Users      OU=Disabled-Users,DC=corp,DC=lablocal
Groups              OU=Groups,DC=corp,DC=lablocal
```

## Step 2: Security Groups

One global security group per department, created in the Groups OU:

```powershell
New-ADGroup -Name 'GG-IT'    -SamAccountName 'GG-IT'    -GroupScope Global -GroupCategory Security -Path 'OU=Groups,DC=corp,DC=lablocal'
New-ADGroup -Name 'GG-Sales' -SamAccountName 'GG-Sales' -GroupScope Global -GroupCategory Security -Path 'OU=Groups,DC=corp,DC=lablocal'
New-ADGroup -Name 'GG-HR'    -SamAccountName 'GG-HR'    -GroupScope Global -GroupCategory Security -Path 'OU=Groups,DC=corp,DC=lablocal'
```

These groups do the real work later: GG-Sales controls access to the Sales share (step 4) and decides who gets the S: drive mapped at logon (step 6).

Validation: the three GG- groups exist under OU=Groups.

## Step 3: User Accounts (bulk creation)

Twelve accounts through ADUC would be tedious and easy to get wrong, so I wrote `scripts/New-LabUsers.ps1` to create them in bulk from `scripts/users.csv`. The script:

- reads `users.csv` (columns: FirstName, LastName, UserName, OU; the OU field is quoted because distinguished names contain commas)
- skips accounts that already exist, so it is safe to re-run
- creates each account in the OU listed in the CSV, with the default lab password and "user must change password at next logon"
- tags every account with a description saying it was created by the script

After the accounts existed, each user was added to their department group:

```powershell
Add-ADGroupMember -Identity 'GG-IT'    -Members 'ohaddad', 'gliu', 'treyes'
Add-ADGroupMember -Identity 'GG-Sales' -Members 'malvarez', 'dpatel', 'skim', 'mbell', 'aroy', 'vsalas'
Add-ADGroupMember -Identity 'GG-HR'    -Members 'npetrova', 'jokafor', 'hbrandt'
```

Three accounts in IT, six in Sales, three in HR. The onboarding flow for a new hire (same script, one new CSV row, plus the group add) is worked as a real ticket in TICKET-003.

Validation: group membership and account counts match the design:

```
GG-IT: 3 members (ohaddad, gliu, treyes)
GG-Sales: 6 members (malvarez, dpatel, skim, mbell, aroy, vsalas)
GG-HR: 3 members (npetrova, jokafor, hbrandt)

OU=IT,OU=Staff,DC=corp,DC=lablocal      = 3
OU=Sales,OU=Staff,DC=corp,DC=lablocal   = 5   (six created; vsalas later moved to Disabled-Users, see TICKET-004)
OU=HR,OU=Staff,DC=corp,DC=lablocal      = 3
OU=Disabled-Users,DC=corp,DC=lablocal   = 1
```

## Step 4: Sales Department Share

Created the department share on DC01 at `C:\Shares\Sales`, shared as `Sales` (reached as `\\DC01\Sales`, and as S: once the drive map GPO runs):

```powershell
New-Item -Path 'C:\Shares\Sales' -ItemType Directory
New-SmbShare -Name 'Sales' -Path 'C:\Shares\Sales' -Description 'Sales department share (lab)' -FullAccess 'Everyone'
```

The share-level permission is set to Everyone on purpose: in a Windows share the effective permission is the most restrictive of the share and NTFS permissions, so the share level is left open and the real control lives in NTFS:

```powershell
icacls 'C:\Shares\Sales' /inheritance:r
icacls 'C:\Shares\Sales' /grant 'CORP\GG-Sales:(OI)(CI)M' 'BUILTIN\Administrators:F' 'NT AUTHORITY\SYSTEM:F' 'CORP\Domain Admins:F'
```

Result: GG-Sales gets Modify, everyone else with a need (admins, SYSTEM, Domain Admins) keeps Full control. Two sample files (Customer-Calllog.txt, Sales-Q4-Notes.txt) were added so the share has content to test against.

Validation:

```powershell
Get-SmbShare -Name 'Sales' | Format-List Name, Path, Description
Get-SmbShareAccess -Name 'Sales'
(Get-Acl 'C:\Shares\Sales').Access | Format-Table IdentityReference, FileSystemRights -AutoSize
```

```
Name        : Sales
Path        : C:\Shares\Sales
Description : Sales department share (lab)

AccountName    AccessControlType AccessRight
-----------    ----------------- -----------
Everyone       Allow             Full

IdentityReference         FileSystemRights
-----------------         ----------------
NT AUTHORITY\SYSTEM       FullControl
BUILTIN\Administrators    FullControl
CORP\Domain Admins       FullControl
CORP\GG-Sales             Modify, Synchronize
```

![Sales share NTFS permissions](<images/Sales Share NTFS.png>)

## Step 5: Password and Lockout Policy

Tightened the default domain password policy so lockout behavior is deliberate. This is what makes the TICKET-002 scenario work the way a real help desk sees it:

```powershell
Set-ADDefaultDomainPasswordPolicy -Identity corp.lablocal `
    -LockoutThreshold 5 -LockoutDuration 00:15:00 -LockoutObservationWindow 00:15:00 `
    -MinPasswordLength 7 -ComplexityEnabled $true
```

Validation:

```powershell
Get-ADDefaultDomainPasswordPolicy -Identity corp.lablocal |
    Format-List LockoutThreshold, LockoutDuration, LockoutObservationWindow, MinPasswordLength, ComplexityEnabled
```

```
LockoutThreshold         : 5
LockoutDuration          : 00:15:00
LockoutObservationWindow : 00:15:00
MinPasswordLength        : 7
ComplexityEnabled        : True
```

Five bad attempts lock the account, and it stays locked for 15 minutes unless an admin unlocks it.

## Step 6: Group Policy Objects

Two custom GPOs, both verified as linked and enabled:

**GPO-LogonBanner** (linked to the corp.lablocal domain): shows a legal banner on the console logon screen of every domain-attached machine.

```powershell
New-GPO -Name 'GPO-LogonBanner'
Set-GPRegistryValue -Name 'GPO-LogonBanner' -Key 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' `
    -ValueName 'LegalNoticeCaption' -Value 'corp.lablocal' -Type String
Set-GPRegistryValue -Name 'GPO-LogonBanner' -Key 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' `
    -ValueName 'LegalNoticeText' -Value 'Authorized users only. All activity on this system is logged and monitored.' -Type String
```

**GPO-MappedDrives** (linked to the Staff OU): maps the S: drive for Sales staff at logon. The mapping is delivered by a user-side Run registry value that the policy applies at logon, and that Run value executes a logon script. The script checks the user's group memberships and only maps the drive for GG-Sales members:

```powershell
# Map-Drives.ps1 (runs at user logon)
$groups = whoami /groups /fo csv | ConvertFrom-Csv
$sales = $groups | Where-Object { $_.'Group Name' -eq 'CORP\GG-Sales' }
if ($sales) {
    net use S: /delete /y 2>$null
    net use S: \\DC01\Sales /persistent:yes
}
```

This GPO took the most work to get actually applying, and it is written up end to end as TICKET-010. Short version: the GPO object initially had no registered extensions, the script landed in a malformed SYSVOL folder (the folder name was missing its closing brace), and the GPO's gpt.ini was saved as UTF-16 with a byte-order mark that the client's parser could not read. All three were fixed. Because the Scripts extension still would not execute the script from an empty local data store, the mapping is delivered through the Run registry value (Registry extension) instead, which is confirmed working. Verifying GPOs on the client and not just in GPMC is what caught all of it.

Links verified with a raw attribute read (the `gPLink` attribute on each container; note that gPLink is single-valued, so multiple links are packed into one string):

```
DC=corp,DC=lablocal:
  [LDAP://CN={31B2F340-016D-11D2-945F-00C04FB984F9},CN=Policies,CN=System,DC=corp,DC=lablocal;0]   (Default Domain Policy)
  [LDAP://CN={523E46B1-53BD-45F1-94C4-2402420166BE},CN=Policies,CN=System,DC=corp,DC=lablocal;0]   (GPO-LogonBanner)

OU=Staff,DC=corp,DC=lablocal:
  [LDAP://CN={E06E217D-A9FF-4F66-B3A5-D5AAB4CC5D8A},CN=Policies,CN=System,DC=corp,DC=lablocal;0]   (GPO-MappedDrives)
```

Validation:

```powershell
Get-GPO -All | Select-Object DisplayName, Id, GpoStatus
```

```
DisplayName                       Id                                     GpoStatus
-----------                       --                                     ---------
Default Domain Policy             31b2f340-016d-11d2-945f-00c04fb984f9   AllSettingsEnabled
GPO-LogonBanner                   523e46b1-53bd-45f1-94c4-2402420166be   AllSettingsEnabled
Default Domain Controllers Policy 6ac1786c-016f-11d2-945f-00c04fb984f9   AllSettingsEnabled
GPO-MappedDrives                  e06e217d-a9ff-4f66-b3a5-d5aab4cc5d8a   AllSettingsEnabled
```

The GPO report for each custom GPO confirms the link target (corp.lablocal for the banner, the Staff OU for the drive map), both enabled. The banner itself is confirmed on the CLIENT01 logon screen; it was seen live in the remote session worked in TICKET-009.

![GPO logon banner applied](<images/GPO Logon Banner Applied.png>)

![GPMC linked GPOs](<images/GPMC Linked GPOs.png>)

## What This Structure Feeds

Everything above is the working environment for the ten tickets in `/tickets`: account management (password resets, lockouts, onboarding, offboarding), share access, and policy application all run against this exact structure.