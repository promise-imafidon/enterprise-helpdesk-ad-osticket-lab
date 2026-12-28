# Master Ticket Index (`TKT-001` to `TKT-014`)

All **14 simulated Tier-1 incidents and escalations** were logged, investigated, documented with IT-only internal notes and user-facing replies (**3 thread entries each**), and closed inside **osTicket v1.18.5** (`http://tickets.corp.local/scp`). Click any **`TKT-XXX`** link below to view the full story and screenshot proof.

## Final Closed Tickets Dashboard

<p align="center">
  <img src="../assets/screenshots/closing/24-final-closed-dashboard.png" alt="osTicket Closed Tickets dashboard showing all 14 resolved incidents" width="85%">
  <br>
  <em>Figure 24: osTicket Closed Tickets dashboard (IT Admin view) confirming all 14 incidents (TKT-001 to TKT-014) resolved and closed across IT Help Desk, IT Infrastructure, and Security &amp; Compliance.</em>
</p>
<br>

## Flagship Ticket Case Studies

- **[`TKT-001`: Locked AD Account (`#872705`)](TKT-001-locked-ad-account.md)** — Event ID `4740` (`CL01`), `53 min` vs `8h` SLA (`KB-001`)
- **[`TKT-006`: Broken Domain Trust (`#608769`)](TKT-006-broken-domain-trust.md)** — `nltest` `0x56` → zero-reboot `0x0 NERR_Success`
- **[`TKT-007`: GPO Mapped Drive (`#467283`)](TKT-007-gpo-mapped-drive.md)** — Fixed `OU=Departments` link, non-elevated `gpresult`, Kerberos refresh
- **[`TKT-008`: Share & NTFS Mismatch (`#660663`)](TKT-008-share-ntfs-mismatch.md)** — Upgraded `Sales` SMB Share `Read` → `Change`
- **[`TKT-013`: Payroll Phishing P1 (`#120216`)](TKT-013-phishing-escalation.md)** — `10 min` triage, zero exposure, `Security & Compliance` isolation

## Complete 14-Ticket Register

