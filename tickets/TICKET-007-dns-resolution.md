# TICKET-007: DNS resolution failure after a network change

| Field | Value |
| --- | --- |
| Ticket ID | INC-007 |
| Priority | Medium |
| Category | Network |
| Status | Resolved |
| Requester | Derek Patel (Sales) |
| Technician | C. Thomas |

## Issue reported

Derek reports that domain names are not resolving on CLIENT01. Shares and computers referenced by name will not connect, and logon feels slow. He thinks the network "forgot" the domain.

## Troubleshooting steps

1. Checked which DNS server the adapter is using:

   ```
   InterfaceAlias   Servers
   --------------   -------
   Ethernet0        8.8.8.8
   ```

   The adapter is pointed at 8.8.8.8, a public resolver, instead of the domain DNS.

2. Tested resolution of a domain name with that configuration:

   ```
   C:\Users\dpatel> nslookup DC01.corp.lablocal

   ***  UnKnown can't find DC01.corp.lablocal: Non-existent domain / No response from server

   Server:  UnKnown
   Address:  8.8.8.8
   ```

   It fails. 8.8.8.8 is unreachable from the host-only lab and would not know the internal .lablocal zone anyway.

3. Confirmed the DNS server itself is healthy by querying it directly, bypassing the adapter setting:

   ```
   C:\Users\dpatel> nslookup DC01.corp.lablocal 10.0.10.10

   Server:  DC01.corp.lablocal
   Address:  10.0.10.10

   Name:    DC01.corp.lablocal
   Address:  10.0.10.10
   ```

   The domain DNS resolves the name fine. The problem is the client configuration, not the server.

4. Put the correct DNS server back on the adapter:

   ```powershell
   Set-DnsClientServerAddress -InterfaceAlias 'Ethernet0' -ServerAddresses '10.0.10.10'
   ```

5. Re-tested:

   ```
   C:\Users\dpatel> nslookup DC01.corp.lablocal

   Server:  DC01.corp.lablocal
   Address:  10.0.10.10

   Name:    DC01.corp.lablocal
   Address:  10.0.10.10
   ```

   Resolution works again.

## Root cause

The client's DNS server was set to 8.8.8.8 instead of the domain DNS server (DC01, 10.0.10.10). Internal .lablocal names could not be resolved because the public resolver neither knows the zone nor is reachable from the isolated lab.

## Resolution

Set the adapter's DNS server back to 10.0.10.10. Domain name resolution is restored. The DNS server itself needed no changes.

## Verification

- Before/after nslookup output captured: fails against 8.8.8.8, resolves against 10.0.10.10.
- Derek confirmed names and shares resolve again and logon is back to normal speed.

## Escalation conditions

Escalate if: DNS is pointed at the correct server but resolution still fails (check the DNS Server service, the forward/reverse zones, and forwarders), or if resolution is intermittent (that points at replication or conflicting DNS servers rather than a single misconfigured client).