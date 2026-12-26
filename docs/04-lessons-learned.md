# 04 — Lessons Learned & Real Troubleshooting Log

| Field | Value |
| :--- | :--- |
| **Document ID** | `DOC-004` |
| **Version / Status** | `v1.0` — Published (Lab-Verified) |
| **Scope** | Real bugs, misconceptions, and quirks hit while building & testing `TKT-001`–`TKT-014` |

---

## Why This Document Matters

Clean lab guides often hide the mistakes. Documenting the exact errors hit during live testing—and the **root-cause fix** for each—shows real-world Tier-1/Tier-2 troubleshooting judgment instead of textbook copy-pasting.

## Verified Issues Hit & Exact Fixes

| # | Ticket / Phase | Symptom / Error | Root Cause | Exact Fix Applied |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `TKT-002` (`#494456`) | Thank-You Page hid the new Ticket ID after submission | osTicket's default Thank-You Page template omits `%{ticket.number}` | Documented fix in **Admin Panel → Manage → Pages → Thank-You Page** |
| **2** | `TKT-003` (`#402737`) | `This action requires a lock. Please try again!` | Temporary osTicket edit lock expired on open tab | Pressed **`F5`** to refresh and re-acquire lock cleanly |
| **3** | `TKT-004` (`#397710`) | New `IT Infrastructure` ticket invisible to both `t1.agent` and `ostadmin` | `t1.agent` was restricted to `IT Help Desk` by least privilege; `ostadmin` lacked Extended Access on specialist queues | Granted `ostadmin` `All Access` under **Extended Access** for `IT Infrastructure` & `Security & Compliance` *(must click **Add** + **Save Changes**)* |
| **4** | `TKT-005` (`#335897`) | `Remove-NetIPAddress` returned `ObjectNotFound` | `Set-NetIPInterface -Dhcp Disabled` had already cleared the dynamic lease | Verified harmless; `New-NetIPAddress` applied cleanly afterward |
| **5** | `TKT-006` (`#608769`) | `Test-ComputerSecureChannel` returned **`True`** right after resetting `CL01` | Cached secure-channel session returned a false-positive `True` | Used live **`nltest /sc_verify:corp.local`**, exposing **`0x56 ERROR_INVALID_PASSWORD`**, then repaired zero-reboot via `Test-ComputerSecureChannel -Repair` → **`0x0 NERR_Success`** |
| **6** | `TKT-007` (`#467283`) | `gpresult /r` showed `User Settings: N/A` for `j.smith` | Elevated *"Run as Administrator"* PowerShell executed under **`CORP\Administrator`**, not `corp\j.smith` | Ran **non-elevated PowerShell** as `corp\j.smith` and audited exact GPO OU links |
| **7** | `TKT-007` (`#467283`) | `HR` mapped drive missing after adding `j.smith` to **`GG-HR`** | Active Kerberos tokens do not update dynamically on group changes | Signed out and back in as `corp\j.smith` to issue a fresh Kerberos token |
| **8** | `TKT-008` (`#660663`) | `Sales` write access denied despite NTFS `(OI)(CI)(M)` Modify | Effective network access is the **most restrictive** of Share (`Read`) vs NTFS (`Modify`) | Upgraded `Sales` SMB Share to **`Change`** via `Grant-SmbShareAccess` |
| **9** | `TKT-011` (`#159759`) | Remote `w32tm /computer:CL01` returned **`0x800706BA` (RPC unavailable)** | Windows Firewall on `CL01` blocks inbound remote RPC by default | Kept firewall locked (least privilege) and ran `w32tm /resync /force` locally on `CL01` (`DC01.corp.local`, `Stratum 2`) |
| **10** | `TKT-012` (`#287758`) | Cleanup output printed two identical `C` rows (`34.59 GB` used / `28.33 GB` free) | `Get-PSDrive C` ran twice (before & after) on a clean lab VM with minimal temp files | Documented honest unchanged figures rather than inventing reclaimed space |
| **11** | `TKT-013` (`#120216`) | Canned Response dropdown appeared empty on phishing ticket | Phase 3 canned responses were scoped strictly to `IT Help Desk`, not `Security & Compliance` | Posted tailored manual containment reply confirming zero interaction and header inspection |

## Key Engineering Takeaways

- **Verify live state, not cached answers:** `nltest /sc_verify:corp.local` caught what cached `Test-ComputerSecureChannel` missed.
- **Check context before trusting output:** Who is running the PowerShell window (`CORP\Administrator` vs. `corp\j.smith`) completely changes `gpresult /r`.
- **Keep security tight during troubleshooting:** Never disable Windows Firewall for a quick `w32tm` check, and never paste temporary passwords into tickets.
- **Honest metrics beat fake polish:** Recording unchanged disk space (`TKT-012`) and `TKT01`'s `.20` IP correction builds real trust with technical reviewers.
