# TKT-004 — DNS Resolution Failure (`#397710`)

**John Smith** (`j.smith@corp.local`) could ping the ticketing server by IP (`192.168.10.20`), but **`http://tickets.corp.local/`** wouldn't load. Resolved in **23 minutes** by **`IT Admin`** under `IT Infrastructure` (`P2 - High`, `8h` SLA — `12/25/26 12:15 AM`).

## What Happened & How I Fixed It
That classic symptom (*IP works, hostname fails*) points straight to **DNS**. On `CL01`, `Corpnet` was pointing to a nonexistent DNS server (**`192.168.10.99`**), causing `nslookup tickets.corp.local` to time out even though `ping 192.168.10.20` had **`0% loss`**.

I pointed `Corpnet` DNS back to `DC01` (**`192.168.10.10`**) and immediately confirmed `tickets.corp.local` resolved and loaded normally.

*(This ticket also tested osTicket least privilege—`t1.agent` couldn't see `IT Infrastructure` tickets, so `IT Admin` handled the escalation.)*

## Why It Matters
Separating network reachability (`ping`) from name resolution (`nslookup`) cuts troubleshooting time in half and gets users back onto internal tools cleanly without guessing.

## Proof Screenshots

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-004/01-dns-nslookup-before-after.png" alt="CL01 DNS failure before and resolution after fix" width="85%">
  <br>
  <em>Figure 11: CL01 DNS diagnostics showing nslookup timeout against 192.168.10.99 vs. working resolution after restoring 192.168.10.10.</em>
</p>
<br>

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-004/02-dns-ticket-closed.png" alt="Closed osTicket #397710 DNS resolution failure" width="85%">
  <br>
  <em>Figure 12: Closed osTicket #397710 under IT Infrastructure documenting the DNS root cause and fix.</em>
</p>
<br>