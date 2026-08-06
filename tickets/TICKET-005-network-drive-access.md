# TICKET-005: Network drive (S:) not mapping at logon

| Field | Value |
| --- | --- |
| Ticket ID | INC-005 |
| Priority | Medium |
| Category | Access |
| Status | Resolved |
| Requester | Maria Alvarez (Sales) |
| Technician | C. Thomas |

## Issue reported

Maria logs into CLIENT01 and her S: drive (the Sales share) is not there. She says it used to show up and now "This PC" only has the local drives. She needs S: back to reach the Sales folder.

## Troubleshooting steps

1. Checked her current drive mappings in the session:

   ```
   C:\Users\malvarez> net use

   New connections will be remembered.

   There are no entries in the list.
   ```

   No S: mapping exists.

2. Confirmed her group membership. The S: map is driven by group membership, so first made sure she is actually in the right group:

   ```
   C:\Users\malvarez> whoami /groups | findstr "GG-Sales"

   CORP\GG-Sales
   ```

   She is a member, so the mapping condition is satisfied. This rules out a membership problem.

3. The S: map is delivered by Group Policy (GPO-MappedDrives, a logon script). Checked whether the policy was reaching her at all. It was not. The GPO object itself was misconfigured, which is written up separately as INC-010 (empty extension registration, a malformed SYSVOL script folder, and a gpt.ini saved in the wrong encoding).

4. Fixed the policy delivery (details in INC-010) and re-tested with a fresh logon.

5. After the fix, checked the persistent mapping record in her profile:

   ```
   HKCU\Network\S : EXISTS -> \\DC01\Sales
   ```

   The mapping is now being created at logon.

## Root cause

The GPO-MappedDrives policy was not applying to the user, so the logon script that maps S: never ran. The GPO-side faults are covered in INC-010.

## Resolution

Repaired the policy delivery so the logon script runs, and confirmed the mapping is created. S: now maps to \\DC01\Sales at logon for members of GG-Sales.

## Verification

- `net use` in a fresh session shows S: mapped to \\DC01\Sales.
- The persistent mapping record (HKCU\Network\S) is present and points at \\DC01\Sales.
- Maria confirmed she can open her Sales files from S: again.

## Escalation conditions

Escalate if: the mapping works for some users but not others (points at security filtering or WMI scoping on the GPO), if S: maps but access is denied (that is NTFS/share permissions on \\DC01\Sales, a different fix), or if the policy stops applying again after a change (re-check the GPO registration and links).