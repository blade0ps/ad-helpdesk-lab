# TICKET-009: Remote assistance session (RDP)

| Field | Value |
| --- | --- |
| Ticket ID | INC-009 |
| Priority | Medium |
| Category | Access |
| Status | Resolved |
| Requester | Derek Patel (Sales) |
| Technician | C. Thomas |

## Issue reported

Derek needed hands-on-keyboard help with something on CLIENT01 and could not walk over to the machine. The request was to reach CLIENT01 remotely and work it directly, which means a Remote Desktop (RDP) session.

## Troubleshooting steps

1. Checked whether RDP was available on CLIENT01. It was disabled by default, so it had to be enabled. This was done remotely over WinRM (no console access needed):

   ```powershell
   Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections -Value 0
   Set-Service TermService -StartupType Automatic
   Start-Service TermService
   ```

2. The Remote Desktop service (TermService) was already running, so starting it did nothing and the machine still did not listen on 3389. It needed a restart to pick up the registry change:

   ```powershell
   Restart-Service TermService -Force
   ```

   After the restart, port 3389 was listening and reachable from the host.

3. Granted the right to log on remotely. RDP logon requires the account to be a local administrator or a member of the Remote Desktop Users group, so the support account was added:

   ```powershell
   Add-LocalGroupMember -Group 'Remote Desktop Users' -Member 'CORP\malvarez'
   ```

4. Connected from the host with mstsc to 10.0.10.11. The first connection presented the self-signed certificate warning (expected in a lab with no internal PKI), which was accepted.

5. Logged in and worked the session remotely. The desktop loaded, the logon banner appeared, and the drive mapping from the GPO was observable live in the session.

## Root cause

RDP was disabled by default on the client and the support account had no remote logon rights. Both had to be configured before a remote session could be established.

## Resolution

RDP was enabled (fDenyTSConnections=0, TermService set to Automatic and restarted so it listened on 3389), the support account was added to the local Remote Desktop Users group, and a successful mstsc session to CLIENT01 was established and used.

## Verification

- Port 3389 confirmed listening and reachable after the TermService restart.
- The RDP session connected, authenticated, and reached the desktop.
- The session was interactive: banner, desktop, and the S: drive mapping were all observed live, confirming both RDP and the policy delivery from INC-005/INC-010.

## Escalation conditions

Escalate if: RDP is enabled but the session is refused (check the user's remote logon rights, Network Level Authentication, and the firewall rule for Remote Desktop), or if the session connects but is sluggish (that is a bandwidth or display-protocol issue on the link, not an RDP configuration issue).