# TKT-002 — AD Password Reset (`#494456`)

**Mary Jones** (`m.jones@corp.local`) forgot her domain password and couldn't sign in. Ticket closed in **15 minutes** by **`Tier1 Agent`** under `IT Help Desk` (`P2 - High`, `8h` SLA — `12/24/26 9:51 PM`).

## What Happened & How I Fixed It
After verifying Mary's identity, I reset her password in Active Directory (`DC01`) and checked **"User must change password at next logon"** (`pwdLastSet = 0`). That way she chooses her own private password immediately, and no permanent password ever sits inside the ticket.

I logged a brief internal note, replied with the **`Password Reset Completed`** canned response, and closed `#494456`.

*(Side note caught during this ticket: osTicket's default Thank-You Page didn't show `%{ticket.number}`—I noted the Admin Panel template fix in `docs/04-lessons-learned.md`.)*

## Why It Matters
Fast password resets get staff back to work in minutes while keeping credentials private and enforcing immediate self-service password rotation.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-002/01-ad-password-reset-closed.png" alt="Closed osTicket #494456 for AD password reset" width="85%">
  <br>
  <em>Figure 9: Closed osTicket #494456 confirming AD password reset for m.jones with forced password change at next logon (pwdLastSet = 0).</em>
</p>
<br>