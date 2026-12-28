# KB-002: Windows Print Spooler Recovery

| Field | Value |
| :--- | :--- |
| **ID / Version** | `KB-002` · `v1.0` (Lab-Verified) |
| **Owner / Queue** | Corp IT Help Desk (`HelpDesk-Tier1` / `IT Help Desk`) |
| **SLA Target** | `P3 - Normal` (`24h`) |
| **Tested On** | `CL01` (Windows 11 Enterprise) · [`TKT-010` (`#872866`)](../tickets/TKT-010-print-spooler-crash.md) |
| **Last Tested** | `2026-12-27` |

## Verified Result (`TKT-010` / `#872866`)

- **Issue:** Print jobs stuck on `CL01` because the `Spooler` service stopped.
- **Outcome:** Stuck queue cleared; `Spooler` **`Stopped` → `Running`** with **zero reboot**.
- **Closed By:** `Tier1 Agent` (`12/27/26 12:12 AM`).

## Before You Start

- Local Admin PowerShell on the affected PC (`CL01`) and an active `IT Help Desk` ticket.

## Steps

### 1. Check Spooler Status
```powershell
Get-Service -Name Spooler | Select-Object Name, Status, StartType
```

### 2. Stop, Clear Stuck Jobs & Restart
```powershell
Stop-Service -Name Spooler -Force; Remove-Item "C:\Windows\System32\spool\PRINTERS\*" -Force -ErrorAction SilentlyContinue; Start-Service -Name Spooler; Get-Service -Name Spooler | Select-Object Name, Status, StartType
```
Delete **only** the files inside `PRINTERS\*`—never delete the `PRINTERS` folder itself or touch `spool\drivers\`. Confirm `Status` returns **`Running`**.

### 3. Quick Test & Close
1. Ask the user to send one test print (or confirm the jammed job is gone).
2. Add an **Internal Note** logging the host (`CL01`), `Stopped → Running`, and queue cleanup.
3. Reply in plain English and set status to **Closed**.

## When to Escalate

| Symptom | Queue | SLA | Action |
| :--- | :--- | :--- | :--- |
| `Spooler` crashes again right after restart | `IT Infrastructure` | `P2 - High` (`8h`) | Likely bad driver; escalate for driver cleanup |
| Multiple users/PCs affected at once | `IT Infrastructure` | `P1 - Critical` (`4h`) | Suspected print server outage |
| Network printer won't respond to ping | `IT Infrastructure` | `P2 - High` (`8h`) | Check printer IP / DHCP reservation |

## Proof & History

- Screenshot: [`01-print-spooler-recovery.png`](../assets/screenshots/tickets/TKT-010/01-print-spooler-recovery.png) · [Closed Dashboard](../assets/screenshots/closing/24-final-closed-dashboard.png)

| Version | Date | Author | Notes |
| :--- | :--- | :--- | :--- |
| `v1.0` | `2026-12-28` | Promise O. Imafidon | Tightened into direct technician voice with verified `TKT-010` evidence |
