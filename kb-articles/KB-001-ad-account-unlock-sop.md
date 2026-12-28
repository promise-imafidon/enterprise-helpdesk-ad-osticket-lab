# KB-001: AD Account Lockout Triage & Unlock

| Field | Value |
| :--- | :--- |
| **ID / Version** | `KB-001` · `v1.0` (Lab-Verified) |
| **Owner / Queue** | Corp IT Help Desk (`HelpDesk-Tier1` / `IT Help Desk`) |
| **SLA / Policy** | `P2 - High` (`8h`) · Lockout: `5` tries / `15` min · Min password: `12` chars |
| **Tested On** | `DC01` (`corp.local`) · [`TKT-001` (`#872705`)](../tickets/TKT-001-locked-ad-account.md) |
| **Last Tested** | `2026-12-24` |

## Verified Result (`TKT-001` / `#872705`)

- **Issue:** `j.smith` locked out from **`CL01`** (confirmed via Event ID **`4740`**).
- **Outcome:** `LockedOut: True` → **`False`** · Closed by `Tier1 Agent` in **`53 min`** (`8h` SLA met).
- **Security Check:** Identity verified first; zero passwords asked for or stored in the ticket.

## Before You Start

- Account in **`HelpDesk-Tier1`** (delegated control on `OU=Departments`).
- PowerShell on `DC01` (or RSAT AD module) and an active `IT Help Desk` ticket.

## Steps

### 1. Confirm Who You're Talking To
Verify the user's name, department, and recent activity (recent password change, open laptop/phone session). Never ask for their password.

### 2. Check Lockout State
```powershell
Get-ADUser -Identity j.smith -Properties LockedOut, BadLogonCount, AccountLockoutTime | Select-Object SamAccountName, LockedOut, BadLogonCount, AccountLockoutTime
```
- `LockedOut: True` → go to Step 3.
- `LockedOut: False` → check if `Enabled: False` (Disabled). Do **not** re-enable without written HR/manager approval (see [`TKT-003`](../tickets/TKT-003-disabled-account-hold.md)).

### 3. Find What Caused the Lockout (Event ID `4740`)
```powershell
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 5 | Select-Object TimeCreated, Message
```
Check **`Caller Computer Name`**. Unlocking without finding the source usually causes another lockout minutes later.

### 4. Unlock & Verify
```powershell
Unlock-ADAccount -Identity j.smith; Get-ADUser -Identity j.smith -Properties LockedOut | Select-Object SamAccountName, LockedOut
```
Confirm `LockedOut` prints **`False`**.

### 5. Close the Ticket
1. Add an **Internal Note** with the username, Event ID `4740`, `Caller Computer Name`, and `LockedOut: False`.
2. Reply using **`Account Lockout Resolved (AD)`** *(scoped to `IT Help Desk`)*.
3. Set status to **Closed**.

## When to Escalate

| Symptom | Queue | SLA | Action |
| :--- | :--- | :--- | :--- |
| Repeated lockouts from unknown host/IP | `Security & Compliance` | `P1 - Critical` (`4h`) | Stop unlocking; escalate immediately |
| Multiple users locking out at once | `Security & Compliance` | `P1 - Critical` (`4h`) | Possible password-spraying; alert Security |
| Account is disabled (`Enabled: False`) | `IT Help Desk` (Hold) | `P2 - High` (`8h`) | Hold until written HR/manager approval |

## Proof & History

- Ticket proof: [`TKT-001` (`#872705`)](../tickets/TKT-001-locked-ad-account.md) · [Closed Dashboard](../assets/screenshots/closing/24-final-closed-dashboard.png)

| Version | Date | Author | Notes |
| :--- | :--- | :--- | :--- |
| `v1.0` | `2026-12-28` | Promise O. Imafidon | Tightened into direct technician voice with verified `TKT-001` evidence |