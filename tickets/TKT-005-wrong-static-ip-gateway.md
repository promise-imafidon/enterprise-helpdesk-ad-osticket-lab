# TKT-005 — Wrong Static IP & Bogus Gateway (`#335897`)

**Mary Jones** (`m.jones@corp.local`) lost all internal network access on `CL01` after a manual IP change. Resolved by **`IT Admin`** under `IT Infrastructure` (`P2 - High`, `8h` SLA — `12/25/26 10:01 PM`).

## What Happened & How I Fixed It
`CL01`'s `Corpnet` adapter had been switched off DHCP to **`192.168.99.100/24`** with a bogus default gateway (**`192.168.99.1`**)—putting it on the wrong subnet completely, so pinging `DC01` (`192.168.10.10`) returned **`100% loss`**.

I stripped out the bad static IP and route, turned **DHCP back on**, reset DNS to automatic, and renewed the lease. `CL01` pulled **`192.168.10.100/24`** cleanly from `DC01`, and ping dropped to **`0% loss` (`time=2ms`)**.

## Why It Matters
Restoring DHCP removes the risk of human typos and IP conflicts so workstations automatically stay on the right subnet with the right DNS suffix.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-005/01-static-ip-gateway-fix.png" alt="CL01 wrong static IP restored to DHCP" width="85%">
  <br>
  <em>Figure 13: CL01 misconfigured static IP/gateway (192.168.99.100, 100% loss) restored to DHCP 192.168.10.100 with 0% ping loss to DC01.</em>
</p>
<br>