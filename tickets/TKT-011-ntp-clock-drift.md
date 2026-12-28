-# TKT-011 — NTP Clock Drift (`#159759`)

**John Smith** (`j.smith@corp.local`) reported `CL01`'s clock drifting out of sync with `DC01`. Resolved by **`IT Admin`** under `IT Infrastructure` (`P1 - Critical`, `4h` SLA — `12/27/26 1:07 AM`).

## What Happened & How I Fixed It
Active Directory uses **Kerberos**, which rejects login tickets if a PC's clock drifts more than **5 minutes** away from the Domain Controller.

I first tried checking remotely from `DC01` (`w32tm /computer:CL01`), which hit **`0x800706BA` (RPC server unavailable)** because Windows Firewall blocks inbound RPC. Rather than loosening the firewall, I ran the check and force-resync **locally on `CL01`**:

```powershell
w32tm /query /status; w32tm /resync /force; w32tm /query /source
```

`CL01` synced cleanly to **`DC01.corp.local` (`192.168.10.10`, `Stratum 2`)**.

## Why It Matters
Keeping domain clocks aligned prevents mysterious login failures and garbled security logs—and running the fix locally keeps Windows Firewall locked tight.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-011/01-ntp-time-sync-fix.png" alt="CL01 w32tm synced to DC01.corp.local Stratum 2" width="85%">
  <br>
  <em>Figure 20: Local w32tm status and resync on CL01 confirming sync to DC01.corp.local (192.168.10.10, Stratum 2).</em>
</p>
<br>
