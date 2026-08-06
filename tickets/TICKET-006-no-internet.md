# TICKET-006: No internet connectivity from CLIENT01

| Field | Value |
| --- | --- |
| Ticket ID | INC-006 |
| Priority | Low |
| Category | Network |
| Status | Resolved |
| Requester | Alicia Gonzalez (Sales) |
| Technician | C. Thomas |

## Issue reported

Alicia, a new hire, reports she cannot reach the internet from CLIENT01. Web pages do not load and she is not sure if the machine is broken or if she is doing something wrong.

## Troubleshooting steps

1. Checked the IP configuration first:

   ```
   Ethernet adapter Ethernet0:

      Connection-specific DNS Suffix  . :
      Link-local IPv6 Address . . . . . : fe80::94ae:d04c:922b:3e92%9
      IPv4 Address. . . . . . . . . . . : 10.0.10.11
      Subnet Mask . . . . . . . . . . . : 255.255.255.0
      Default Gateway . . . . . . . . . :
   ```

   The IP address and subnet are valid, but note the Default Gateway line is blank.

2. Tested LAN connectivity to the domain controller:

   ```
   C:\Users\malvarez> ping -n 2 10.0.10.10

   Reply from 10.0.10.10: bytes=32 time<1ms TTL=128
   Reply from 10.0.10.10: bytes=32 time<1ms TTL=128

   Packets: Sent = 2, Received = 2, Lost = 0 (0% loss)
   ```

   The LAN and the domain controller are healthy.

3. Tested DNS:

   ```
   C:\Users\malvarez> nslookup corp.lablocal

   Server:  DC01.corp.lablocal
   Address:  10.0.10.10

   Name:    corp.lablocal
   Address:  10.0.10.10
   ```

   Name resolution works.

4. Tested a path off-network:

   ```
   C:\Users\malvarez> ping -n 2 8.8.8.8

   PING: transmit failed. General failure.
   PING: transmit failed. General failure.

   Packets: Sent = 2, Received = 0, Lost = 2 (100% loss)
   ```

5. Checked for a default route:

   ```
   Get-NetRoute -DestinationPrefix '0.0.0.0/0'

   NO DEFAULT ROUTE (0.0.0.0/0) PRESENT
   ```

   There is no default gateway and no 0.0.0.0/0 route, so there is no path off the local subnet.

## Root cause

The lab is deliberately isolated on VMnet1 (host-only). There is no default gateway and no NAT, so the VMs have no route to the internet. This is by design, not a fault. The LAN, DNS, and domain connectivity are all healthy.

## Resolution

Documented as expected behavior. The machine is correctly configured for an isolated lab network: valid IP, working DNS, healthy LAN, and intentionally no default gateway. Nothing was broken. If internet access is ever needed, the fix would be to attach a second adapter to a NAT segment (VMnet8), which is noted as a future option and was not done for this ticket.

## Verification

- LAN connectivity confirmed (ping to DC01, 0% loss).
- DNS confirmed working (corp.lablocal resolves).
- Confirmed there is no default route, which matches the host-only lab design.
- Alicia understands the lab is offline by design and that local/domain work is unaffected.

## Escalation conditions

Escalate if: the machine is supposed to have internet (for example it sits on a NAT segment) but still has no default gateway, or if LAN connectivity also fails (that would be a real fault rather than the isolated-lab design).