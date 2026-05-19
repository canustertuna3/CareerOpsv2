# Scan Mode — Parallel Multi-Agent Discovery

Discovers new job openings via 5 parallel sector workers running simultaneously, merges results, auto-evaluates every new role, and expands portals.yml when high-scoring companies are found.

---

## Execution model

**Always launch via `./batch/sector-runner.sh`** — this spawns 5 independent `claude -p` workers in parallel, waits for all to complete, merges tracker additions, and prints a ranked summary.

```bash
cd /Users/canustertuna/career-ops
./batch/sector-runner.sh                              # all 5 sectors
./batch/sector-runner.sh --sectors pharma-medtech     # single sector
./batch/sector-runner.sh --dry-run                    # preview plan
./batch/sector-runner.sh --model claude-haiku-4-5-20251001  # budget mode
```

### Alternative: Agent tool (if running inside Claude Code)

To launch from within the main context, spawn all 5 workers in parallel using the Agent tool, then run the merge step after all complete:

```
[In parallel — all 5 at once:]
Agent(subagent_type="general-purpose", run_in_background=True,
  prompt="{_shared.md content}\n\n{batch/sector-prompts/pharma-medtech.md}\n\nDate: {today}. Project: /Users/canustertuna/career-ops")

Agent(subagent_type="general-purpose", run_in_background=True,
  prompt="{_shared.md content}\n\n{batch/sector-prompts/consulting.md}\n\nDate: {today}. Project: /Users/canustertuna/career-ops")

Agent(subagent_type="general-purpose", run_in_background=True,
  prompt="{_shared.md content}\n\n{batch/sector-prompts/health-services-ngos.md}\n\nDate: {today}. Project: /Users/canustertuna/career-ops")

Agent(subagent_type="general-purpose", run_in_background=True,
  prompt="{_shared.md content}\n\n{batch/sector-prompts/inhouse-strategy.md}\n\nDate: {today}. Project: /Users/canustertuna/career-ops")

Agent(subagent_type="general-purpose", run_in_background=True,
  prompt="{_shared.md content}\n\n{batch/sector-prompts/stream-b.md}\n\nDate: {today}. Project: /Users/canustertuna/career-ops")

[After all 5 complete:]
run: node merge-tracker.mjs
print: unified summary (see Output Summary section below)
```

---

## The 5 Workers

| # | Worker file | Scope | Streams |
|---|-------------|-------|---------|
| 1 | `batch/sector-prompts/pharma-medtech.md` | Pharma & Life Sciences + MedTech & Medical Devices | A |
| 2 | `batch/sector-prompts/consulting.md` | All consulting: HEOR boutiques, economic consulting, management consulting (general), healthcare & life sciences consulting | A |
| 3 | `batch/sector-prompts/health-services-ngos.md` | Healthcare services, digital health, NHS, NGOs & international agencies, newly discovered | A |
| 4 | `batch/sector-prompts/inhouse-strategy.md` | In-house strategy & corporate consulting (BizOps, corporate dev, strategy & ops) | A |
| 5 | `batch/sector-prompts/stream-b.md` | All job board discovery queries (portals.yml `search_queries` + 35 fixed discovery queries) | B |

Each worker prompt file contains its full operating instructions (companies, queries, title filter, evaluation pipeline, output format). **Do not modify worker behavior here — edit the individual prompt files.**

---

## Pre-scan setup (each worker does this independently)

Each worker, before scanning:

1. Read `portals.yml` → `title_filter`, `tracked_companies`, `search_queries`
2. Read `data/scan-history.tsv` → build seen-set of already-processed URLs
3. Read `data/applications.md` → build seen-set of already-evaluated company+role pairs
4. Read `modes/_profile.md` and `cv.md` → load profile for evaluation
5. Read `data/deadlines.tsv` → check for URGENT (≤14 days) and UPCOMING (≤30 days) deadlines; include in sector summary

---

## Stream A methodology (Workers 1–4)

**Goal:** Visit every company career page in the worker's sector and surface roles matching the profile.

### Level 1 — WebFetch + careers page

For each company:
1. WebFetch the `careers_url` → extract all job listings (title + URL + posting date)
   - Explicit dates: "Posted YYYY-MM-DD", ISO timestamps in `<time>` elements
   - Relative dates: "2 days ago", "3 weeks ago" → convert to absolute using today's date
   - No date found → `date_unknown`
2. Apply title filter
3. **If WebFetch fails** (404, 403, timeout, blank, no listings): run `scan_query` via WebSearch as fallback. **Never skip the company.**

