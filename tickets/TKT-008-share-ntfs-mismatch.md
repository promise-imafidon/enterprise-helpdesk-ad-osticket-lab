# TKT-008 — Sales Share & NTFS Mismatch (`#660663`)

**Mary Jones** (`m.jones@corp.local`, member of `GG-Sales`) could open `\\DC01\Sales` but couldn't create or edit files inside it. Closed by **`Tier1 Agent`** under `IT Help Desk` (`P4 - Low`, `72h` SLA — `12/26/26 1:07 AM`).

## What Happened & How I Fixed It
Over the network, Windows combines **SMB Share** and **NTFS** permissions—and the **tighter** one wins. Checking `C:\Shares\Departments\Sales` on `DC01` showed:

- **NTFS:** `CORP\GG-Sales` already had **`(OI)(CI)(M)` (Modify)**.
- **SMB Share:** Still set to **`Read`**, blocking every write over the network.

I bumped only the SMB Share permission to **`Change`** and kept fine-grained access controlled by NTFS:

```powershell
Grant-SmbShareAccess -Name "Sales" -AccountName "CORP\GG-Sales" -AccessRight Change -Force
```

## Why It Matters
It fixes write access cleanly using least privilege—without falling back to the bad habit of granting `Everyone: Full Control`.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-008/01-ntfs-share-permissions-fix.png" alt="PowerShell output verifying Sales Share Change aligned with NTFS Modify" width="85%">
  <br>
  <em>Figure 17: PowerShell output on DC01 verifying Sales SMB Share (Change) aligned with NTFS (OI)(CI)(M) Modify for CORP\GG-Sales.</em>
</p>
<br>
