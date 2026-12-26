# KB-002: Windows Print Spooler Crash & Stuck Queue Recovery SOP

## Document Control

| Field | Value |
| :--- | :--- |
| **Article ID** | `KB-002` |
| **Version / Status** | `v1.0` — Published (Lab-Verified) |
| **Category** | End-User Computing / Hardware & Workstations |
| **Owner / Scope** | Corp IT Help Desk (`HelpDesk-Tier1` / `IT Help Desk`) |
| **SLA Target** | `P3 - Normal` (24-hour resolution) |
| **Validation Ticket** | `TKT-010` (`#872866` — Print jobs stuck on `CL01`) |
| **Last Tested Date** | `2026-12-27` |
| **Target Host** | `CL01` (Windows 11 Enterprise — `192.168.10.100`) |

---

## 1. Verified Proof of Results (`TKT-010` / `#872866`)

| Metric | Observed Result |
| :--- | :--- |
| **Reported Symptom** | Print jobs stuck in queue / unresponsive Print Spooler on `CL01` (`j.smith`) |
| **Root Cause** | Stopped `Spooler` service with stale files inside `C:\Windows\System32\spool\PRINTERS\` |
| **Before → After State** | `Spooler`: **`Stopped` → `Running`** (stuck queue cleared) |
| **Closed By / Queue** | `Tier1 Agent` (`t1.agent`) — `IT Help Desk` (`12/27/26 12:12 AM`) |
| **SLA / Reboot Impact** | `P3 - Normal` (`24h`) — **Zero workstation reboot required** |

---

## 2. Purpose

Restore Windows printing quickly when a corrupted or stalled print job crashes the **Print Spooler** service (`Spooler`), clearing only the queued spool files without reinstalling drivers or rebooting the endpoint.

## 3. Prerequisites

- Local Administrator PowerShell session on the affected workstation (`CL01`).
- Active osTicket ticket routed via **`Hardware & Workstations`** to **`IT Help Desk`**.

## 4. Step-by-Step Procedure

### Step 1 — Confirm Current Spooler Status
Check whether the `Spooler` service is stopped or running before modifying files:

```powershell
Get-Service -Name Spooler | Select-Object Name, Status, StartType
```

### Step 2 — Stop Spooler, Clear Stuck Queue & Restart
Stop the service cleanly (so Windows releases file locks), delete queued `.spl`/`.shd` spool files, restart `Spooler`, and verify `Status` returns **`Running`**:

```powershell
Stop-Service -Name Spooler -Force; Remove-Item "C:\Windows\System32\spool\PRINTERS\*" -Force -ErrorAction SilentlyContinue; Start-Service -Name Spooler; Get-Service -Name Spooler | Select-Object Name, Status, StartType
```

> **Safety Note:** Delete **only** the contents of `C:\Windows\System32\spool\PRINTERS\*`. Never delete the `PRINTERS` folder itself, and never touch `spool\drivers\`.

### Step 3 — Verify Print Queue Health
Have the user submit a single test print job (or confirm the old stuck job no longer blocks the queue) before closing the ticket.

### Step 4 — Document & Close in osTicket
1. Add an **Internal Note** recording the affected workstation (`CL01`), `Spooler` transition (`Stopped → Running`), and queue cleanup confirmation.
2. Post a concise user reply confirming the stuck queue was cleared and printing is restored without a reboot.
3. Set the ticket status to **Closed**.

## 5. Escalation Matrix

| Condition | Target Queue | Priority / SLA | Action |
| :--- | :--- | :--- | :--- |
| `Spooler` crashes immediately after restart | `IT Infrastructure` | `P2 - High` (`8h`) | Suspected bad printer driver; escalate for driver isolation |
| Multiple users/workstations affected | `IT Infrastructure` | `P1 - Critical` (`4h`) | Suspected print server outage; escalate immediately |
| Network printer unreachable via ping | `IT Infrastructure` | `P2 - High` (`8h`) | Check IP/VLAN/DHCP reservation on network printer |

## 6. Evidence & Revision History

- **Screenshot Proof:** [TKT-010 Print Spooler Recovery](https://www.google.com/search?q=..%2Fassets%2Fscreenshots%2Ftickets%2FTKT-010%2F01-print-spooler-recovery.png) (`19/24` — `Spooler` `Stopped → Running`)
- **Dashboard Proof:** [Figure 24 — Closed Tickets Dashboard](https://www.google.com/search?q=..%2Fassets%2Fscreenshots%2Fclosing%2F24-final-closed-dashboard.png)

