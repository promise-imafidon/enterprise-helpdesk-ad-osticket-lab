# KB-001: Active Directory Account Lockout Triage & Unlock SOP

## Document Control

| Field | Value |
| :--- | :--- |
| **Article ID** | `KB-001` |
| **Version / Status** | `v1.0` — Published (Lab-Verified) |
| **Category** | Active Directory / Identity & Access |
| **Owner / Scope** | Corp IT Help Desk (`HelpDesk-Tier1` / `IT Help Desk`) |
| **SLA Target** | `P2 - High` (8-hour resolution) |
| **Validation Ticket** | `TKT-001` (`#872705` — `j.smith` locked out from `CL01`) |
| **Last Tested Date** | `2026-12-24` |
| **Domain / Host** | `corp.local` (`DC01` — `192.168.10.10`) |

---

## 1. Verified Proof of Results (`TKT-001` / `#872705`)

| Metric | Observed Result |
| :--- | :--- |
| **Affected User / Source** | `j.smith` (`John Smith`) — `Caller Computer Name: CL01` |
| **Root Cause Identified** | AD account lockout after exceeding `5` invalid password attempts (Event ID `4740`) |
| **Before → After State** | `LockedOut: True` → `LockedOut: False` |
| **Resolution Time vs. SLA** | **`53 min` / `8h` (`P2 - High`) — SLA Met** |
| **Closed By / Queue** | `Tier1 Agent` (`t1.agent`) — `IT Help Desk` (`12/24/26 9:14 PM`) |
| **Security Control** | Identity verified before unlock; zero passwords requested or stored in ticket |

---

## 2. Purpose & Policy Baseline

Provide Tier-1 agents with a repeatable, least-privilege procedure to investigate, unlock, and document Active Directory account lockouts **without** asking users for passwords or unlocking accounts blindly before checking the lockout source.

Verified on `DC01` using `net accounts`:

- **Lockout threshold:** `5` invalid attempts
- **Lockout duration:** `15` minutes
- **Minimum password length:** `12` characters

## 3. Prerequisites & Least-Privilege Scope

- Tier-1 account inside the **`HelpDesk-Tier1`** AD security group (delegated control over `OU=Departments`).
- PowerShell access on `DC01` (or RSAT Active Directory module on an authorized admin workstation).
- Active osTicket ticket assigned to **`IT Help Desk`**.

## 4. Step-by-Step Procedure

### Step 1 — Verify User Identity (Security Gate)
Confirm the caller's username, department, and recent activity (e.g., recent password change or open session on another PC) before inspecting or modifying AD state. Never ask for the user's password.

### Step 2 — Check Lockout Status in Active Directory
Run in PowerShell on `DC01` (replace `j.smith` with the affected `SamAccountName`):

```powershell
Get-ADUser -Identity j.smith -Properties LockedOut, BadLogonCount, AccountLockoutTime | Select-Object SamAccountName, LockedOut, BadLogonCount, AccountLockoutTime
```

- If `LockedOut` is **`True`**, continue to Step 3.
- If `LockedOut` is **`False`**, check whether the account is **Disabled** (`Enabled: False`). Do **not** re-enable disabled accounts without written HR/manager approval (see `TKT-003` / `#402737`).

### Step 3 — Identify the Lockout Source (Event ID `4740`)
Query the **Security** event log on `DC01` for Event ID **`4740`** to capture the **`Caller Computer Name`**:

```powershell
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 5 | Select-Object TimeCreated, Message
```

> **Why this matters:** Unlocking without checking Event ID `4740` risks repeat lockouts minutes later if a phone, mapped drive, or cached session continues submitting stale credentials.

### Step 4 — Unlock the Account & Verify Recovery
Unlock the account and immediately confirm `LockedOut` returns **`False`**:

```powershell
Unlock-ADAccount -Identity j.smith; Get-ADUser -Identity j.smith -Properties LockedOut | Select-Object SamAccountName, LockedOut
```

### Step 5 — Document & Close in osTicket
1. Add an **Internal Note** recording the affected user, Event ID **`4740`**, **`Caller Computer Name`**, and verified `LockedOut: False` output.
2. Select Canned Response **`Account Lockout Resolved (AD)`** *(scoped to `IT Help Desk`)*.
3. Set the ticket status to **Closed**.

## 5. Escalation Matrix

| Condition | Target Queue | Priority / SLA | Action |
| :--- | :--- | :--- | :--- |
| Repeated lockouts from unrecognized host/IP | `Security & Compliance` | `P1 - Critical` (`4h`) | Escalate immediately; do not keep unlocking |
| Multiple users locked out simultaneously | `Security & Compliance` | `P1 - Critical` (`4h`) | Suspected password-spraying; alert Security |
| Account is `Enabled: False` (Disabled) | `IT Help Desk` (Hold) | `P2 - High` (`8h`) | Refuse reactivation pending written HR/manager approval |

## 6. Evidence & Revision History

- **Evidence Folder:** `../assets/screenshots/tickets/TKT-001/` (Event ID `4740` showing `Caller Computer Name: CL01` + closed osTicket **`#872705`**).
- **Dashboard Proof:** [Figure 24 — Closed Tickets Dashboard](https://www.google.com/search?q=..%2Fassets%2Fscreenshots%2Fclosing%2F24-final-closed-dashboard.png)

