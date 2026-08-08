# Active Directory Help Desk Lab

A two-VM Windows domain homelab built and documented to demonstrate the core daily tasks of an entry-level IT support / help desk role: Active Directory administration, DNS, DHCP, Group Policy, PowerShell basics, and professional ticket documentation.

## Project Status

| Phase | Status |
|---|---|
| DC01 server build and domain promotion | Complete |
| CLIENT01 build and domain join | Complete |
| AD structure (OUs, users, groups, GPOs) | Complete |
| Simulated help desk tickets (10 total) | Complete (10 of 10) |
| PowerShell scripts | Complete |
| Network diagram | Complete |

## Lab Architecture

```text
Host Machine: VMware Workstation (hypervisor)
└── Virtual Network: VMnet1 (Host-Only) — 10.0.10.0/24
    │
    ├── DC01 — Windows Server 2022 Standard Evaluation
    │     Static IP : 10.0.10.10
    │     Subnet    : 255.255.255.0
    │     DNS       : 127.0.0.1 (self)
    │     RAM       : 4 GB
    │     Disk      : 60 GB
    │     Roles     : AD DS, DNS, DHCP
    │     Domain    : corp.lablocal (new forest root)
    │     Hostname  : DC01
    │
    └── CLIENT01 — Windows 11 Enterprise Evaluation
          Static IP : 10.0.10.11
          Subnet    : 255.255.255.0
          DNS       : 10.0.10.10 (DC01)
          Domain    : corp.lablocal (joined)
          Hostname  : CLIENT01
```

Network diagram: `docs/images/Network Design and DHCP Topology.png` (Visio source in `docs/diagrams/`).

**Why VMnet1 (Host-Only)?** The lab runs on an isolated internal network so neither VM touches the internet or the home network. All AD traffic, DNS queries, and domain authentication stay inside the lab.

## Skills Demonstrated

- Active Directory Domain Services: OUs, users, security groups, Group Policy
- DNS and DHCP configuration and troubleshooting
- TCP/IP fundamentals: ipconfig, ping, nslookup triage
- Subnet troubleshooting and VMware network correction (real issue resolved in the build)
- Help desk ticket documentation using a professional format
- PowerShell for basic AD tasks (bulk user creation, lockout reporting)
- Remote support workflow (RDP)

## Repository Layout

```text
docs/       Build documentation: network design, server build, client join, AD structure
tickets/    Simulated help desk tickets, resolved and documented step by step
scripts/    PowerShell scripts used in the lab
```

### Docs

| File | Status | Description |
|---|---|---|
| 01-network-design.md | Complete | Subnet plan, IP assignments, DHCP scope, DNS design |
| 02-server-build.md | Complete | DC01 install, rename, static IP, AD DS role, domain promotion |
| 03-client-join.md | Complete | CLIENT01 install, subnet fix, domain join, verification |
| 04-ad-structure.md | Complete | OUs, users, groups, shared folder, GPOs |

## Tickets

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

## What This Lab Is and Is Not

This is a personal homelab built with free evaluation software and entirely fictional data. It is not production experience or professional employment. It exists to prove, with reproducible documentation, that I can already perform and document the core tasks of a Tier 1 support role.

## Build and attribution

The documentation, scripts, and ticket write-ups here were produced with AI assistance (Hermes, by Nous Research). Every command, output, and configuration shown was run and verified on the lab VMs; the lab design and the decisions behind it are mine. The AI covered drafting, troubleshooting, and documentation, and the lab itself is real and reproducible.

## Privacy

All names, accounts, and data in this repository are fictional. No real personal information, real network details, or school assignment material appears anywhere in this project.
