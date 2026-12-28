# 03 — SLA Tiers & Escalation Matrix

Every ticket in osTicket routes automatically by Help Topic into one of three departments and four SLA targets. I kept the rules simple so routine fixes stay with Tier-1 and sensitive or domain-wide issues jump straight to the right queue.

## SLA Targets

| SLA | Target | Used For | Lab Tickets |
| :--- | :--- | :--- | :--- |
| **`P1 - Critical`** | **`4h`** | Security incidents, broken domain trust, NTP drift, broken core GPOs | `TKT-006`, `TKT-007`, `TKT-009`, `TKT-011`, `TKT-013` |
| **`P2 - High`** | **`8h`** | Account lockouts, password resets, DNS or workstation network outages | `TKT-001`, `TKT-002`, `TKT-003`, `TKT-004`, `TKT-005` |
| **`P3 - Normal`** | **`24h`** | Single-user print spooler crash or disk cleanup check | `TKT-010`, `TKT-012` |
| **`P4 - Low`** | **`72h`** | Onboarding requests and non-urgent share permissions | `TKT-008`, `TKT-014` |

## Actual Times Recorded

- **`TKT-013`** (Payroll phishing, `P1 - Critical` / `4h`): **`10 min`** (`1:28 AM` → `1:38 AM`)
- **`TKT-002`** (AD password reset, `P2 - High` / `8h`): **`15 min`**
- **`TKT-003`** (Disabled account hold, `P2 - High` / `8h`): **`18 min`**
- **`TKT-004`** (DNS failure, `P2 - High` / `8h`): **`23 min`**
- **`TKT-001`** (AD lockout, `P2 - High` / `8h`): **`53 min`** (`KB-001`)

## Routing & When to Escalate

| Help Topic | Department | Handled By | Escalate When |
| :--- | :--- | :--- | :--- |
| Account Access / Lockout / Reset | `IT Help Desk` | `Tier1 Agent` | Repeated lockouts from unknown host/IP → `Security & Compliance` (`P1`) |
| Hardware & Workstations | `IT Help Desk` | `Tier1 Agent` | Bad driver or multiple users affected → `IT Infrastructure` (`P1`/`P2`) |
| Onboarding & Permissions | `IT Help Desk` | `Tier1 Agent` | Disabled account requested back → hold pending written HR/manager approval |
| Network & DNS | `IT Infrastructure` | `IT Admin`* | Multi-subnet outage or DHCP exhaustion → Senior Network Engineer |
| Domain & Group Policy | `IT Infrastructure` | `IT Admin`* | Trust fails again after repair or replication breaks → Domain Admin |
| Security / Phishing Incident | `Security & Compliance` | `IT Admin`* | Link clicked or password entered → isolate PC and reset password immediately |

*\*In v2, dedicated Tier-2 logins replace `IT Admin` for specialist queues.*

## Closure Standard

All **14 closed tickets** have **3 thread entries**: the user's request, an IT-only internal note (root cause, commands, output, zero passwords), and a plain-English reply.
