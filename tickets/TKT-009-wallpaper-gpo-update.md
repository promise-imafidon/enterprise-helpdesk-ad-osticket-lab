# TKT-009 — Desktop Wallpaper GPO Not Applying (`#760463`)

**John Smith** (`j.smith@corp.local`) wasn't getting the company desktop wallpaper on `CL01`. Resolved by **`IT Admin`** under `IT Infrastructure` (`P1 - Critical`, `4h` SLA — `12/26/26 11:59 PM`).

## What Happened & How I Fixed It
Just like `TKT-007`, the **`USR-Desktop-Wallpaper`** GPO was linked only to `corp.local/Corp/Users`, leaving users inside **`OU=Departments`** completely out of scope.

I linked **`USR-Desktop-Wallpaper`** to **`OU=Departments,DC=corp,DC=local`** in `gpmc.msc`, then ran **`gpupdate /force; gpresult /r`** inside a **non-elevated PowerShell** window as `corp\j.smith`. Both **`USR-Drive-Mapping`** and **`USR-Desktop-Wallpaper`** showed up as applied right away.

## Why It Matters
Fixing the GPO link at the OU level enforces consistent company branding and policy across every department user automatically—no manual per-PC fixes needed.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-009/01-gpo-update-applied.png" alt="gpresult showing both USR-Drive-Mapping and USR-Desktop-Wallpaper applied" width="85%">
  <br>
  <em>Figure 18: Non-elevated gpresult /r output for corp\j.smith confirming both USR-Drive-Mapping and USR-Desktop-Wallpaper GPOs applied.</em>
</p>
<br>