| Lab ID | osTicket ID | Incident Summary | Requester (`From`) | Department / SLA | Closed By | Date Closed | Key Proof / Outcome |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **[`TKT-001`](TKT-001-locked-ad-account.md)** | `#872705` | AD account lockout (`CL01`) | John Smith | `IT Help Desk` / `P2 - High` | `Tier1 Agent` | `12/24/26 9:14 PM` | Event ID `4740` (`CL01`), unlocked (`LockedOut: False`), `53 min` (`KB-001`) |
| **[`TKT-002`](TKT-002-ad-password-reset.md)** | `#494456` | AD password reset | Mary Jones | `IT Help Desk` / `P2 - High` | `Tier1 Agent` | `12/24/26 9:51 PM` | Reset with `pwdLastSet = 0`; resolved in `15 min` |
| **[`TKT-003`](TKT-003-disabled-account-hold.md)** | `#402737` | Disabled account security hold | Alex Carter | `IT Help Desk` / `P2 - High` | `Tier1 Agent` | `12/24/26 10:44 PM` | Held reactivation pending written HR/manager approval (`18 min`) |
| **[`TKT-004`](TKT-004-dns-resolution-failure.md)** | `#397710` | DNS resolution failure (`tickets.corp.local`) | John Smith | `IT Infrastructure` / `P2 - High` | `IT Admin` | `12/25/26 12:15 AM` | Restored DNS `192.168.10.99` → `192.168.10.10` (`23 min`) |
| **[`TKT-005`](TKT-005-wrong-static-ip-gateway.md)** | `#335897` | Wrong static IP / bogus gateway (`CL01`) | Mary Jones | `IT Infrastructure` / `P2 - High` | `IT Admin` | `12/25/26 10:01 PM` | `192.168.99.100` (`100% loss`) → DHCP `192.168.10.100` (`0% loss`, `2ms`) |
| **[`TKT-006`](TKT-006-broken-domain-trust.md)** | `#608769` | Broken domain trust relationship (`CL01`) | John Smith | `IT Infrastructure` / `P1 - Critical` | `IT Admin` | `12/25/26 11:10 PM` | `nltest` `0x56` → `Test-ComputerSecureChannel -Repair` → `0x0` (zero reboot) |
| **[`TKT-007`](TKT-007-gpo-mapped-drive.md)** | `#467283` | Mapped drive GPO not applying | John Smith | `IT Infrastructure` / `P1 - Critical` | `IT Admin` | `12/26/26 12:42 AM` | Linked `USR-Drive-Mapping` to `OU=Departments`, `GG-HR`, Kerberos refresh |
| **[`TKT-008`](TKT-008-share-ntfs-mismatch.md)** | `#660663` | NTFS / SMB Share permission mismatch (`Sales`) | Mary Jones | `IT Help Desk` / `P4 - Low` | `Tier1 Agent` | `12/26/26 1:07 AM` | Upgraded `Sales` SMB Share `Read` → `Change` to match NTFS `Modify` |
| **[`TKT-009`](TKT-009-wallpaper-gpo-update.md)** | `#760463` | Desktop wallpaper GPO not applying | John Smith | `IT Infrastructure` / `P1 - Critical` | `IT Admin` | `12/26/26 11:59 PM` | Linked `USR-Desktop-Wallpaper` to `OU=Departments`; verified `gpresult /r` |
| **[`TKT-010`](TKT-010-print-spooler-crash.md)** | `#872866` | Print jobs stuck / Print Spooler stopped | John Smith | `IT Help Desk` / `P3 - Normal` | `Tier1 Agent` | `12/27/26 12:12 AM` | Cleared `spool\PRINTERS\*`; `Spooler` `Stopped → Running` (`KB-002`) |
| **[`TKT-011`](TKT-011-ntp-clock-drift.md)** | `#159759` | NTP clock drift (`CL01` vs `DC01`) | John Smith | `IT Infrastructure` / `P1 - Critical` | `IT Admin` | `12/27/26 1:07 AM` | Local `w32tm /resync /force` → `DC01.corp.local` (`Stratum 2`) |
| **[`TKT-012`](TKT-012-low-disk-space-cleanup.md)** | `#287758` | Low disk space warning / temp cleanup | Mary Jones | `IT Help Desk` / `P3 - Normal` | `Tier1 Agent` | `12/27/26 1:23 AM` | Cleaned temp dirs; logged actual `34.59 GB` used / `28.33 GB` free |
| **[`TKT-013`](TKT-013-phishing-escalation.md)** | `#120216` | Payroll phishing email triage | John Smith | `Security & Compliance` / `P1 - Critical` | `IT Admin` | `12/27/26 1:38 AM` | `Emergency` triage in `10 min`; zero click, manual containment reply |
| **[`TKT-014`](TKT-014-newhire-onboarding-ad.md)** | `#797099` | New-hire AD onboarding (`s.jenkins` — HR) | Mary Jones | `IT Help Desk` / `P4 - Low` | `Tier1 Agent` | `12/27/26 1:58 AM` | `OU=Departments`, `GG-HR`, `pwdLastSet: 0`; no credentials in ticket |

## Queue Separation Summary

- **`Tier1 Agent` (`t1.agent` — `IT Help Desk` only):** Closed **7 / 14** tickets (`TKT-001`, `TKT-002`, `TKT-003`, `TKT-008`, `TKT-010`, `TKT-012`, `TKT-014`).
- **`IT Admin` (`ostadmin` — Escalated Departments):** Closed **7 / 14** tickets (`TKT-004`, `TKT-005`, `TKT-006`, `TKT-007`, `TKT-009`, `TKT-011`, `TKT-013` across `IT Infrastructure` and `Security & Compliance`).