### Level 2 — ATS API (where applicable)

For companies on known ATS platforms, query the structured API in parallel with Level 1:

| ATS | Endpoint | Date field |
|-----|----------|------------|
| Greenhouse | `https://boards-api.greenhouse.io/v1/boards/{slug}/jobs` | `updated_at` |
| Lever | `https://api.lever.co/v0/postings/{slug}?mode=json` | `createdAt` (ms epoch) |
| Ashby | `POST https://jobs.ashbyhq.com/api/non-user-graphql?op=ApiJobBoardWithTeams` | `publishedDate` |
| Workday | `POST https://{co}.{shard}.myworkdayjobs.com/wday/cxs/{co}/{site}/jobs` | `postedOn` |

ATS API dates are authoritative — prefer them over page-inferred dates.

### Title filter (all workers)

- At least 1 keyword from `positive` must appear in title (case-insensitive)
- 0 keywords from `negative` may appear
- When in doubt, pass through — missing a good role costs more than evaluating a borderline one

Roles failing the title filter → `skipped_title` in scan-history.tsv.

---

## Stream B methodology (Worker 5)

**Goal:** Search job boards using target job titles; surface roles at companies not yet tracked.

Worker 5 runs:
- All `search_queries` from `portals.yml` where `enabled: true`
- 35 fixed discovery queries (defined in `batch/sector-prompts/stream-b.md`)

### Liveness check (Stream B only)

WebSearch results can be stale. For each URL from Stream B, before evaluating:
1. WebFetch the URL
2. Expired signals: "no longer available", "position filled", "job has expired", URL `?error=true`, page <300 chars after nav strip → `skipped_expired`
3. Also extract posting date from page content or search snippet

Stream A results skip liveness check — career pages are inherently live.

### New company discovery (Stream B)

For every company found in Stream B:
- If not in `portals.yml` tracked_companies → tag as `new_company_discovery`
- After evaluations: any `new_company_discovery` role scoring ≥ 3.5 → auto-add company to portals.yml:

```yaml
  - name: {Company Name}
    careers_url: {confirmed URL}
    scan_method: websearch
    scan_query: '"{company name}" "health economics" OR "analytics" OR "market access" OR "strategy" OR "consultant" OR "analyst" London'
    notes: "Auto-added {YYYY-MM-DD}. Discovered via Stream B. Score: {X.X}/5 for '{role title}'."
    enabled: true
```

Add under `# ── Newly Discovered` at end of portals.yml. Validate YAML after each addition.

---

## Dedup (each worker)

Before evaluating any role:
1. **Exact URL** match against seen-set → `skipped_dup`
2. **Normalised company + role title** (lowercase, strip punctuation) match against seen-set → `skipped_dup`

---

## Staleness classification (Worker 5 / Stream B)

Compute `days_posted = today − posting_date`:

| Age | Label | Treatment |
|-----|-------|-----------|
| 0–30 days | **Fresh** | Normal evaluation flow |
| 31+ days | **Stale** | Evaluate normally; display in STALE section |
| Unknown | **Fresh** | Never penalise for unknown date |

Never skip a stale role — evaluate it and flag in output.

---

## Evaluation pipeline (all workers)

For every net-new role passing title filter, liveness, and dedup:

1. WebFetch the full JD (fallback: WebSearch for cached copy)
2. **Visa hard filter:** if JD explicitly states "no sponsorship" / "no visa support" / "must have right to work without restriction" → `SKIP`; log to scan-history; stop
3. Run full evaluation (Blocks A–G) per `modes/oferta.md` + `modes/_profile.md`
4. Write report to `reports/{###}-{company-slug}-{YYYY-MM-DD}.md`
5. Write TSV to `batch/tracker-additions/{###}-{company-slug}.tsv`
6. Append to `data/scan-history.tsv`

**Report number** = max existing file number in `reports/` + 1 (read at start of each evaluation to avoid collisions between workers).

**Score thresholds:**
- ≥ 4.0 → `Evaluated` — flag as **PRIORITY**
- 3.5–3.9 → `Evaluated` — flag as **APPLY**
- 3.0–3.4 → `Evaluated` — flag as **CONSIDER**
- < 3.0 → `Evaluated` — in tracker; user decides
- Hard blocker → `SKIP`

**Do not skip any net-new role.** The user reviews scores; the worker evaluates everything ≥ 0.0.

---

## Merge step (after all 5 workers complete)

```bash
node merge-tracker.mjs
```

