# Mode: deadlines — Application Deadline Tracker

Tracks application deadlines, surfaces URGENT/UPCOMING flags in the morning scan report, triggers interview prep at the 30-day mark, and sends a weekly Monday digest. The canonical source of truth is `data/deadlines.tsv`.

---

## Trigger detection

| Invocation | Action |
|---|---|
| `/career-ops deadlines` | Show full dashboard + cross-reference tracker |
| `/career-ops deadlines add {company} {role} {date}` | Add a new deadline |
| `/career-ops deadlines update {company} {status}` | Update status of an existing entry |
| `/career-ops deadlines check` | Compact output only — used by scan mode and weekly digest |
| `/career-ops deadlines setup` | Set up weekly Monday digest via CronCreate |
| `/career-ops deadlines lookup {company}` | Check if a company has a known deadline (for integration with tracker additions) |

---

## TSV format

File: `data/deadlines.tsv`

7 tab-separated columns:

```
company	role	deadline_date	days_remaining	status	notes	url
```

| Column | Format | Description |
|---|---|---|
| `company` | string | Company short name |
| `role` | string | Role or programme name |
| `deadline_date` | YYYY-MM-DD or YYYY-MM (if TBC) | Application deadline |
| `days_remaining` | integer | **Always recompute from deadline_date − today on read. Update in TSV after each check.** |
| `status` | canonical | See statuses below |
| `notes` | string | TBC flag, prep-triggered date, confirmation source, application date |
| `url` | URL or `-` | Direct link to application or careers page |

### Canonical statuses

| Status | Meaning |
|---|---|
| `open` | Deadline confirmed, not yet applied |
| `watch` | Deadline approximate (TBC) — monitor for official announcement |
| `prep` | 30-day prep trigger fired; interview prep pack generated |
| `applied` | Application submitted |
| `closed` | Deadline passed without applying |
| `withdrawn` | Role removed from consideration |

**NEVER delete rows from deadlines.tsv.** Set status to `closed` or `withdrawn` instead. History is valuable.

---

## Computing days_remaining

Always compute dynamically. Do not trust the stored value — it was correct at last check but goes stale.

```
days_remaining = (deadline_date) − (today's date)
```

If `deadline_date` is year-month only (e.g., `2026-09`), treat as the last day of that month for countdown purposes. Show `≈` prefix in output to signal approximate date.

After recomputing, update the `days_remaining` column in the TSV file so it stays readable.

---

## Default mode — full dashboard

Read `data/deadlines.tsv` and `data/applications.md`. Compute days_remaining for all entries. Cross-reference tracker.

### Dashboard output

```
╔═══════════════════════════════════════════════════════╗
║  APPLICATION DEADLINES                                ║
║  {YYYY-MM-DD} | Tracked: {N} | Open: {N} | Applied: {N} ║
╚═══════════════════════════════════════════════════════╝

🚨 URGENT — apply immediately (≤14 days)
  {company}  {role}  │  {deadline_date}  │  {N} days  │  {status}
  → {notes}
  → {url}
  [No urgent deadlines] if empty

⚠️  UPCOMING — action required (15–30 days)
  {company}  {role}  │  {deadline_date}  │  {N} days  │  {status}
  → Interview prep: run /career-ops interview {company}
  [No upcoming deadlines] if empty

📅 ON THE RADAR (31–90 days)
  {company}  {role}  │  {deadline_date}  │  {N} days  │  {status}

📆 LATER (91+ days)
  {company}  {role}  │  ≈{deadline_date}  │  ≈{N} days  │  {status}

✅ APPLIED
  {company}  {role}  │  Applied: {notes}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TRACKER CROSS-REFERENCE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{For each open deadline, check if company+role already in applications.md:}
  ✓ {company} — already in tracker (status: {status}, report: #{num})
  ! {company} — in deadlines but NOT yet evaluated — consider /career-ops {url}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
NEXT ACTIONS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  [1] {Highest-urgency action, e.g., "Apply to McKinsey BA by 2026-07-01 — 44 days"}
  [2] {Second action}
  [3] {Third action}
```

---

## Check mode — compact block

Used by `scan` mode and weekly digest. Output only the urgency blocks — no headers, no next-actions panel.

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
DEADLINES CHECK — {YYYY-MM-DD}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🚨 URGENT  {N} deadline(s) ≤14 days
  {company}  {role}  │  {N} days  │  {url}

⚠️  UPCOMING  {N} deadline(s) ≤30 days
  {company}  {role}  │  {N} days

