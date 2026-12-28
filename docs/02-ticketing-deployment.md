# 02 — Ticketing Deployment (osTicket v1.18.5)

I deployed **osTicket v1.18.5** on **`TKT01-Ubuntu`** (`192.168.10.20`) running headless in VirtualBox (`Start without GUI`) to save RAM while keeping the help desk online in the background.

## Stack & Post-Install Hardening

- **Runtime:** Apache2 + **PHP `8.5.4`** + MariaDB (`osticket_db`, dedicated user `osticket_user`). I skipped `php-imap` on purpose since email fetching is saved for v2.
- **App path:** `/var/www/osticket`
- **Hardening:** Set `ost-config.php` to **`0644`** and deleted `/var/www/osticket/setup/` so nobody can re-run the installer.

## Three Best Practices I Built In

1. **Internal DNS instead of raw IPs** — Added both `A` (`tickets.corp.local` → `192.168.10.20`) and `PTR` (`192.168.10.20` → `tickets.corp.local`) records on `DC01`. Users hit **`http://tickets.corp.local/`** and agents use `/scp`.
2. **Least-privilege accounts everywhere** —
   - **`HelpDesk-Tier1`** (`t1.agent`): delegated on `OU=Departments` only—not Domain Admin.
   - **`t1.agent` in osTicket**: non-admin, `Expanded Access`, **`IT Help Desk` only**.
   - **`ostadmin` (`IT Admin`)**: `All Access` added under `Extended Access` for `IT Infrastructure` and `Security & Compliance`.
   - **`osticket_user`**: scoped strictly to `osticket_db`.
3. **Repeatable DB backups** — Took an initial `145K` SQL dump (`~/backups/osticket_db_phase2_2026-12-23.sql`), then wrapped ongoing backups in [`scripts/backup-tickets-db.sh`](../scripts/backup_tickets_db.sh) (`umask 077`, `--single-transaction`, `gzip -t`, `.sha256` checksum, 14-day cleanup, zero CLI passwords).

## Phase 3 Configuration

- **3 Departments:** `IT Help Desk` *(default)*, `IT Infrastructure`, `Security & Compliance`
- **4 SLAs:** `P1 - Critical` (`4h`), `P2 - High` (`8h`), `P3 - Normal` (`24h`), `P4 - Low` (`72h`)
- **6 Help Topics:** Auto-route tickets straight to the right department and SLA
- **3 Canned Responses** *(`IT Help Desk` only)*: `Account Lockout Resolved (AD)`, `Password Reset Completed`, `Ticket Escalated to Specialist Team`

## Left for v2

External IMAP/SMTP or local mail server (`@corp.local` MX), LDAP/AD sync & SSO, HTTPS (TLS) on `tickets.corp.local`, daily `cron` backup (`chmod 600 ~/.my.cnf`), inter-subnet routing for `CL02` (`192.168.50.x`), and separate Tier-2 specialist logins.
