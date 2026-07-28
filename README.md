# Active Directory Help Desk Lab

A two-VM Windows domain homelab built and documented to demonstrate the core daily tasks of an entry-level IT support / help desk role: Active Directory administration, DNS, DHCP, Group Policy, PowerShell basics, and professional ticket documentation.

## Project status

Build in progress. Nothing below is claimed as complete until it is built, tested, and documented with evidence.

## Lab architecture

```text
Host machine: VMware Workstation (hypervisor)
└── Internal lab network: 10.0.10.0/24
    ├── DC01: Windows Server 2022 Standard Evaluation
    │     Specs: 4 GB RAM, 60 GB disk
    │     Roles: AD DS, DNS
    │     Static IP: 10.0.10.10
    │     Domain: corp.lablocal (fictional)
    └── CLIENT01: Windows 11 Enterprise (eval)
            DHCP client, domain joined
```

A network diagram will be added to `docs/images/` during the build.

## Skills demonstrated

- Active Directory Domain Services: OUs, users, security groups, Group Policy
- DNS and DHCP configuration and troubleshooting
- TCP/IP fundamentals: ipconfig, ping, nslookup triage
- Help desk ticket documentation using a professional format
- PowerShell for basic AD tasks (bulk user creation, lockout reporting)
- Remote support workflow (RDP)

## Repository layout

```text
docs/       Build documentation: network design, server build, client join, AD structure
tickets/    Simulated help desk tickets, resolved and documented step by step
scripts/    PowerShell scripts used in the lab
```

## Planned tickets

Ten simulated tickets, each worked for real in the lab and documented with troubleshooting steps, root cause, resolution, and verification:

1. Password reset
2. Account lockout
3. New hire onboarding
4. Departing employee offboarding
5. Network drive access failure
6. No internet connectivity triage
7. DNS resolution failure
8. Printer setup by TCP/IP port
9. Remote assistance session (RDP)
10. Group Policy not applying

## What this lab is and is not

This is a personal homelab built with free evaluation software and entirely fictional data. It is not production experience or professional employment. It exists to prove, with reproducible documentation, that I can already perform and document the core tasks of a Tier 1 support role.

## Privacy

All names, accounts, and data in this repository are fictional. No real personal information, real network details, or school assignment material appears anywhere in this project.
