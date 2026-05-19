# Mode: weekly — Weekly Job Search Report

Generates a full weekly job search summary every Sunday at 18:00. Covers pipeline health, top opportunities, outreach, and next-week priorities. Saves to `reports/weekly-{date}.md` and prints immediately to terminal.

---

## Trigger detection

| Invocation | Action |
|---|---|
| `/career-ops weekly` | Generate report for the current week (last 7 days ending today) |
| `/career-ops weekly setup` | Wire up the Sunday 18:00 cron job via CronCreate |
| Cron-fired (Sunday 18:00) | Same as manual invocation — generate and save |

**"This week" definition:** The 7 calendar days ending today (inclusive). If today is Sunday, that means Mon–Sun. Applied mid-week: last 7 days ending today.

---

## Data sources — read all before computing

| File | What to extract |
|---|---|
| `data/applications.md` | All tracker rows — status, score, date, company, role, notes |
| `data/outreach-tracker.tsv` | Outreach pipeline — status, dates, response flags |
| `data/deadlines.tsv` | Upcoming deadlines — days_remaining, status |
| `data/scan-history.tsv` | Roles found this week — `first_seen` within last 7 days |
| `reports/weekly-*.md` | Most recent previous report — for comparison metrics (↑↓→) |
| `modes/_profile.md` | Profile context for priority framing |

**Determine "this week" window:** today − 6 days through today (inclusive). Any row/file with a date in this range is "this week."

---

## Section 1 — Pipeline Summary

Read `data/applications.md`. Compute each metric.

### Metrics to compute

**Total in tracker:** Count all rows (excluding header). Exclude rows with status `SKIP`.

**Applied this week:** Count rows where `date` is within this week AND `status` ∈ {Applied, Interview, Offer, Responded, Rejected}. Note: the tracker date column records evaluation date; "applied this week" is a proxy — rows evaluated and marked Applied in the same 7-day window.

**Interviews scheduled:** Count rows with `status = Interview`. Note which are upcoming vs. already happened (cross-reference any date in the Notes field if present).

**Offers received:** Count rows with `status = Offer`. Flag if any offer has been sitting without response for 5+ days.

**Rejections this week:** Count rows where status changed to `Rejected` this week. Detect: rows with `Rejected` status AND date within this week (the tracker records the evaluation date, which is close to the application date for recent entries — flag as approximate).

**Response rate:**
```
response_rate = (Responded + Interview + Offer + Rejected) / (Applied + Interview + Offer + Responded + Rejected) × 100
```
Round to 1 decimal. If denominator is 0: "N/A — no applications yet."

**Response rate by sector:** Infer sector from Notes column (look for "HEOR", "consulting", "policy", "data", "pharma", "market access"). Compute response rate per sector. Only show sectors with ≥ 3 applications; otherwise note "insufficient data."

**Comparison to last week:** Find the most recent `reports/weekly-*.md`. Extract the same metrics from it (look for "Applied this week:", "Response rate:" etc. in the saved report). Show delta: `↑ +2`, `↓ -1`, `→ 0`.

### Output block

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PIPELINE SUMMARY  |  Week ending {YYYY-MM-DD}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Total in tracker          {N}  (vs {N_prev} last week ↑↓→)
  Applied this week         {N}  (vs {N_prev} ↑↓→)
  Interviews scheduled      {N}
  Offers received           {N}
  Rejections this week      {N}  (vs {N_prev} ↑↓→)

  Response rate             {X.X}%  (vs {X_prev}% last week ↑↓→)
  By sector:
    HEOR/HTA:               {X.X}%  ({N} applications)
    Consulting:             {X.X}%  ({N} applications)
    Policy/Think tank:      {X.X}%  ({N} applications)
    Pharma/Market access:   {X.X}%  ({N} applications)
    [Other sectors with ≥3 applications]
```

---

## Section 2 — Top Opportunities

Three sub-lists. Pull from `data/applications.md` and `data/deadlines.tsv`.

**High-score roles not yet applied:**
- Rows with `score ≥ 4.0` AND `status = Evaluated`
- Sort by score descending
- Show: score, company, role, date evaluated, report link, notes summary

**Upcoming deadlines (next 30 days):**
- Read `data/deadlines.tsv` → entries where `days_remaining ≤ 30` AND `status ∈ {open, watch, prep}`
- Sort by days_remaining ascending
- Cross-reference with applications.md: if company already has an Applied/Evaluated row, note it

**Follow-ups due this week:**
- From `data/outreach-tracker.tsv`: rows where `response_status = sent` AND `followup_date ≤ today`
- Also: any applications.md rows with `status = Applied` AND date is 14+ days ago (no response — consider following up)

### Output block

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
TOP OPPORTUNITIES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔴 HIGH-SCORE ROLES — NOT YET APPLIED
  {score}/5  {Company}  |  {Role}  |  Report #{num}  |  {notes snippet}
  → /career-ops coverletter {company}  then  /career-ops quality {company}

⏰ DEADLINES IN NEXT 30 DAYS
  {N} days  {Company}  |  {Role}  |  {deadline_date}  |  status: {status}
  [Cross-ref: "already in tracker as Evaluated — run /career-ops coverletter" OR "not yet evaluated — run /career-ops {url}"]

📬 FOLLOW-UPS DUE THIS WEEK
  {Company}  |  {Role/Contact}  |  Sent {N} days ago  |  {type: application or outreach}
  → /career-ops followup  (for application follow-ups)
  → /career-ops outreach followup  (for cold outreach follow-ups)
```

