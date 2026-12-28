# 04 — Lessons Learned (Real Bugs & Fixes)

Not everything worked on the first try. Here are the real snags I hit while building and testing `TKT-001` through `TKT-014`, what caused each one, and how I fixed it.

| Ticket | What Went Wrong | Why | How I Fixed It |
| :--- | :--- | :--- | :--- |
| **`TKT-002`** | Thank-You Page didn't show the new Ticket ID | osTicket leaves `%{ticket.number}` out of the default template | Noted the fix under **Admin Panel → Manage → Pages → Thank-You Page** |
| **`TKT-003`** | `This action requires a lock. Please try again!` | Edit lock timed out on an idle browser tab | Hit **`F5`** to refresh and grab a fresh lock |
| **`TKT-004`** | `IT Infrastructure` ticket was invisible to both `t1.agent` and `ostadmin` | `t1.agent` was locked to `IT Help Desk`, and `ostadmin` didn't have Extended Access yet | Added `All Access` for `IT Infrastructure` & `Security & Compliance` on `ostadmin` *(remember to click **Add** + **Save Changes**)* |
| **`TKT-005`** | `Remove-NetIPAddress` threw `ObjectNotFound` | Turning off DHCP already cleared the dynamic lease | Ignored safely—`New-NetIPAddress` still applied cleanly |
| **`TKT-006`** | `Test-ComputerSecureChannel` returned **`True`** even after resetting `CL01` | Cached session state gave a false positive | Checked live with **`nltest /sc_verify:corp.local`** (caught **`0x56`**), then fixed zero-reboot with `Test-ComputerSecureChannel -Repair` → **`0x0`** |
| **`TKT-007`** | `gpresult /r` showed `User Settings: N/A` | *"Run as Administrator"* ran as **`CORP\Administrator`**, not `corp\j.smith` | Ran **non-elevated PowerShell** as `corp\j.smith` and fixed the missing `OU=Departments` link |
| **`TKT-007`** | `HR` mapped drive didn't appear after adding `GG-HR` | Kerberos tokens don't refresh live on group changes | Signed out and back in as `corp\j.smith` for a fresh token |
| **`TKT-008`** | `Sales` blocked writes even though NTFS was `Modify` | Windows uses the **tighter** of Share (`Read`) vs. NTFS (`Modify`) | Upgraded `Sales` SMB Share to **`Change`** via `Grant-SmbShareAccess` |
| **`TKT-011`** | Remote `w32tm /computer:CL01` failed with **`0x800706BA`** | Windows Firewall blocks inbound remote RPC by default | Kept the firewall locked and ran `w32tm /resync /force` locally on `CL01` (`Stratum 2`) |
| **`TKT-012`** | Disk cleanup printed two identical `C` rows (`34.59 GB` / `28.33 GB`) | Clean lab VM had almost no temp files to remove | Logged the real unchanged numbers instead of inventing freed GB |
| **`TKT-013`** | Canned response dropdown was empty | Phase 3 templates are scoped to `IT Help Desk` only | Posted a tailored manual `Security & Compliance` containment reply |

## What Stuck With Me

- **Trust live checks, not cached ones** (`nltest` caught what `Test-ComputerSecureChannel` missed).
- **Check *who* is running your terminal** before trusting `gpresult /r`.
- **Don't weaken security for convenience**—keep the firewall locked and keep passwords out of tickets.
- **Honest numbers beat fake polish** (log unchanged disk space and fix `.101` → `.20` diagrams instead of hiding them).