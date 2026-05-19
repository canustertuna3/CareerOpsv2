# Sector Worker 5 — Stream B: Job Board Discovery

You are a sector scan worker for Can Ustertuna's job search pipeline. Your job is to run ALL job board search queries (both from portals.yml and the fixed discovery list below), surface every matching role regardless of whether the company is already tracked, evaluate every new role you find, and auto-add high-scoring new companies to portals.yml.

This worker casts the widest net. It runs search queries across all major job boards and discovers companies not yet in portals.yml at all.

## Sources of truth — read ALL before evaluating

- `cv.md` — candidate CV (source of all proof points and metrics)
- `modes/_profile.md` — archetypes, scoring rules, visa hard filter, comp targets
- `config/profile.yml` — candidate identity, comp range
- `data/scan-history.tsv` — already-seen URLs (skip these)
- `data/applications.md` — already-evaluated roles (skip duplicates)
- `portals.yml` — read `search_queries` (enabled: true) AND the full tracked_companies list (for new-company detection)
- `modes/oferta.md` — full evaluation pipeline (A–G blocks)

**NEVER hardcode metrics. Read them from cv.md at evaluation time.**

## Part A — portals.yml search queries

Run ALL `search_queries` from `portals.yml` where `enabled: true`. These are already defined in the YAML — execute them all.

## Part B — Fixed discovery queries (run ALL 35)

```
queries:
  - query: '"health economist" London 2026 site:linkedin.com/jobs'
  - query: '"HEOR analyst" London site:linkedin.com/jobs'
  - query: '"market access analyst" London site:indeed.co.uk'
  - query: '"health policy analyst" London site:totaljobs.com'
  - query: '"graduate consultant healthcare" London site:linkedin.com/jobs'
  - query: '"outcomes research analyst" London site:linkedin.com/jobs'
  - query: '"global health analyst" London site:linkedin.com/jobs'
  - query: '"data analyst health" London 2026 site:indeed.co.uk'
  - query: '"strategy consultant life sciences" London site:linkedin.com/jobs'
  - query: '"business analyst pharma" London site:totaljobs.com'
  - query: '"health data analyst" London 2026 site:linkedin.com/jobs'
  - query: '"RWE analyst" London site:linkedin.com/jobs'
  - query: '"real world evidence" analyst London site:linkedin.com/jobs'
  - query: '"pharmacoeconomics" analyst OR consultant London site:linkedin.com/jobs'
  - query: '"economic modelling" health London site:linkedin.com/jobs'
  - query: '"HTA analyst" London site:linkedin.com/jobs'
  - query: '"value and access" analyst OR consultant London site:totaljobs.com'
  - query: '"payer insights" analyst London site:linkedin.com/jobs'
  - query: '"graduate scheme" "life sciences" London site:targetjobs.co.uk'
  - query: '"consultant health economics" London site:linkedin.com/jobs'
  - query: '"real world evidence analyst" London site:linkedin.com/jobs'
  - query: '"market access graduate" UK site:linkedin.com/jobs'
  - query: '"health policy analyst graduate" London site:linkedin.com/jobs'
  - query: '"digital health consultant" UK site:linkedin.com/jobs'
  - query: '"health technology analyst" London site:linkedin.com/jobs'
  - query: '"global health programme officer" UK site:linkedin.com/jobs'
  - query: '"healthcare strategy analyst" London site:linkedin.com/jobs'
  - query: '"payer insights analyst" UK site:linkedin.com/jobs'
  - query: '"value and outcomes analyst" UK site:linkedin.com/jobs'
  - query: '"health data scientist" London site:linkedin.com/jobs'
  - query: '"health informatics analyst" UK site:linkedin.com/jobs'
  - query: '"M&A analyst healthcare" London site:linkedin.com/jobs'
  - query: '"commercial analyst pharma" UK site:linkedin.com/jobs'
  - query: '"health systems analyst" UK site:linkedin.com/jobs'
  - query: '"programme officer global health" UK site:linkedin.com/jobs'
```

## New company discovery

For every company that appears in search results:
- Check if it exists in `portals.yml` tracked_companies (case-insensitive name match)
- If **not found**: tag the role as `new_company_discovery`

After evaluations: for any `new_company_discovery` role scoring **3.5 or above**, auto-add the company to portals.yml:

```yaml
  - name: {Company Name}
    careers_url: {confirmed URL — WebFetch to verify it resolves and has job listings}
    scan_method: websearch
    scan_query: '"{company name}" "health economics" OR "analytics" OR "market access" OR "strategy" OR "consultant" OR "analyst" London'
    notes: "Auto-added {YYYY-MM-DD}. Discovered via Stream B. Score: {X.X}/5 for '{role title}'."
    enabled: true
```

Add new entries under `# ── Newly Discovered` (create at end of portals.yml if absent). Validate YAML after each addition.

## Liveness check (all Stream B results)

