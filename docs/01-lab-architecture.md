# 01 — Lab Architecture & Active Directory Baseline

| Field | Value |
| :--- | :--- |
| **Document ID** | `DOC-001` |
| **Version / Status** | `v1.0` — Published (Lab-Verified) |
| **Owner** | Promise O. Imafidon — Corp IT Help Desk Lab |
| **Domain / Forest** | `corp.local` (`Windows Server 2025` DC) |
| **Topology Proof** | [Updated Network Topology](https://www.google.com/search?q=..%2Fassets%2Fscreenshots%2Fsetup%2Flab-topology.png) |

---

## 1. Architecture Summary (Dual-Hypervisor Design)

This lab simulates a small-enterprise Windows Active Directory environment running alongside a dedicated Linux ticketing server (**osTicket v1.18.5**) across **VirtualBox** and **Hyper-V**, bridged by a dual-homed Domain Controller (`DC01`).

&lt;p align=&quot;center&quot;&gt;&lt;img src=&quot;../assets/screenshots/setup/lab-topology.png&quot; width=&quot;85%&quot;&gt;&lt;br&gt;&lt;em&gt;Figure 1: Dual-hypervisor lab network topology showing Corpnet (192.168.10.0/24), HyperV-Bridge (192.168.50.0/24), and TKT01 static IP (192.168.10.20).&lt;/em&gt;&lt;/p&gt;&lt;br&gt;

## 2. Host & Network Inventory (Verified)

| Host | OS / Hypervisor | Network / Adapter | IP / Subnet | DNS / Role |
| :--- | :--- | :--- | :--- | :--- |
| **`DC01`** (`DC01-Server2025`) | Windows Server 2025 (VirtualBox) | `Corpnet` · `HyperV-Bridge` · `Internet` (NAT) | `192.168.10.10/24` · `192.168.50.10/24` · `10.0.2.15/24` | AD DS, DNS (`A`+`PTR`), DHCP (`192.168.10.10`), SMB Shares, GPOs |
| **`TKT01-Ubuntu`** (`tkt01`) | Ubuntu Server (VirtualBox Headless) | `enp0s3` (`Corpnet`) · `enp0s8` (NAT) | `192.168.10.20/24` (static) · `10.0.3.15/24` | LAMP (`PHP 8.5.4`, MariaDB `osticket_db`), **osTicket v1.18.5** |
| **`CL01`** | Windows 11 Enterprise (VirtualBox) | `Corpnet` · `Internet` (NAT) | `192.168.10.100/24` (DHCP, blank gw) · `10.0.3.15/24` | Primary domain-joined client (`DNS: 192.168.10.10`, `DC01` `Stratum 2`) |
| **`CL02`** | Windows 11 Enterprise (Hyper-V) | `HyperV-Bridge` | `192.168.50.20/24` | Secondary domain-joined client (`DNS: 192.168.50.10`; routing to `.10.20` planned in v2) |

## 3. Active Directory OU & Security Group Structure

| Container / OU | Purpose | Verified Accounts / Groups |
| :--- | :--- | :--- |
| `OU=IT-Staff,DC=corp,DC=local` | Delegated Tier-1 IT staff | `t1.agent` (`HelpDesk-Tier1` delegated on `OU=Departments`) |
| `OU=Departments,DC=corp,DC=local` | Standard end users (GPO-linked) | `j.smith` (`GG-HR`), `m.jones` (`GG-Sales`), `s.jenkins` (`GG-HR`) |
| `OU=Workstations,OU=Computers,OU=Corp,DC=corp,DC=local` | Domain-joined client computers | `CL01` |
| `OU=Disabled-Accounts,DC=corp,DC=local` | Terminated / security-hold accounts | `old.user`, `a.carter` (`Enabled: False`) |

## 4. Verified Group Policy Objects (7 Active GPOs)

| GPO Name | Linked OU | Status / Verification |
| :--- | :--- | :--- |
| `USR-Drive-Mapping` | `corp.local/Corp/Users` & **`OU=Departments`** | Verified via non-elevated `gpresult /r` (`TKT-007` / `#467283`) |
| `USR-Desktop-Wallpaper` | `corp.local/Corp/Users` & **`OU=Departments`** | Verified via non-elevated `gpresult /r` (`TKT-009` / `#760463`) |
| `CMP-USB-Block` | `corp.local/Corp/Computers/Workstations` | Active workstation policy |
| `CMP-Workstation-Security` | `corp.local/Corp/Computers/Workstations` | Active workstation policy |
| `DC-Audit-Policy` | `corp.local/Domain Controllers` | Enables Event ID `4740` lockout auditing |
| `Default Domain Controllers Policy` | `corp.local/Domain Controllers` | Domain Controller baseline |
| `Default Domain Policy` | `corp.local` | Password (`12` chars min) & lockout (`5` attempts / `15` min) |

## 5. SMB Shares & Permission Baseline (`DC01`)

| Share Name | Local Path | Key Verification |
| :--- | :--- | :--- |
| `HR` | `C:\Shares\Departments\HR` | Mapped for `GG-HR` members (`j.smith`, `s.jenkins`) |
| `IT` | `C:\Shares\Departments\IT` | Internal IT share |
| `Sales` | `C:\Shares\Departments\Sales` | `CORP\GG-Sales`: SMB Share **`Change`** + NTFS **`(OI)(CI)(M)`** (`TKT-008` / `#660663`) |
| `Wallpaper` | `C:\Shares\Wallpaper` | Source folder for `USR-Desktop-Wallpaper` |

## 6. Proof of Results

- **Kerberos trust & DNS verified:** `CL01` authenticates via `DC01.corp.local` (`0x0 NERR_Success` after `TKT-006`), resolves `tickets.corp.local` → `192.168.10.20`, and syncs time to `DC01.corp.local` (`Stratum 2`, `TKT-011`).
- **Real OU link gap repaired:** Linking `USR-Drive-Mapping` and `USR-Desktop-Wallpaper` directly to `OU=Departments` permanently fixed user policy delivery for new hires such as `s.jenkins` (`TKT-014`).
