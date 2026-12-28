# TKT-006 — Broken Domain Trust (`#608769`)

**John Smith** (`j.smith@corp.local`) hit a broken trust relationship on `CL01` after its computer account was reset on `DC01`. Resolved by **`IT Admin`** under `IT Infrastructure` (`P1 - Critical`, `4h` SLA — `12/25/26 11:10 PM`).

## What Happened & How I Fixed It
`Test-ComputerSecureChannel` returned a **cached false-positive `True`** at first, so I verified live with **`nltest /sc_verify:corp.local`** after restarting `Netlogon`. That caught the real failure: **`0x56 ERROR_INVALID_PASSWORD`**.

Instead of unjoining and rejoining the domain (two reboots), I repaired the machine password in place against `DC01.corp.local` and re-checked:

```powershell
Test-ComputerSecureChannel -Repair -Server DC01.corp.local -Credential (Get-Credential -UserName "corp\Administrator") -Verbose; nltest /sc_verify:corp.local
```

`nltest` came back **`0x0 NERR_Success`** in seconds—zero reboots, and `CL01` stayed inside its `Workstations` OU.

## Why It Matters
Checking live status avoids false positives, and in-place repair saves employee downtime without risking lost OU placement or GPOs.

## Proof Screenshots

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-006/01-domain-trust-broken.png" alt="Live nltest returning 0x56 ERROR_INVALID_PASSWORD" width="85%">
  <br>
  <em>Figure 14: Live nltest /sc_verify:corp.local returning 0x56 ERROR_INVALID_PASSWORD (TKT-006).</em>
</p>
<br>

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-006/02-domain-trust-repaired.png" alt="Zero-reboot domain trust repair returning 0x0 NERR_Success" width="85%">
  <br>
  <em>Figure 15: Zero-reboot repair verified via nltest returning 0x0 NERR_Success (TKT-006).</em>
</p>
<br>