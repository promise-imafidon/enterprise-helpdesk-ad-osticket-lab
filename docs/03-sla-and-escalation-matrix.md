# 03 — SLA Tiers, Auto-Routing & Escalation Matrix

| Field | Value |
| :--- | :--- |
| **Document ID** | `DOC-003` |
| **Version / Status** | `v1.0` — Published (Lab-Verified) |
| **System** | **osTicket v1.18.5** (`http://tickets.corp.local/scp`) |
| **Validated Against** | `14 / 14` closed tickets (`TKT-001`–`TKT-014`) |

---

## 1. SLA Plan Definitions

| SLA Plan | Target Resolution | Intended Impact | Example Lab Tickets |
| :--- | :--- | :--- | :--- |
| **`P1 - Critical`** | **`4 hours`** | Security incident, domain trust failure, NTP drift, or broken core GPO | `TKT-006` (`#608769`), `TKT-007` (`#467283`), `TKT-009` (`#760463`), `TKT-011` (`#159759`), `TKT-013` (`#120216`) |
| **`P2 - High`** | **`8 hours`** | User unable to sign in, DNS failure, or broken workstation networking | `TKT-001` (`#872705`), `TKT-002` (`#494456`), `TKT-003` (`#402737`), `TKT-004` (`#397710`), `TKT-005` (`#335897`) |
| **`P3 - Normal`** | **`24 hours`** | Single-user print spooler crash or disk cleanup check | `TKT-010` (`#872866`), `TKT-012` (`#287758`) |
| **`P4 - Low`** | **`72 hours`** | Standard onboarding request or non-urgent permission adjustment | `TKT-008` (`#660663`), `TKT-014` (`#797099`) |

## 2. Measured Proof of SLA Performance (Sample Verified Tickets)

| Lab Ticket | osTicket ID | Priority / SLA | Actual Resolution Time | Result |
| :--- | :--- | :--- | :--- | :--- |
| **`TKT-013`** (Payroll Phishing) | `#120216` | `Emergency` / `P1 - Critical` (`4h`) | **`10 min`** (`1:28 AM` → `1:38 AM`) | **SLA Met (`96%` headroom)** |
| **`TKT-002`** (AD Password Reset) | `#494456` | `P2 - High` (`8h`) | **`15 min`** | **SLA Met** |
| **`TKT-003`** (Disabled Account Hold) | `#402737` | `P2 - High` (`8h`) | **`18 min`** | **SLA Met** |
| **`TKT-004`** (DNS Failure) | `#397710` | `P2 - High` (`8h`) | **`23 min`** | **SLA Met** |
| **`TKT-001`** (AD Lockout) | `#872705` | `P2 - High` (`8h`) | **`53 min`** | **SLA Met (`KB-001`)** |

## 3. Department Routing & Escalation Matrix

| Help Topic | Assigned Department | Handler Role | When to Escalate Further |
| :--- | :--- | :--- | :--- |
| Account Access / Lockout / Password Reset | **`IT Help Desk`** | `Tier1 Agent` (`t1.agent`) | Repeated lockouts from unknown host/IP → `Security & Compliance` (`P1`) |
| Hardware & Workstations | **`IT Help Desk`** | `Tier1 Agent` (`t1.agent`) | Multi-user print server crash or bad driver → `IT Infrastructure` (`P1`/`P2`) |
| Onboarding & Permissions | **`IT Help Desk`** | `Tier1 Agent` (`t1.agent`) | Disabled account reactivation request → Hold pending written HR/manager approval |
| Network & DNS | **`IT Infrastructure`** | `IT Admin` (`ostadmin`)* | Multi-subnet outage or DHCP exhaustion → Senior Network Engineer |
| Domain & Group Policy | **`IT Infrastructure`** | `IT Admin` (`ostadmin`)* | Persistent `0x56` after repair or replication errors → Domain Admin |
| Security / Phishing Incident | **`Security & Compliance`** | `IT Admin` (`ostadmin`)* | Credential entered or link clicked → Immediate host isolation & password reset |

*\*In v2, dedicated Tier-2 specialist logins will replace `IT Admin` for `IT Infrastructure` and `Security & Compliance`.*

## 4. Ticket Closure Standard (100% Compliance Across 14 Tickets)

Every closed ticket contains **3 thread entries**:
1. **Requester Submission** — Clear symptom reported by the end user.
2. **IT-Only Internal Note** — Root cause, exact PowerShell/diagnostic commands, observed output, and zero plaintext credentials.
3. **User-Facing Resolution Reply** — Plain-English confirmation (canned response on `IT Help Desk`, tailored manual reply on escalated queues).
