# 03: Client Build and Domain Join (CLIENT01)

## Step 1: Install Windows Client

Installed Windows 11 Enterprise Evaluation on CLIENT01. Chose "Domain join instead" at the Microsoft account sign-in screen to set up a local account instead, since the machine is meant to join corp.lablocal later rather than sync to a personal Microsoft account.

![First User login](<images/Windows 11 login.png>)

Validation: Reached the Windows 11 desktop successfully with a local account.

## Step 2: Rename CLIENT01

Renamed the client computer to CLIENT01 to match my naming plan for this lab, same as I did with the server. I did this through Settings > System > About > Rename this PC, then restarted the machine for the change to take effect.

![PowerShell & Settings](<images/CLIENT01 Name.png>)

Validation: I opened PowerShell and ran hostname to confirm the name shows as CLIENT01. I also checked Settings > System > About again to make sure the device name updated correctly after reboot.

## Step 3: Diagnose Network Mismatch

Ran ipconfig /all on CLIENT01 and discovered it was pulling an IP from a different subnet (192.168.159.128) than DC01's static address (10.0.10.10), despite both VMs appearing to be on VMnet1. Checked VMware's Virtual Network Editor and found VMnet1 was configured with subnet 192.168.159.0/24, which didn't match DC01's 10.0.10.0/24 network.

![Subnet Before](<images/VMnet1 subnet (192.168.159.0).png>)

Validation: Confirmed the root cause was a subnet mismatch between the two VMs rather than a missing network connection.

## Step 4: Correct VMnet1 Subnet

Changed VMnet1's subnet in the Virtual Network Editor from 192.168.159.0/24 to 10.0.10.0/24 to match the network design plan and DC01's existing static IP.

![Subnet After](<images/VMnet1 subnet (10.0.10.0).png>)

Validation: Subnet field confirmed as 10.0.10.0 with mask 255.255.255.0.

## Step 5: Assign Static IP and DNS on CLIENT01

Set CLIENT01 to a static IP of 10.0.10.11 and pointed DNS at DC01 using:

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 10.0.10.11 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 10.0.10.10
```

![Assign IP & DNS](<images/Assign Static IP & DNS.png>)

Validation: Ran ipconfig /all, confirmed IPv4 Address showed 10.0.10.11 and DNS Servers showed 10.0.10.10.

## Step 6: Test Connectivity and Name Resolution

Tested network connectivity and DNS resolution to DC01 using:

```powershell
ping 10.0.10.10 -n 5
nslookup corp.lablocal
```

![Connectivity and Name Resolution](<images/Connectivity and Name Resolution.png>)

Validation: Ping confirmed network reachability. Nslookup confirmed DNS resolution is functioning, with the "Server: UnKnown" line noted as a normal reverse-lookup limitation since no reverse zone is configured on DC01.

## Step 7: Join the Domain

On CLIENT01, went to Settings > System > About > Domain or workgroup, clicked Change, selected Domain, and entered corp.lablocal. When prompted, entered domain administrator credentials to authorize the join, then restarted CLIENT01 when prompted.

![Join Domain Successful](<images/Join the Domain.png>)

Validation: System restarted successfully and returned to a Windows sign-in screen showing "Other user" as an option instead of the local account only.

## Step 8: Sign In With Domain Account

Signed in using the domain administrator account (CORP\Administrator) to confirm the domain join itself was working correctly.
Note: Used the domain admin account here just to confirm the join works. Regular user accounts come later in the AD structure step, and that's what a real workstation login should use.

![Signed In Domain Successful](<images/Sign in to joined Domain.png>)

Validation: Successfully reached the Windows desktop while logged in as a domain account, confirming CLIENT01 authenticates against DC01.

## Step 9: Confirm Domain Identity

Opened PowerShell and ran the following to confirm the machine is fully recognized as domain-joined:

```powershell
whoami
whoami /fqdn
```

![Confirm Domain Identity](<images/Confirm Domain Identity.png>)

Validation: Output confirmed the account is a domain account under corp.lablocal, not a local machine account.

## Step 10: Verify From DC01

On DC01, opened Active Directory Users and Computers, navigated to the Computers container, and confirmed CLIENT01 now appears as a joined computer object.

![DC01 Confirmation](<images/Verify from DC01.png>)

Validation: CLIENT01 appears in the domain's computer list, confirming the join was registered correctly on the server side.

## Step 11: Post-build enablement (added later)

After the join, the client was extended so it could actually be managed and worked as a help desk target. These changes came later, when the lab was built out for the tickets, and are noted here so this document matches the machine as it stands now:

- VMware Tools was installed. It was not present from the original build, which is why guest-level management (running commands and copying files into the VM from the host) did not work at first. Installing it restored that channel.
- WinRM was enabled for remote management. The interesting part is how: at the time the client had no WinRM, no working DCOM, and no usable console input, so the first WinRM configuration was bootstrapped over the SMB admin share by copying in a script and creating a one-shot service to run it. Once WinRM was up, everything else was done remotely through it (and through DC01 as a jump host for the client).
- The Windows Firewall on the client was opened for the lab through the Default Domain Policy, which sets the firewall off for all profiles and sets the WinRM service to automatic, so the host and DC01 could reach the client's management ports.
- Remote Desktop was enabled for remote assistance (fDenyTSConnections=0, TermService set to automatic and restarted so it would listen, and the support account added to the local Remote Desktop Users group). That workflow is worked as a real ticket in TICKET-009.

Validation: from the host the client is reachable over WinRM (through DC01 as a jump host) and over the SMB admin shares, RDP connects to the desktop, and the VMware Tools guest channel works. These are the channels the ten tickets were worked through.