---

## Section 3 — Outreach Summary

Read `data/outreach-tracker.tsv`. Filter to "this week" events.

**Sent this week:** Rows where `message_sent_date` is within this week.
**Responses received:** Rows where `response_status ∈ {responded_positive, responded_negative, meeting_booked}` AND `followup_date` (used as proxy for response date) is within this week.
**Meetings booked:** Rows with `response_status = meeting_booked`.

Response rate for outreach: responses / sent × 100 (only meaningful with ≥3 messages; otherwise note "insufficient data").

### Output block

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
OUTREACH SUMMARY
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Messages sent this week   {N}
  Responses received        {N}  ({X.X}% response rate)
  Meetings / calls booked   {N}

  Active pipeline:          {N} pending  |  {N} sent  |  {N} followed up

  This week's positive responses:
    {company}  →  {contact_name}  |  {notes}
  [None if empty]
```

---

## Section 4 — Next Week Priorities

Synthesise all three sections above into a ranked action list. Rank by:

1. **URGENT deadlines** (≤14 days in deadlines.tsv) — top priority, specific action required
2. **Scheduled interviews** (status = Interview in tracker) — prep is time-critical
3. **Follow-ups overdue** (sent 14+ days ago, no response) — time-sensitive social dynamic
4. **High-score roles not applied** (4.0+ Evaluated) — value leakage if not acted on
5. **Outreach targets** (suggested by outreach mode) — pipeline building
6. **Upcoming deadlines** (15–30 days) — planning horizon

Max 7 items. Each item is a specific, actionable sentence — not a category label.

### Output block

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
NEXT WEEK PRIORITIES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  [1] 🚨 {Specific action — e.g., "Submit McKinsey BA application by 2026-07-01 — 44 days. Run /career-ops coverletter McKinsey to generate CL first."}
  [2] 🎯 {Specific action — e.g., "Prep for Costello Medical interview — run /career-ops interview 'Costello Medical'"}
  [3] 📬 {Specific action — e.g., "Follow up with {contact} at {company} — sent 14 days ago, no response"}
  [4] 📝 {Specific action — e.g., "Apply to Analysis Group HEOR Analyst (4.2/5, Report #004) — still open"}
  [5] 🤝 {Specific action — e.g., "Cold outreach to FIECON — run /career-ops outreach FIECON"}
  [6] 📅 {Specific action — e.g., "Confirm BCG Associate deadline — currently listed as TBC September 2026"}
  [7] 🛠️ {Specific action — e.g., "Publish R analysis to GitHub this weekend — closes standalone modelling gap"}
```

---

## Full report format

Assemble all 4 sections. Print to terminal first, then save.

```markdown
# Weekly Job Search Report — {YYYY-MM-DD}

**Week ending:** {YYYY-MM-DD}
**Generated:** {YYYY-MM-DD HH:MM}
**Comparison baseline:** {previous weekly report date or "first report"}

---

{Section 1 — Pipeline Summary}

{Section 2 — Top Opportunities}

{Section 3 — Outreach Summary}

{Section 4 — Next Week Priorities}

---
*Generated by /career-ops weekly. Data sources: applications.md, outreach-tracker.tsv, deadlines.tsv, scan-history.tsv.*
```

---

## Save

Save to: `reports/weekly-{YYYY-MM-DD}.md`

Where `{YYYY-MM-DD}` is today's date (the Sunday the report is generated, or the date of manual invocation).

After saving:
```
✅ Weekly report saved → reports/weekly-{YYYY-MM-DD}.md
```

Do not add to `data/applications.md` — this is a meta-report, not a role evaluation.

---

## Setup — `/career-ops weekly setup`

When the user runs this sub-command:

1. Confirm: "I'll schedule the weekly report for every Sunday at 18:00 using CronCreate."
2. Run CronCreate with:
   - **Schedule:** `0 18 * * 0` (every Sunday at 18:00)
   - **Prompt:** `/career-ops weekly`
   - **Description:** "Weekly job search report — Sunday 18:00"
3. Confirm: "✅ Weekly report scheduled for every Sunday at 18:00. First report: {next Sunday date}."
4. If CronCreate not available in this session: "Add this to your system cron to get weekly reports: `0 18 * * 0 cd ~/career-ops && echo 'weekly report due' >> data/pipeline.md`"

---

## Edge cases

**First-ever report (no previous weekly report):** Skip comparison metrics entirely. Print: "First weekly report — no baseline yet. Next week will show deltas."

**No applications this week:** Print Section 1 with all zeros. Section 4 priorities default to: outreach targets, deadline monitoring, scan.

**Tracker is empty:** Print a one-line prompt: "No applications yet. Start with `/career-ops scan` or paste a JD directly."

---

## Rules

- **NEVER fabricate metrics.** All numbers come from reading the actual source files.
- **Show the working** for response rate if it looks surprising (e.g., denominator is small).
- **Print first, then save.** The user should see the report immediately in terminal.
- **Comparison deltas use ↑ / ↓ / →** for visual clarity. Do not use words ("increased", "decreased").
- **Each priority in Section 5 must name a specific company, role, or action** — not a category ("apply to more roles" is not an action).
- If run on a non-Sunday: generate the report as normal but note: "Note: Weekly reports are typically generated on Sundays. This is a mid-week snapshot."
