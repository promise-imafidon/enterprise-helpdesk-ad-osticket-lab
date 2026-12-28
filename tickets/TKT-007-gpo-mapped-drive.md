# TKT-007 — Mapped Drive GPO Not Applying (`#467283`)

**John Smith** (`j.smith@corp.local`) wasn't getting the mapped `HR` drive on `CL01`. Resolved by **`IT Admin`** under `IT Infrastructure` (`P1 - Critical`, `4h` SLA — `12/26/26 12:42 AM`).

## What Happened & How I Fixed It
Running `gpresult /r` inside *"Run as Administrator"* checked **`CORP\Administrator`** instead of `j.smith`—once I switched to a **non-elevated PowerShell** window as `corp\j.smith`, I spotted two real issues:

1. **`USR-Drive-Mapping`** was linked only to `corp.local/Corp/Users`, not **`OU=Departments`**.
2. `j.smith` wasn't a member of **`GG-HR`** yet.

I linked **`USR-Drive-Mapping`** to **`OU=Departments,DC=corp,DC=local`** in `gpmc.msc`, added `j.smith` to **`GG-HR`**, and had him **sign out and back in** so `DC01` issued a fresh **Kerberos token** (`gpupdate /force` alone doesn't pick up new group memberships). After signing back in, the **`HR`** drive showed right up in File Explorer.

## Why It Matters
Fixing the OU link once solves the issue for every user in `OU=Departments`—including new hires like `s.jenkins` (`TKT-014`)—instead of patching one PC at a time.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-007/01-gpresult-mapped-drive-fix.png" alt="Non-elevated gpresult confirming USR-Drive-Mapping applied for corp\j.smith" width="85%">
  <br>
  <em>Figure 16: Non-elevated gpresult /r output confirming USR-Drive-Mapping applied for corp\j.smith after linking to OU=Departments.</em>
</p>
<br>