📅 NEXT 90 DAYS
  {company}  {role}  │  ≈{N} days
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Print `[All clear — no deadlines within 30 days]` if nothing urgent or upcoming.

---

## Add mode

When user runs `/career-ops deadlines add {company} {role} {date}`:

1. Parse the date — accept YYYY-MM-DD, "July 1", "1 July 2026", "September 2026"
2. Convert to YYYY-MM-DD (or YYYY-MM for month-only)
3. Compute days_remaining
4. Ask: "Is this date confirmed or approximate?" → set status `open` or `watch`
5. Ask: "Do you have the direct application URL?" → set url or `-`
6. Append row to `data/deadlines.tsv`
7. Confirm: "✅ Added: {company} — {role} | {date} | {days} days"

If the company already exists in deadlines.tsv: "A deadline for {company} already exists ({existing_date}). Update it? [yes/no]"

---

## Update mode

When user runs `/career-ops deadlines update {company} {status}` or says "{company} — I applied":

1. Find the row (case-insensitive partial match on company)
2. Update status
3. If status → `applied`: update notes with "Applied {today}"
4. If status → `closed`: update notes with "Closed {today} — {reason if given}"
5. Confirm the change

---

## Lookup mode — tracker integration

When a new evaluation is completed (via auto-pipeline, oferta, or batch), the evaluation report should surface any known deadline. Implement by running:

```
/career-ops deadlines lookup {company}
```

Output (inline, appended to evaluation report footer):
```
📅 DEADLINE FLAG: {company} has a known application deadline — {deadline_date} ({N} days). Status: {status}.
Run /career-ops deadlines update {company} applied when submitted.
```

If no match in deadlines.tsv: silent — no output.

**Note for integration:** Add this lookup call to the end of `modes/oferta.md` Block G and `modes/_shared.md` auto-pipeline final step. Until that integration is added, run `/career-ops deadlines lookup {company}` manually after evaluating a role.

---

## 30-day interview prep trigger

During every `check` run:

For each entry where:
- `days_remaining ≤ 30`
- `status` is `open` or `watch`
- Notes do NOT already contain "Prep flagged"

Take these actions:
1. Output in the check block:
   ```
   🎯 PREP TRIGGER: {company} — {role} is {N} days away.
      Run now: /career-ops interview {company} {role}
   ```
2. Update the notes column in deadlines.tsv: append ` | Prep flagged {today}`
3. Update status: `open` → `prep`

Do NOT trigger for roles already in status `prep`, `applied`, `closed`, or `withdrawn`.

---

## Weekly Monday digest

### Setting up — `/career-ops deadlines setup`

When the user runs this sub-command:

1. Confirm: "I'll set up a weekly deadlines digest every Monday at 08:00. This uses CronCreate."
2. Run CronCreate with:
   - Schedule: `0 8 * * 1` (every Monday at 08:00)
   - Prompt: `/career-ops deadlines check`
   - Description: "Weekly deadlines digest"
3. Confirm: "✅ Weekly digest scheduled. Every Monday at 08:00 you'll see the full deadlines countdown."
4. If CronCreate is not available: "CronCreate is not available in this session. To get weekly reminders, add this to your system cron: `0 8 * * 1 cd ~/career-ops && echo '/career-ops deadlines check' >> data/pipeline.md`"

### Weekly digest output format

Same as check mode but with a weekly summary header:

```
╔═══════════════════════════════════════════════════════╗
║  WEEKLY DEADLINES DIGEST — Monday {YYYY-MM-DD}        ║
╚═══════════════════════════════════════════════════════╝

{Compact check block output}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
THIS WEEK'S PRIORITY ACTION
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  {Single most important application action for this week}
  {e.g., "Draft McKinsey cover letter — 44 days to go"}
```

---

## Scan mode integration

`modes/scan.md` reads `data/deadlines.tsv` in its setup step and prepends the compact check block to the scan output. See scan.md for the integration point.

After each scan, update `days_remaining` for all entries in deadlines.tsv.

---

## Rules

- **Always recompute days_remaining from deadline_date − today.** Never trust the stored value.
- **NEVER delete rows.** Status to `closed` or `withdrawn` only.
- **Flag approximate dates clearly** with `≈` prefix and `watch` status.
- **Do not auto-apply** to any role on the user's behalf. This tracker is for awareness only.
- **30-day prep trigger fires once per deadline.** Check notes for "Prep flagged" before re-triggering.
- If a deadline passes and status is still `open` or `watch`: auto-update to `closed` and note "Auto-closed — deadline passed {date}".
