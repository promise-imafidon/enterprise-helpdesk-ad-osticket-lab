# Tier-1 Help Desk Ticketing & Incident Lab (`corp.local`)

**Business-ready IT support simulation** demonstrating how a small-to-mid-sized organization reduces downtime, limits security blast radius, meets SLAs, and turns ad-hoc troubleshooting into repeatable, audit-ready operations using **Active Directory** and **osTicket v1.18.5**.

---

## Business Impact — What This Solves for an Organization

| Operational Risk | Technical Control Implemented | Organizational Result |
| :--- | :--- | :--- |
| **Insider & Blast-Radius Risk** | Delegated `HelpDesk-Tier1` AD group + locked `t1.agent` to `IT Help Desk` only | Front-line staff resolve daily tickets **without** holding Domain Admin or viewing Security escalations. |
| **Employee Downtime** | Zero-reboot domain trust repair (`0x56 → 0x0`) & Print Spooler SOP (`KB-002`) | Restores access and printing in **minutes** instead of disruptive unjoin/rejoin reboots. |
| **Breach & Credential Exposure** | P1 phishing triage (`#120216` in **`10 min`**) + forced reset (`pwdLastSet: 0`) | Contains threats rapidly while ensuring **zero plaintext passwords** live in ticket history. |
| **Data Loss / Unverified Backups** | Automated `mariadb-dump` + `gzip -t` + `sha256sum` + 14-day retention | Protects ticket audit trails with **verified, tamper-evident recovery** rather than unverified snapshots. |
| **High Escalation Cost** | Standardized 3-entry ticket logs + 2 lab-verified SOPs (`KB-001`, `KB-002`) | Cuts repeat escalations and **speeds onboarding** for new Tier-1 technicians. |

## Proof of Results at a Glance

| KPI | Verified Result |
| :--- | :--- |
| **Tickets Resolved & Closed** | **`14 / 14` (`100%`)** — Request + Internal Note + Resolution Reply on every ticket |
| **Queue Separation Verified** | **`7`** closed by `Tier1 Agent` (`IT Help Desk`) · **`7`** by `IT Admin` (Escalated queues) |
| **Measured SLA Performance** | P1 Phishing: **`10 min` / `4h`** · AD Lockout: **`53 min` / `8h`** · DNS: **`23 min` / `8h`** |
| **Documentation & Automation** | **`4`** architecture/ops docs · **`2`** SOP KBs · **`2`** enterprise scripts · **`24 / 24`** screenshots |

---

## Final Closed Tickets Dashboard

&lt;p align=&quot;center&quot;&gt;&lt;img src=&quot;assets/screenshots/closing/24-final-closed-dashboard.png&quot; width=&quot;85%&quot;&gt;&lt;br&gt;&lt;em&gt;Figure 24: osTicket Closed Tickets dashboard (IT Admin view) confirming all 14 incidents (TKT-001 to TKT-014) resolved and closed across IT Help Desk, IT Infrastructure, and Security &amp; Compliance.&lt;/em&gt;&lt;/p&gt;&lt;br&gt;

## Lab Architecture

| Host | OS / Platform | IP / Network | Role |
| :--- | :--- | :--- | :--- |
| **`DC01`** (`DC01-Server2025`) | Windows Server 2025 (VirtualBox) | `192.168.10.10/24` (`Corpnet`) | AD DS (`corp.local`), DNS (`A`+`PTR`), DHCP, SMB Shares, GPOs |
| **`TKT01-Ubuntu`** (`tkt01`) | Ubuntu Server (VirtualBox Headless) | `192.168.10.20/24` (`Corpnet`) | LAMP (`PHP 8.5.4`, MariaDB `osticket_db`), **osTicket v1.18.5** |
| **`CL01`** | Windows 11 Enterprise (VirtualBox) | `192.168.10.100/24` (DHCP) | Primary domain-joined end-user & diagnostics workstation |
| **`CL02`** | Windows 11 Enterprise (Hyper-V) | `192.168.50.20/24` (`HyperV-Bridge`) | Secondary cross-hypervisor domain client *(routing to `.10.20` in v2)* |

&lt;p align=&quot;center&quot;&gt;&lt;img src=&quot;assets/screenshots/setup/lab-topology.png&quot; width=&quot;85%&quot;&gt;&lt;br&gt;&lt;em&gt;Figure 1: Dual-hypervisor network topology updated with TKT01 static IP (192.168.10.20/24) and internal DNS hostname (http://tickets.corp.local/).&lt;/em&gt;&lt;/p&gt;&lt;br&gt;

## Repository Structure & Quick Links

```text
tier1-helpdesk-ticketing-lab/
├── README.md                                  # Business impact, KPIs & architecture overview
├── LICENSE                                    # MIT License
├── docs/
│   ├── 01-lab-architecture.md                 # Hosts, AD OUs, 7 GPOs & SMB share baseline
│   ├── 02-ticketing-deployment.md             # osTicket v1.18.5, DNS, least privilege & backup
│   ├── 03-sla-and-escalation-matrix.md        # SLA tiers, measured times & routing matrix
│   └── 04-lessons-learned.md                  # 11 real troubleshooting bugs & root-cause fixes
├── tickets/
│   └── README.md                              # Master 14-ticket index (#872705 to #797099)
├── kb-articles/
│   ├── KB-001-ad-account-unlock-sop.md        # AD lockout SOP (Event 4740, 53m vs 8h SLA)
│   └── KB-002-print-spooler-recovery.md       # Print Spooler recovery (zero reboot)
├── scripts/
│   ├── create-test-users.ps1                  # Idempotent AD provisioning (-WhatIf, SecureString)
│   └── backup-tickets-db.sh                   # Consistent MariaDB backup + SHA-256 + retention
└── assets/screenshots/                        # 24 ordered lab & incident proofs
```

## v2 Roadmap / Enterprise Scaling Path

- External IMAP/SMTP fetching (or local `hMailServer`/`Mailpit` with `@corp.local` MX) & Microsoft Graph/OAuth
- LDAP/AD authentication sync in osTicket and SSO (SAML/OIDC)
- CSV-driven PowerShell JML (Joiner-Mover-Leaver) automation tied to closed osTicket IDs
- Internal HTTPS (TLS) certificate on `tickets.corp.local`
- Automated daily `cron` scheduling for `backup-tickets-db.sh` (`chmod 600 ~/.my.cnf`)
- Inter-subnet routing for `CL02` (`192.168.50.x`) → `tickets.corp.local` (`192.168.10.20`)
- Dedicated Tier-2 specialist logins separate from `IT Admin`
