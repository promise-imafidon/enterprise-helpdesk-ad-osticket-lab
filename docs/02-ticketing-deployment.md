# 02 — Ticketing System Deployment & Enterprise Controls

| Field | Value |
| :--- | :--- |
| **Document ID** | `DOC-002` |
| **Version / Status** | `v1.0` — Published (Lab-Verified) |
| **Platform** | **osTicket v1.18.5** on Ubuntu Server (`tkt01` / `192.168.10.20`) |
| **Database** | MariaDB `osticket_db` (dedicated user: `osticket_user`) |
| **Web Endpoint** | `http://tickets.corp.local/` & `http://tickets.corp.local/scp` |

---

## 1. Deployment Stack (Verified)

- **Web & Runtime:** Apache2 + **PHP `8.5.4`** (`php-imap` omitted intentionally — external mail fetching deferred to v2).
- **Application Path:** `/var/www/osticket`
- **Hardening Completed Post-Install:**
  - Set `ost-config.php` permissions to **`0644`**.
  - Deleted `/var/www/osticket/setup/` directory completely to block re-installation attacks.
- **Headless Operation:** `TKT01-Ubuntu` runs in VirtualBox via **`Start without GUI`** to conserve host RAM while serving osTicket continuously.

## 2. Three Enterprise Best Practices Implemented

### A. Internal DNS Hostname (No Raw IP Access)
Created both forward (**`A`**) and reverse (**`PTR`**) records inside Windows DNS Manager on `DC01`:
- **`tickets.corp.local` → `192.168.10.20`** (`A` record)
- **`192.168.10.20` → `tickets.corp.local`** (`PTR` record)
- **Proof:** Verified end-to-end resolution from `CL01` (`TKT-004` / `#397710`) after restoring `Corpnet` DNS from `192.168.10.99` to `192.168.10.10`.

### B. Least-Privilege Access Model

| Layer | Account / Group | Access Scope |
| :--- | :--- | :--- |
| Active Directory | `HelpDesk-Tier1` (`t1.agent`) | Delegated control on `OU=Departments` only (not Domain Admin) |
| osTicket Admin | `ostadmin` (`IT Admin`) | Primary: `IT Help Desk`; `Extended Access` (`All Access`) added for `IT Infrastructure` & `Security & Compliance` |
| osTicket Tier-1 Agent | `t1.agent` (`Tier1 Agent`) | Non-admin, **`Expanded Access`**, **`IT Help Desk` only** |
| Database | `osticket_user` | Dedicated MariaDB account scoped to `osticket_db` only |
| End Users | `j.smith`, `m.jones`, `s.jenkins` | Self-service portal only (`http://tickets.corp.local/`) |

- **Proof of Separation:** On the final Closed Tickets dashboard (`Figure 24`), `Tier1 Agent` closed **7** `IT Help Desk` tickets while `IT Admin` closed **7** escalated `IT Infrastructure` and `Security & Compliance` tickets.

### C. Repeatable Backup & Recovery
- **Initial Verified Baseline Backup:** `~/backups/osticket_db_phase2_2026-12-23.sql` (`145K`).
- **Automated Backup Script:** [scripts/backup-tickets-db.sh](https://www.google.com/search?q=..%2Fscripts%2Fbackup-tickets-db.sh)
  - Restrictive **`umask 077`**, zero plaintext passwords on CLI.
  - InnoDB-safe **`--single-transaction`** dump compressed to `.sql.gz` via atomic `.tmp` rename.
  - Automatic **`gzip -t`** corruption check + **`.sha256`** checksum file + **14-day retention** cleanup.
- **VM Protection:** Clean Hypervisor snapshots taken at phase checkpoints.

## 3. Configuration Summary (Phase 3)

- **3 Departments:** `IT Help Desk` *(default)*, `IT Infrastructure`, `Security & Compliance`
- **4 SLA Plans:** `P1 - Critical` (`4h`), `P2 - High` (`8h`), `P3 - Normal` (`24h`), `P4 - Low` (`72h`)
- **6 Auto-Routing Help Topics:** Route incoming user tickets automatically to the right queue and SLA.
- **3 Canned Responses** *(scoped to `IT Help Desk`)*: `Account Lockout Resolved (AD)`, `Password Reset Completed`, `Ticket Escalated to Specialist Team`.

## 4. Deferred to v2 (Intentional Scope Control)

- External IMAP/SMTP fetching or local `hMailServer`/`Mailpit` (`@corp.local` MX)
- LDAP/AD authentication sync & SSO (SAML/OIDC)
- Internal HTTPS (TLS) certificate for `tickets.corp.local`
- Daily `cron` scheduling for `backup-tickets-db.sh` (`chmod 600 ~/.my.cnf`)
- Inter-subnet routing for `CL02` (`192.168.50.20`) to reach `192.168.10.20`