Merges all TSV files in `batch/tracker-additions/` into `data/applications.md`.

Then optionally:
```bash
node verify-pipeline.mjs
```

---

## Deadlines check

Read `data/deadlines.tsv`. Compute `days_remaining = deadline_date − today`:
- **URGENT**: ≤14 days
- **UPCOMING**: ≤30 days
- **30-day prep trigger**: if entry is newly ≤30 days and notes don't contain "Prep flagged", add "Prep flagged {date}" to notes and alert

Always print the deadlines block first in the output summary.

---

## Output Summary

After merge, print:

```
{Deadlines block — always first}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
DEADLINES CHECK — {YYYY-MM-DD}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🚨 URGENT  {N} deadline(s) ≤14 days
  {company}  {role}  │  {N} days  │  {url}
⚠️  UPCOMING  {N} deadline(s) ≤30 days
  {company}  {role}  │  {N} days
📅 NEXT 90 DAYS
  {company}  {role}  │  ≈{N} days
[All clear — no deadlines within 30 days] if none
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

═══════════════════════════════════════════════════════
Parallel Scan — {YYYY-MM-DD}
═══════════════════════════════════════════════════════

WORKER SUMMARY
  Worker 1 (Pharma + MedTech):      {N} evaluated, {N} skipped
  Worker 2 (Consulting & Advisory): {N} evaluated, {N} skipped
  Worker 3 (Health Services + NGOs): {N} evaluated, {N} skipped
  Worker 4 (In-house Strategy):     {N} evaluated, {N} skipped
  Worker 5 (Stream B):              {N} evaluated, {N} skipped  ({N} expired, {N} new companies)

TOTAL
  Net-new roles evaluated: {N}
  Duplicates skipped: {N}
  Hard-blocker SKIPs: {N}
  New companies auto-added to portals.yml: {N}

═══════════════════════════════════════════════════════
RESULTS — ranked by score
═══════════════════════════════════════════════════════

🔴 PRIORITY (4.0+)
  {score}/5  {Company}  |  {Role Title}  |  Report #{###}

🟡 APPLY (3.5–3.9)
  {score}/5  {Company}  |  {Role Title}  |  Report #{###}

🟢 CONSIDER (3.0–3.4)
  {score}/5  {Company}  |  {Role Title}  |  Report #{###}

⚪ LOW FIT (<3.0)
  {score}/5  {Company}  |  {Role Title}  |  Report #{###}

🕐 STALE (posted >30 days — verify still open before applying)
  {score}/5  {Company}  |  {Role Title}  |  Report #{###}  |  Posted {N} days ago
[Omit this section if no stale roles]

NEW COMPANIES AUTO-ADDED TO portals.yml
  + {Company} (score: {X.X}/5, role: {title})

═══════════════════════════════════════════════════════
Next: review PRIORITY roles and run /career-ops apply when ready.
═══════════════════════════════════════════════════════
```

---

## Scan History Format

`data/scan-history.tsv` — 7 tab-separated columns:

```
url	first_seen	portal	title	company	status	posted_date
```

`posted_date` is `YYYY-MM-DD` when known, else `unknown`.

Valid status values: `added`, `skipped_title`, `skipped_dup`, `skipped_expired`, `skipped_visa`, `skipped_closed`

---

## Error Handling

| Error | Action |
|-------|--------|
| careers_url → 404 | WebFetch detects redirect/404 → WebSearch fallback; flag URL in summary |
| 403 / bot block | WebSearch fallback; log `playwright_fallback` in summary |
| WebSearch fallback also returns nothing | Mark company `skipped_expired`; note in summary |
| JD content unreadable | Try WebSearch for cached copy; if still unavailable, score conservatively and note in report |
| portals.yml write fails (new company) | Log intended entry to summary for manual paste |
| YAML invalid after auto-add | Revert addition; log raw YAML in summary |
| Report number collision (two workers pick same number) | Worker that writes second gets next available number — always read `reports/` fresh before writing |

---

## Maintenance Notes

- Worker prompt files live in `batch/sector-prompts/` — edit them to adjust company lists, queries, or framing
- To add a new sector: create a new prompt file, add the sector name to `ALL_SECTORS` in `sector-runner.sh`
- Disable noisy queries with `enabled: false` in `portals.yml`
- After Stream B surfaces a new company 2+ times across separate scans, promote from auto-discovered to a curated entry with a specific `scan_query`
- Fixed discovery queries are in `batch/sector-prompts/stream-b.md` — update them there as target roles evolve
