# 01 — Lab Architecture

I built this lab across **VirtualBox** and **Hyper-V** to mirror a small company network: one Windows Server 2025 Domain Controller bridging two internal subnets, a headless Ubuntu server running **osTicket v1.18.5**, and two Windows 11 domain-joined clients.

## Network Topology

<p align="center">
  <img src="../assets/diagrams/lab-topology.png" alt="Dual-hypervisor network topology for corp.local" width="85%">
  <br>
  <em>Figure 1: Dual-hypervisor lab network topology showing Corpnet (192.168.10.0/24), HyperV-Bridge (192.168.50.0/24), and TKT01 (192.168.10.20/24).</em>
</p>
<br>

## Hosts & Networks

| Host | OS / Hypervisor | Network & IP | Role |
| :--- | :--- | :--- | :--- |
| **`DC01`** (`DC01-Server2025`) | Windows Server 2025 (VirtualBox) | `Corpnet` `192.168.10.10/24` · `HyperV-Bridge` `192.168.50.10/24` · NAT `10.0.2.15/24` | AD DS (`corp.local`), DNS (`A`+`PTR`), DHCP (`192.168.10.10`), SMB shares, GPOs |
| **`TKT01-Ubuntu`** (`tkt01`) | Ubuntu Server (VirtualBox Headless) | `enp0s3` `192.168.10.20/24` (static) · `enp0s8` `10.0.3.15/24` | LAMP (`PHP 8.5.4`, MariaDB `osticket_db`), **osTicket v1.18.5** |
| **`CL01`** | Windows 11 Enterprise (VirtualBox) | `Corpnet` `192.168.10.100/24` (DHCP, blank gw) · NAT `10.0.3.15/24` | Primary client & test workstation (`DNS: 192.168.10.10`, `DC01` `Stratum 2`) |
| **`CL02`** | Windows 11 Enterprise (Hyper-V) | `HyperV-Bridge` `192.168.50.20/24` | Secondary domain client (`DNS: 192.168.50.10`; routing to `.10.20` saved for v2) |

## AD OUs & Accounts

- **`OU=IT-Staff,DC=corp,DC=local`** — `t1.agent` (`HelpDesk-Tier1`, delegated control on `OU=Departments` only)
- **`OU=Departments,DC=corp,DC=local`** — `j.smith` (`GG-HR`), `m.jones` (`GG-Sales`), `s.jenkins` (`GG-HR`)
- **`OU=Workstations,OU=Computers,OU=Corp,DC=corp,DC=local`** — `CL01`
- **`OU=Disabled-Accounts,DC=corp,DC=local`** — `old.user`, `a.carter` (both `Enabled: False`)

## Active GPOs (7 Total)

| GPO | Linked To | Notes |
| :--- | :--- | :--- |
| `USR-Drive-Mapping` | `corp.local/Corp/Users` & **`OU=Departments`** | Added `OU=Departments` link in `TKT-007` (`#467283`) |
| `USR-Desktop-Wallpaper` | `corp.local/Corp/Users` & **`OU=Departments`** | Added `OU=Departments` link in `TKT-009` (`#760463`) |
| `CMP-USB-Block` | `corp.local/Corp/Computers/Workstations` | Workstation policy |
| `CMP-Workstation-Security` | `corp.local/Corp/Computers/Workstations` | Workstation policy |
| `DC-Audit-Policy` | `corp.local/Domain Controllers` | Turns on Event ID `4740` lockout logging |
| `Default Domain Controllers Policy` | `corp.local/Domain Controllers` | Default DC baseline |
| `Default Domain Policy` | `corp.local` | Password min `12` chars; lockout `5` tries / `15` min |

## SMB Shares (`DC01`)

- **`HR`** (`C:\Shares\Departments\HR`) — mapped for `GG-HR` (`j.smith`, `s.jenkins`)
- **`IT`** (`C:\Shares\Departments\IT`) — internal IT share
- **`Sales`** (`C:\Shares\Departments\Sales`) — `CORP\GG-Sales` set to Share **`Change`** + NTFS **`(OI)(CI)(M)`** (`TKT-008` / `#660663`)
- **`Wallpaper`** (`C:\Shares\Wallpaper`) — backs `USR-Desktop-Wallpaper`
