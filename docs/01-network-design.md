# 01: Network Design

![Network Design and DHCP Topology](<images/Network Design and DHCP Topology.png>)

This document covers the subnet plan, static IP assignments, the DHCP scope, and the DNS design for the lab. Everything runs on VMnet1, a host-only virtual network, so neither VM touches the home network or the internet. That isolation is deliberate: all AD traffic, DNS queries, and domain authentication stay inside the lab.

## Subnet Plan

The lab runs on a single subnet, 10.0.10.0/24, on VMnet1 (host-only):

| Machine | Address | Mask | DNS | Notes |
|---|---|---|---|---|
| DC01 | 10.0.10.10 (static) | 255.255.255.0 | 127.0.0.1 | Domain controller; hosts AD DS, DNS, and DHCP |
| CLIENT01 | 10.0.10.11 (static) | 255.255.255.0 | 10.0.10.10 | Domain-joined workstation |
| DHCP pool | 10.0.10.100 - 10.0.10.200 | - | - | Reserved for any machine added to the lab later |

DC01 points its own DNS at 127.0.0.1 because it is the DNS server. CLIENT01 points at 10.0.10.10 so domain names resolve through DC01. Both static assignments were configured during the builds (see docs 02 and 03).

VMnet1 is host-only, so there is no upstream routing. The DHCP router option still points at the host's VMnet1 adapter (10.0.10.1) for completeness, but nothing in the lab reaches beyond VMnet1.

Validation: DC01 and CLIENT01 addresses match the plan. `ipconfig /all` output is in doc 02 step 4 and doc 03 step 5.

## DHCP Scope Design

The DHCP role is installed on DC01 alongside AD DS and DNS, which is normal for a small lab. The scope follows the design above:

- Scope name: Lab Scope, for 10.0.10.0/24
- Address range: 10.0.10.100 - 10.0.10.200 (101 addresses)
- Lease duration: 8 days (691200 seconds, the default)
- Scope options:
  - 003 Router: 10.0.10.1 (host VMnet1 adapter; set for completeness, no upstream routing on a host-only network)
  - 006 DNS Servers: 10.0.10.10 (DC01)
  - 015 DNS Domain Name: corp.lablocal
- The DHCP server is authorized in Active Directory. A domain controller will not hand out addresses from an unauthorized DHCP server, so this step matters even in a lab.

The scope was created and configured with PowerShell on DC01:

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
Add-DhcpServerInDC -DnsName dc01.corp.lablocal -IPAddress 10.0.10.10

Add-DhcpServerv4Scope -Name 'Lab Scope' -StartRange 10.0.10.100 -EndRange 10.0.10.200 `
    -SubnetMask 255.255.255.0 -State Active

Set-DhcpServerv4OptionValue -ScopeId 10.0.10.0 -Router 10.0.10.1
Set-DhcpServerv4OptionValue -ScopeId 10.0.10.0 -DnsServer 10.0.10.10 -DnsDomain corp.lablocal
```

Verification output from DC01:

```powershell
Get-DhcpServerv4Scope | Format-List ScopeId, Name, StartRange, EndRange, SubnetMask, State
Get-DhcpServerv4OptionValue -ScopeId 10.0.10.0 | Format-List Name, OptionId, Value
Get-DhcpServerInDC
```

```
ScopeId    : 10.0.10.0
Name       : Lab Scope
StartRange : 10.0.10.100
EndRange   : 10.0.10.200
SubnetMask : 255.255.255.0
State      : Active

Name       : Router        OptionId : 3   Value : {10.0.10.1}
Name       : DNS Servers   OptionId : 6   Value : {10.0.10.10}
Name       : DNS Domain    OptionId : 15  Value : {corp.lablocal}
Name       : Lease         OptionId : 51  Value : {691200}

IPAddress  DnsName
---------  -------
10.0.10.10 dc01.corp.lablocal
```

Validation: the scope is Active, the range matches the design (100-200), the DNS options point clients at DC01, and the server is authorized in AD. There are no leases in use right now because DC01 and CLIENT01 are both static; the pool is ready for any machine added to the lab later.

## DNS Design

- Forward lookup zone: `corp.lablocal`, created automatically during DC01 promotion (doc 02, step 11). Every lab machine points its DNS at 10.0.10.10, so domain names resolve through DC01.
- Reverse lookup zone: `10.0.10.in-addr.arpa`, added after the client build. Doc 03 step 6 noted that reverse lookups were limited because no reverse zone existed at the time; that gap has since been closed. The zone currently holds the PTR record for CLIENT01 (10.0.10.11).
- The `_msdcs.corp.lablocal` zone is created by AD to hold the SRV records domain controllers use to locate each other. It is normal and expected.

Zone list from DC01:

```powershell
Get-DnsServerZone | Select-Object ZoneName, ZoneType, IsReverseLookupZone
```

```
ZoneName             ZoneType    IsReverseLookupZone
--------             --------    -------------------
_msdcs.corp.lablocal Primary     False
0.in-addr.arpa       Primary     True
10.0.10.in-addr.arpa Primary     True
127.in-addr.arpa     Primary     True
255.in-addr.arpa     Primary     True
corp.lablocal        Primary     False
TrustAnchors         Primary     False
```

Validation: the forward zone for the domain and the reverse zone for the lab subnet both exist, and clients resolve `corp.lablocal` names through DC01 (the `nslookup` test in doc 03 step 6 confirms name resolution works).

## Diagram

The topology diagram above shows DC01, CLIENT01, VMnet1, the static assignments, and the DHCP scope. The Visio source lives in `docs/diagrams/` and the exported PNG in `docs/images/`.