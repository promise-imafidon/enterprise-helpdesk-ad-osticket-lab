# TKT-013 — Payroll Phishing Escalation (`#120216`)

**John Smith** (`j.smith@corp.local`) reported an urgent email pretending to be **IT Payroll**, asking him to click a link and re-enter his domain password within 1 hour. Closed in **10 minutes** (`1:28 AM` → `1:38 AM`) by **`IT Admin`** under `Security & Compliance` (`Emergency` / `P1 - Critical`, `4h` SLA — `12/27/26 1:38 AM`).

## What Happened & How I Fixed It
1. **Checked exposure first:** John confirmed **no link clicked and no password entered**, so I didn't need to lock out his account or pull his PC off the network unnecessarily.
2. **Kept the evidence intact:** Told him **not** to click, forward, or delete the email so full headers stay untouched for Security review.
3. **Escalated properly:** The `Security / Phishing Incident` topic routed straight into **`Security & Compliance`**—invisible to standard Tier-1 agents.
4. **Manual reply:** Since the Phase 3 canned responses are scoped to `IT Help Desk` only, I posted an internal note (`Phishing Triage & Containment (P1 Escalation)`) and wrote a tailored containment reply before closing `#120216`.

## Why It Matters
Fast triage separates a harmless report from an active compromise, keeps forensic headers clean, and isolates security tickets away from routine queues.

## Proof Screenshot

<p align="center">
  <img src="../assets/screenshots/tickets/TKT-013/01-phishing-p1-escalation.png" alt="Closed P1 Payroll Phishing ticket #120216" width="85%">
  <br>
  <em>Figure 22: Closed P1 Payroll Phishing ticket #120216 inside Security &amp; Compliance showing 10-minute triage and containment reply.</em>
</p>
<br>