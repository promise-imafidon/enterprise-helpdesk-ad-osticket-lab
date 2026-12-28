# TKT-012 — Low Disk Space Warning & Temp Cleanup (`#287758`)

**Mary Jones** (`m.jones@corp.local`) asked for a storage check and safe temp-file cleanup on `CL01`. Closed by **`Tier1 Agent`** under `IT Help Desk` (`P3 - Normal`, `24h` SLA — `12/27/26 1:23 AM`).

## What Happened & How I Fixed It
I measured `C:` drive usage before and after clearing safe temporary folders (`$env:TEMP\*` and `C:\Windows\Temp\*`):

```powershell
Get-PSDrive C | Select-Object Name, @{N='UsedGB';E={[math]::Round($_.Used/1GB,2)}}, @{N='FreeGB';E={[math]::Round($_.Free/1GB,2)}}
```

Both before and after rows returned **`34.59 GB` used / `28.33 GB` free**. Because `CL01` is a clean lab VM with minimal temp buildup, there wasn't junk waiting to be deleted—so I documented the **exact unchanged numbers** instead of making up space reclaimed.

## Why It Matters
Safe cleanup avoids deleting user files, and honest before/after reporting gives teams trustworthy disk health data.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-012/01-low-disk-space-cleanup.png" alt="Get-PSDrive C before and after temp cleanup on CL01" width="85%">
  <br>
  <em>Figure 21: Before/after Get-PSDrive C check on CL01 showing 34.59 GB used and 28.33 GB free after clearing temp folders.</em>
</p>
<br>