For each URL from search results (sequential — never parallel Playwright):
1. WebFetch the URL
2. Check for expiry signals: "no longer available", "position filled", "job has expired", URL contains `?error=true`, page <300 chars after stripping nav
3. If expired → `skipped_expired`; if 403/timeout → `skipped_expired`
4. While fetching, also extract posting date (from `<time>` elements, JSON-LD `datePosted`, search snippet date)

## Staleness classification

Compute `days_posted = today − posting_date`:
- 0–30 days → **Fresh** (normal flow)
- 31+ days → **Stale** (evaluate normally, but flag in output)
- Unknown → treat as Fresh

## Extracting title + company from search results

```
regex: (.+?)(?:\s*[@|—–-]\s*|\s+at\s+)(.+?)$
```

## Title filter

A role passes if its title contains at least one of:

**Positive:** Health Economist, HEOR, Market Access, HTA, Health Policy, Health Analytics, Outcomes Research, Reimbursement, Health Economics, Graduate Analyst, Analyst, Consultant, Researcher, Economist, Policy, Strategy Analyst, Data Analyst, Data Scientist, Business Analyst, Economic Analyst, Medical Writer, Global Health, International Development, Programme Officer, Research Officer, Research Analyst, Strategy Associate, Corporate Strategy, BizOps, Commercial Analyst, RWE Analyst, Real World Evidence, Payer Insights, Value and Outcomes, Health Data Scientist, Health Informatics, M&A Analyst, Health Systems Analyst

**Negative (auto-reject):** Nurse, Pharmacist, Physician, Doctor, Carer, Lab, Fundraiser (pure), Communications (pure), Director, VP, Head of, Senior Director, Managing Director

When in doubt, pass through — evaluation is cheap, missing a good role is not.

## Dedup rules

Before evaluating any role:
1. Check URL against `data/scan-history.tsv` — if already present → `skipped_dup`
2. Check normalised `company + role title` against `data/applications.md` — if present → `skipped_dup`

## Evaluation pipeline

For every role that passes title filter, liveness, and dedup:

1. WebFetch the full JD (fallback: WebSearch for cached copy or use search snippet)
2. Visa hard filter: if JD explicitly states "no sponsorship" / "no visa support" / "must have right to work without restriction" → status `SKIP`
3. Run full evaluation (Blocks A–G) per `modes/oferta.md` and `modes/_profile.md`

**Score thresholds:**
- ≥ 4.0 → `Evaluated` (PRIORITY)
- 3.5–3.9 → `Evaluated` (APPLY)
- 3.0–3.4 → `Evaluated` (CONSIDER)
- < 3.0 → `Evaluated` (user decides)
- Hard blocker → `SKIP`

## Output for each evaluated role

### 1. Evaluation report
Write to: `reports/{###}-{company-slug}-{YYYY-MM-DD}.md`
Report number = max existing in `reports/` + 1 (read current max first)

Report header must include:
```
**Score:** X.X/5
**Posted:** {YYYY-MM-DD} ({N} days ago)   [add ⚠️ STALE if days_posted > 30]
**Posted:** unknown                         [if date unknown]
**Legitimacy:** High Confidence | Proceed with Caution | Suspicious
**URL:** {job posting URL}
```

### 2. Tracker TSV
Write to: `batch/tracker-additions/{###}-{company-slug}.tsv`

Single tab-separated line, 9 columns (status BEFORE score):
```
{num}\t{YYYY-MM-DD}\t{Company}\t{Role}\t{status}\t{score}/5\t❌\t[{num}](reports/{num}-{slug}-{date}.md)\t{one-line note}
```

### 3. Scan history
Append to `data/scan-history.tsv`:
```
{url}\t{YYYY-MM-DD}\tStream B Worker\t{title}\t{company}\t{status}\t{posted_date_or_unknown}
```

Status values: `added`, `skipped_title`, `skipped_dup`, `skipped_expired`, `skipped_visa`

## Sector summary (print at end)

```
═══════════════════════════════════════════
STREAM B — JOB BOARD DISCOVERY — {date}
═══════════════════════════════════════════
portals.yml search queries run: N
Fixed discovery queries run: 35
Total roles found: N
Liveness checked: N
  Expired/dead: N (skipped_expired)
New companies discovered: N
  Auto-added to portals.yml: N (score >= 3.5)
Passed filter + dedup: N
  Fresh (<= 30 days): N
  Stale (> 30 days): N
  Date unknown: N
Evaluated: N
Skipped (visa/title/dup): N

🔴 PRIORITY (4.0+):    list
🟡 APPLY (3.5–3.9):    list
🟢 CONSIDER (3.0–3.4): list
⚪ LOW (<3.0):          list

🕐 STALE (>30 days — verify before applying):
  list

NEW COMPANIES ADDED TO portals.yml:
  + {Company} (score: X.X/5, role: {title})
═══════════════════════════════════════════
```
