# TICKET-008: New network printer set up by TCP/IP port

| Field | Value |
| --- | --- |
| Ticket ID | INC-008 |
| Priority | Low |
| Category | Hardware |
| Status | Resolved |
| Requester | Nina Petrova (HR) |
| Technician | C. Thomas |

## Issue reported

HR (Nina Petrova) asked for the new front-desk printer to be set up on CLIENT01 so staff can print to it. The printer is network-attached at 10.0.10.50.

## Troubleshooting steps

1. Confirmed the Print Spooler service is running before making changes:

   ```
   Status   Name   DisplayName
   ------   ----   -----------
   Running  Spooler  Print Spooler
   ```

2. Checked what was already installed so the new queue would not collide:

   ```
   Name                   PortName
   ----                   --------
   Microsoft Print to PDF PORTPROMPT:
   ```

   Only the built-in PDF printer exists. No conflict.

3. Created a standard TCP/IP port for the printer address:

   ```powershell
   Add-PrinterPort -Name 'IP_10.0.10.50' -PrinterHostAddress '10.0.10.50'
   ```

   ```
   Name          PrinterHostAddress
   ----          ------------------
   IP_10.0.10.50 10.0.10.50
   ```

4. Added the printer queue. The first attempt used the Universal Print Class Driver and did not take, so the IPP Class Driver (already present on the machine) was used instead:

   ```powershell
   Add-Printer -Name 'Front-Desk-Printer' -DriverName 'Microsoft IPP Class Driver' -PortName 'IP_10.0.10.50'
   ```

5. Verified the final state:

   ```
   Name:               Front-Desk-Printer
   PortName:           IP_10.0.10.50
   DriverName:         Microsoft IPP Class Driver
   PrinterStatus:      Normal
   ```

## Root cause

New network printer to provision. Set up as a standard TCP/IP port queue pointing at the printer's address.

## Resolution

Port IP_10.0.10.50 and the printer queue Front-Desk-Printer were created on CLIENT01 and the queue reports Status Normal. One honest note for the lab: there is no physical printer actually sitting at 10.0.10.50, so the queue is correctly built but a test page would spool to a device that is not there. In a real environment the next step would be installing the vendor driver and printing a test page to confirm end to end.

## Verification

- Get-PrinterPort shows IP_10.0.10.50 pointing at 10.0.10.50.
- Get-Printer shows Front-Desk-Printer on that port with Status Normal.
- Nina confirmed the queue is available for staff to select. Physical print test is not possible in the offline lab and was documented as such.

## Escalation conditions

Escalate if: the queue is created but jobs stay in error or the printer shows Offline when a real device is attached (check the port protocol, SNMP status, and any firewall on the printer), or if the device requires a specific vendor driver that is not installed (download and install it, then repoint or recreate the queue).