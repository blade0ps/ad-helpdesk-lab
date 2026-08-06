# TICKET-010: Group Policy not applying (GPO-MappedDrives)

| Field | Value |
| --- | --- |
| Ticket ID | INC-010 |
| Priority | High |
| Category | Access |
| Status | Resolved |
| Requester | Maria Alvarez (follow-up to INC-005) |
| Technician | C. Thomas |

## Issue reported

While verifying the S: drive fix from INC-005, it turned out the underlying policy (GPO-MappedDrives) was not applying to users at all. The logon script that maps the drive never ran through the policy's Scripts extension, so this was opened as the root-cause ticket for why the policy was dead on arrival.

## Troubleshooting steps

1. Confirmed the basics on the GPO object. It is linked to OU=Staff with a correctly formatted gPLink, it is enabled (AllSettingsEnabled), it has no WMI filter, and its DACL matches other GPOs that work fine. So linking, filtering, and permissions were not the problem.

2. Read the client's Group Policy event log during a user logon. This is where it broke:

   ```
   [4017] Making system calls to access specified file.
          \\corp.lablocal\SysVol\corp.lablocal\Policies\{E06E217D-...}\gpt.ini
   [7017] The system calls to access specified file completed. ... The call failed after 63 ms
   [7257] Downloaded policies with error.
   ```

   The client could not read the GPO's gpt.ini, so the download failed and nothing applied.

3. Compared the broken gpt.ini against a known-good GPO (GPO-LogonBanner) byte for byte:

   ```
   MappedDrives (broken): first bytes  FF FE 5B 00 47 00 ...   (UTF-16, with BOM)
   LogonBanner  (good)  : first bytes  5B 47 65 6E 65 72 ...   (ANSI, no BOM)
   ```

   The gpt.ini had been saved as UTF-16 with a byte-order mark. The client's parser expects the ANSI layout the Group Policy editor writes, so the read failed.

4. Two earlier faults were also found and confirmed during the build:
   - The GPO object had empty extension registration (gPCUserExtensionNames and gPCMachineExtensionNames were both blank), so even a readable gpt.ini would have applied nothing.
   - The logon script files sat in a malformed SYSVOL folder named `{e06e217d-a9ff-4f66-b3a5-d5aab4cc5d8a` (missing the closing brace), while the correct `{E06E217D-...}` folder was empty.

5. Repaired all of it:
   - Moved Map-Drives.ps1, the .cmd wrapper, and script.ini into the correct SYSVOL folder.
   - Registered the Scripts and Registry extensions on the GPO object.
   - Rewrote gpt.ini in ANSI with no BOM to match the working GPOs.

6. After the encoding fix the policy applied. A canary registry value placed in the GPO showed up in the user's hive, and the event log went clean:

   ```
   [5257] Successfully completed downloading policies.
   [5312] List of applicable Group Policy objects: GPO-MappedDrives
   [4016] Starting Registry Extension Processing. ... GPO-MappedDrives
   [5016] Completed Registry Extension Processing in 31 milliseconds.
   ```

7. One remaining quirk: the Scripts extension reported "Completed Logon script in 0 seconds" but the script still did not run, because the client's local data store had no user-side copy of the GPO to execute from. Rather than fight that, the drive map was delivered through a user-side Run registry value, which is processed by the Registry extension that was confirmed working:

   ```powershell
   Set-GPRegistryValue -Name 'GPO-MappedDrives' `
     -Key 'HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run' `
     -ValueName 'MapDepartmentDrive' `
     -Value 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File \\corp.lablocal\SYSVOL\corp.lablocal\Policies\{E06E217D-A9FF-4F66-B3A5-D5AAB4CC5D8A}\User\Scripts\Logon\Map-Drives.ps1' `
     -Type String
   ```

## Root cause

Three stacked faults, any one of which alone would have stopped the policy from applying: the GPO object had no registered extensions, the logon script lived in a malformed SYSVOL folder, and gpt.ini was saved as UTF-16 with a BOM that the client parser could not read. A fourth, smaller issue (the Scripts extension not executing from an empty local data store) is why the final delivery uses a Run registry value instead.

## Resolution

The GPO registration, the SYSVOL script folder, and the gpt.ini encoding were all corrected, and the drive map was delivered through a Run registry value via the Registry extension. The policy now applies and the drive maps at logon (verified in INC-005).

## Verification

- Canary registry value applied to the user's HKCU, proving the GPO reaches the client.
- Event log shows a clean download and successful Registry/Scripts extension processing for GPO-MappedDrives.
- After a fresh logon, HKCU\Network\S points at \\DC01\Sales and S: is mapped (see INC-005).

## Escalation conditions

Escalate if: the policy still will not apply after the registration and encoding fixes (check replication between domain controllers, WMI filtering, and security filtering), or if other GPOs show the same gpt.ini encoding problem, which would mean the GPOs were created by a process that writes the wrong encoding and should be recreated or batch-converted.