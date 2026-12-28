# TKT-014 — New-Hire AD Onboarding: Sarah Jenkins (`#797099`)

**Mary Jones** (`m.jones@corp.local`) requested an Active Directory account for new HR hire **Sarah Jenkins (`s.jenkins`)**. Closed by **`Tier1 Agent`** under `IT Help Desk` (`P4 - Low`, `72h` SLA — `12/27/26 1:58 AM`).

## What Happened & How I Fixed It
I created `s.jenkins` inside **`OU=Departments,DC=corp,DC=local`**, enabled the account, forced a password change at first logon (**`pwdLastSet: 0`**), and added her to **`GG-HR`** for access to the `HR` share.

Because `USR-Drive-Mapping` and `USR-Desktop-Wallpaper` were linked to `OU=Departments` earlier (`TKT-007`, `TKT-009`), Sarah inherits the right department policies automatically on day one. I did **not** put the temporary password inside osTicket—only noted that it would be shared securely out-of-band.

## Why It Matters
Standardized, least-privilege onboarding gets new hires productive on day one while keeping temporary credentials completely out of ticket logs.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-014/01-newhire-onboarding-ad.png" alt="PowerShell Get-ADUser verification for new hire s.jenkins" width="85%">
  <br>
  <em>Figure 23: PowerShell verification confirming s.jenkins is enabled in OU=Departments, forced to reset password at logon (pwdLastSet: 0), and added to GG-HR.</em>
</p>
<br>
