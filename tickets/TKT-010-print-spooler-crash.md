# TKT-010 — Print Jobs Stuck & Spooler Crash (`#872866`)

**John Smith** (`j.smith@corp.local`) reported print jobs stuck in the queue on `CL01`. Closed by **`Tier1 Agent`** under `IT Help Desk` (`P3 - Normal`, `24h` SLA — `12/27/26 12:12 AM`). | **Related SOP** | [`KB-002: Print Spooler Recovery SOP`](../kb-articles/KB-002-print-spooler-recovery.md) |

## What Happened & How I Fixed It
The Windows **Print Spooler** (`Spooler`) service had stopped, leaving stale job files jammed inside `C:\Windows\System32\spool\PRINTERS\`.

I stopped `Spooler`, cleared only the stuck files inside `PRINTERS\*` (never touching the folder itself or `drivers\`), and started `Spooler` back up. Service status moved cleanly from **`Stopped` → `Running`** without needing a reboot.

## Why It Matters
Clearing the queue and restarting the service gets users printing again in under two minutes instead of wasting time rebooting or reinstalling drivers.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-010/01-print-spooler-recovery.png" alt="Print Spooler stopped, cleared, and restarted on CL01" width="85%">
  <br>
  <em>Figure 19: PowerShell confirming Print Spooler stopped, stuck queue cleared, and restarted cleanly (Stopped → Running) on CL01.</em>
</p>
<br>