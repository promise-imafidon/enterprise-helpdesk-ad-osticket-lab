# TKT-001 — Locked AD Account (`#872705`)

**John Smith** (`j.smith@corp.local`) couldn't sign in to `CL01` because his Active Directory account was locked out. Closed in **53 minutes** by **`Tier1 Agent`** under `IT Help Desk` (`P2 - High`, `8h` SLA — `12/24/26 9:14 PM`). Related SOP: [`KB-001`](../kb-articles/KB-001-ad-account-unlock-sop.md).

## What Happened & How I Fixed It
Domain policy on `DC01` locks accounts after **`5` bad attempts** for **`15` minutes** (min password length: `12` chars). Instead of unlocking blindly, I checked the **Security Event Log** on `DC01` for Event ID **`4740`**:

```powershell
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 5 | Select-Object TimeCreated, Message
```

That pointed straight to **`Caller Computer Name: CL01`**. Once I confirmed the source, I unlocked `j.smith` and verified `LockedOut` flipped back to **`False`**:

```powershell
Unlock-ADAccount -Identity j.smith; Get-ADUser -Identity j.smith -Properties LockedOut | Select-Object SamAccountName, LockedOut
```

I logged Event ID `4740` and `CL01` in an internal note, replied with the **`Account Lockout Resolved (AD)`** canned response, and closed `#872705`.

## Why It Matters
Finding the lockout source first stops repeat lockouts from stale sessions or bad devices—and delegates the fix to Tier-1 without handing out Domain Admin rights.

## Proof Screenshots

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-001/01-ad-lockout-event-4740.png" alt="Security Event ID 4740 showing lockout source CL01" width="85%">
  <br>
  <em>Figure 7: Security Event ID 4740 on DC01 identifying Caller Computer Name: CL01 as the source of the j.smith account lockout.</em>
</p>
<br>

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-001/02-ad-lockout-resolved-ticket.png" alt="Closed osTicket #872705 for AD account lockout" width="85%">
  <br>
  <em>Figure 8: Closed osTicket #872705 under IT Help Desk documenting the Event ID 4740 check, unlock, and 53-minute resolution.</em>
</p>
<br>
