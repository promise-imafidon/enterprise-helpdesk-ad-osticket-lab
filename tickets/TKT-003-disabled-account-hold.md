# TKT-003 — Disabled Account Security Hold (`#402737`)

**Alex Carter** (`a.carter`) submitted a ticket asking to get back into an account that showed a *"Your account has been disabled"* error. Handled in **18 minutes** by **`Tier1 Agent`** under `IT Help Desk` (`P2 - High`, `8h` SLA — `12/24/26 10:44 PM`).

## What Happened & How I Fixed It
Checking Active Directory on `DC01`, I saw `a.carter` was intentionally **disabled** (`Enabled: False`) inside **`OU=Disabled-Accounts`**.

Instead of casually flipping the account back on, I **held reactivation** and replied asking for written HR or manager approval first. Accounts in `OU=Disabled-Accounts` are usually tied to offboarding or security holds—blindly re-enabling one is a real breach risk.

## Why It Matters
Good IT support knows when to say *"not yet."* Protecting disabled accounts until proper approval arrives prevents unauthorized access from former staff or social-engineering requests.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-003/01-disabled-account-security-hold.png" alt="Closed osTicket #402737 for disabled account security hold" width="85%">
  <br>
  <em>Figure 10: Closed osTicket #402737 showing security-hold handling for disabled account a.carter pending written HR/manager approval.</em>
</p>
<br>
