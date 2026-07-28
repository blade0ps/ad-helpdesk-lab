# 02: Server Build (DC01)

## Step 1: Install Windows Server

Installed Windows Server 2022 Standard Evaluation with Desktop Experience on the DC01 virtual machine in VMware Workstation. Set the local Administrator password and signed in for the first time.

![Desktop after login](<images/Server Manager Dashboard.png>)

Validation: Reached the Windows desktop and Server Manager opened successfully after first login.

## Step 2: Rename the server

Renamed the computer to DC01 before configuring server roles. This keeps the hostname correct before Active Directory Domain Services is installed.

![System properties](<images/Computer Name Change DC01.png>)

Validation: System Properties shows the computer name set to DC01.

## Step 3: Configure a static IP

Set a static IPv4 address of 10.0.10.10 with subnet mask 255.255.255.0 and preferred DNS server 127.0.0.1. This gives the domain controller a fixed address instead of relying on DHCP.

![IPv4 properties](<images/IPv4 Properties.png>)

Validation: DC01 now has a fixed IP configuration for domain services.

## Step 4: Verify network settings

Checked the adapter settings in PowerShell with `ipconfig /all` to confirm the static IP was applied correctly.

![ipconfig/all](<images/ipconfig all.png>)

Validation: Output shows the expected IP settings and no DHCP lease in use.

## Step 5: Install AD DS

Added the Active Directory Domain Services role through Server Manager to prepare the server for promotion.

![AD DS role selected](<images/Server Roles.png>)

Validation: AD DS appears as the selected server role before installation.

## Step 6: Confirm role installation

Finished installing the AD DS role and confirmed the wizard completed successfully.

![Install succeeded](<images/Feature Installation Succeeded.png>)

Validation: The installation completed with no blocking errors and the server was ready for promotion.

## Step 7: Promote DC01 to a domain controller

Chose **Add a new forest** and entered `corp.lablocal` as the root domain name. Since this is the first domain controller in the lab, a new forest was required.

![Add a new forest](<images/Add a new forest.png>)

Validation: The promotion wizard shows `corp.lablocal` configured as the new forest root domain.

## Step 8: Review prerequisite results

Ran the prerequisite check before promotion. The wizard returned two expected warnings but no errors, so the installation could continue.

First warning was about a default security setting for older NT4-style crypto compatibility, which does not apply in this lab. Second warning said a DNS delegation could not be created because `corp.lablocal` is a brand new forest root with no parent zone above it.

![Prerequisite check](<images/Prerequisites Check.png>)

Validation: Prerequisite check passed with warnings only and no installation blockers.

## Step 9: Sign in with the domain account

After the server rebooted, signed back in using `CORP\Administrator` instead of the local Administrator account. This confirmed the server was now operating as a domain controller in the new domain.

![CORP Administrator login](<images/CORP Administrator Login.png>)

Validation: Running `whoami` in PowerShell returned `corp\administrator`.

## Step 10: Confirm the domain appears in ADUC

Opened Active Directory Users and Computers and verified that the `corp.lablocal` domain tree appeared with the default containers.

![Active Directory Users and Computers](<images/corp.lablocal tree.png>)

Validation: The domain is visible and ready for OU, user, and group management.

## Step 11: Verify DNS zone creation

Opened DNS Manager and verified that the `corp.lablocal` forward lookup zone was created during domain controller promotion. Confirmed that DNS records were present for the new domain, showing that DC01 is now hosting DNS for Active Directory.

![DNS Manager zone check](<images/DNS Manager corp.lablocal.png>)

Validation: The `corp.lablocal` zone contains DNS records for DC01, including host and name server records.