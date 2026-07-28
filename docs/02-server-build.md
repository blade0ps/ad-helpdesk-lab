# 02: Server Build (DC01)

Built on VMware Workstation, DC01 running 4GB RAM / 60GB disk, Windows Server 2022 Standard Evaluation.

1. ![Desktop after login](<images/Server Manager Dashboard.png>)

- Installed Windows Server 2022 Evaluation, Standard (Desktop Experience), on VMware Workstation. Set the local Administrator password and logged in for the first time.

2. ![System properties](<images/Computer Name Change DC01.png>)

- Renamed the computer to DC01 before touching networking, so AD DS binds to the right hostname later.

3. ![IPv4 properties](<images/IPv4 Properties.png>)

- Set a static IP (10.0.10.10, subnet 255.255.255.0, DNS 127.0.0.1) so DC01 has a fixed address instead of pulling from DHCP.

4. ![ipconfig/all](<images/ipconfig all.png>)

- Confirmed the static IP took effect, no DHCP lease showing, IP matches what I set

5. ![AD DS role selected](<images/Server Roles.png>)

- Added the Active Directory Domain Services role through Server Manager. 

6. ![Install succeeded](<images/Feature Installation Succeeded.png>)

- Role install finished successfully, ready to promote to a domain controller next.

7. ![Add a new forest](<images/Add a new forest.png>)

- Chose "Add a new forest" and typed corp.lablocal as the root domain name, since this is the first and only domain controller in the lab, there's no existing forest to join

8. ![Prerequisite check](<images/Prerequisites Check.png>)

- Prerequisite check passed with two expected warnings, no errors. First warning is about a default security setting for older NT4-style crypto compatibility, that only matters if legacy pre-2000 systems are on the network, which none are here. Second warning says a DNS delegation can't be created since no parent zone exists, that's expected too because corp.lablocal is a brand new forest root with nothing above it to delegate from. Neither warning blocks the install or affects the domain once it's up, so I clicked Install and let it proceed. 

9. ![CORP Administrator login](<images/CORP Administrator Login.png>)

- The domain controller promotion completed successfully. After the server rebooted, I logged back in as CORP\Administrator, confirming the domain account replaced the local Administrator. Server Manager now shows the AD DS role active, and running whoami in PowerShell returned corp\administrator, which confirms the login is now domain-scoped, not local.

10. ![Active Directory Users and Computers](<images/corp.lablocal tree.png>)

- Opened Active Directory Users and Computers and confirmed the corp.lablocal domain tree was visible with the default containers (Builtin, Computers, Domain Controllers, Users). This confirms the domain is live and ready for OU creation and user management.

Will document: Windows Server 2022 eval installation, static IP configuration, hostname, AD DS role installation, promotion to domain controller for corp.lablocal, DNS verification, and DHCP scope configuration. With screenshots.
