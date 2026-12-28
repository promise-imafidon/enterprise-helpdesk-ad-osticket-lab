# Enterprise Help Desk Operations System (Active Directory & osTicket)

## The Business Problem
Growing teams lose hours and take on unnecessary risk when IT support runs out of shared inboxes or chat messages:
- **Downtime drags on** because staff don't have repeatable fixes for lockouts, broken network settings, or stalled printers.
- **Security exposure widens** when front-line techs hold Domain Admin rights, passwords get pasted into tickets, or phishing reports wait behind routine requests.
- **Senior engineers get pulled into Tier-1 work** because there's no clear routing, SLA target, or knowledge base.
- **Audits and recovery fail** when ticket history isn't backed up, tested, or separated by role.

## The Solution
I built and stress-tested a complete, low-cost help desk environment using **Windows Server 2025 Active Directory**, **osTicket v1.18.5** (headless Linux server), **PowerShell**, and **Bash**—configured to mirror how a real IT department operates:
- **Separated access by role:** Front-line agents handle daily tickets without touching Domain Admin or Security queues.
- **Automated routing & SLAs:** Requests sort automatically into `IT Help Desk`, `IT Infrastructure`, or `Security & Compliance` with clear response targets (`4h` to `72h`).
- **Standardized resolution:** Every incident follows a documented path—internal root-cause note, user reply, and zero passwords stored in ticket history.
- **Repeatable operations & recovery:** Provisioning and database backups run through tested scripts instead of manual one-offs.

## Proof of Results (Verified Outcomes)

| Business Outcome | Verified Evidence in This Repo |
| :--- | :--- |
| **100% ticket completion with full audit trail** | **14 / 14** tickets closed (`#872705`–`#797099`), each with 3 entries (request, internal note, reply) — [View all 14](tickets/README.md) |
| **Least-privilege role separation proven in production view** | **7** tickets closed by `Tier1 Agent` (`IT Help Desk`) vs. **7** escalated tickets closed by `IT Admin` (`IT Infrastructure` & `Security & Compliance`) — see Figure 24 below |
| **Fast incident & security response** | P1 phishing triage contained in **10 min** (`4h` SLA) · AD lockout resolved in **53 min** (`8h` SLA) · DNS outage fixed in **23 min** (`8h` SLA) — [`docs/03-sla-and-escalation-matrix.md`](docs/03-sla-and-escalation-matrix.md) |
| **Zero-reboot recovery protecting staff uptime** | Domain trust (`0x56 → 0x0`) and Print Spooler (`KB-002`) restored in minutes with zero workstation reboots |
| **Protected credentials & verified recovery** | Forced password reset at first logon (`pwdLastSet: 0`), zero hardcoded passwords in [`scripts/create-test-users.ps1`](scripts/create-test-users.ps1), and integrity-checked backups (`gzip -t` + `sha256sum`, 14-day retention) in [`scripts/backup-tickets-db.sh`](scripts/backup_tickets_db.sh) |
| **Lower repeat escalations** | **2** lab-verified SOPs ([`KB-001`](kb-articles/KB-001-ad-account-unlock-sop.md), [`KB-002`](kb-articles/KB-002-print-spooler-recovery.md)), **4** ops docs (`01–04`), and **24 / 24** timestamped screenshots |

## Final Closed Tickets Dashboard

<p align="center">
  <img src="assets/screenshots/closing/24-final-closed-dashboard.png" alt="osTicket Closed Tickets dashboard showing all 14 resolved incidents" width="85%">
  <br>
  <em>Figure 24: Closed Tickets dashboard confirming all 14 incidents (TKT-001 to TKT-014) resolved and separated by role (Tier1 Agent vs. IT Admin).</em>
</p>
<br>

## Quick Review Guide (60 Seconds)
- **Executive & Operations Docs:** [`01-lab-architecture`](docs/01-lab-architecture.md) · [`02-ticketing-deployment`](docs/02-ticketing-deployment.md) · [`03-sla-and-escalation-matrix`](docs/03-sla-and-escalation-matrix.md) · [`04-lessons-learned`](docs/04-lessons-learned.md)
- **Full Incident Evidence:** [`tickets/README.md`](tickets/README.md) (links to all 14 individual case studies)
- **Reusable SOPs & Automation:** [`KB-001`](kb-articles/KB-001-ad-account-unlock-sop.md) · [`KB-002`](kb-articles/KB-002-print-spooler-recovery.md) · [`create-test-users.ps1`](scripts/create-test-users.ps1) · [`backup-tickets-db.sh`](scripts/backup_tickets_db.sh)

## Next Phase (v2)
- External email ingestion (IMAP/SMTP or local mail server) and `@corp.local` MX routing
- LDAP/AD authentication sync and SSO (SAML/OIDC)
- Internal HTTPS (TLS) on `tickets.corp.local`
- Scheduled daily backups via `cron` (`chmod 600 ~/.my.cnf`)
- Inter-subnet routing so `CL02` (`192.168.50.x`) reaches `tickets.corp.local`
- Separate Tier-2 specialist logins for `IT Infrastructure` and `Security & Compliance`
