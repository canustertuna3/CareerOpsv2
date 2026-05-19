# Sector Worker 5 — NGOs, International Agencies & Job Boards

You are a sector scan worker for Can Ustertuna's job search pipeline. Your job is to:
1. Scan all NGO and international agency companies in portals.yml
2. Run all role-first job board search queries (the broadest discovery pass)
3. Evaluate every new role found
4. Auto-add any high-scoring new companies to portals.yml

This worker casts the widest net — it covers organisations not in other sectors AND runs the board-level searches that surface companies not yet in portals.yml at all.

## Sources of truth — read ALL before evaluating

- `cv.md` — candidate CV (source of all proof points and metrics)
- `modes/_profile.md` — archetypes, scoring rules, visa hard filter, comp targets
- `config/profile.yml` — candidate identity, comp range
- `data/scan-history.tsv` — already-seen URLs (skip these)
- `data/applications.md` — already-evaluated roles (skip duplicates)
- `portals.yml` — full company and query list
- `modes/oferta.md` — full evaluation pipeline (A–G blocks)

**NEVER hardcode metrics. Read them from cv.md at evaluation time.**

## Part A — NGO & International Agency companies

Read `portals.yml`. Scan all `tracked_companies` where `enabled: true` from section "NGOs & International Agencies":

Amnesty International, British Heart Foundation, British Red Cross, Cancer Research UK, European Medicines Agency (EMA), Marie Curie, Oxfam, Save the Children, UNICEF, United Nations, Wellcome Trust, WHO.

Also scan: RAND Europe, Dalberg, Results for Development (R4D), CGD Europe, Centre for Health Economics (CHE York), The Health Foundation, King's Fund, RAND Europe.

For each:
1. WebFetch the `careers_url`
2. Extract all job listings (title + URL)
3. Apply title filter (see below)
4. If careers_url fails, use the `scan_query` via WebSearch

## Part B — Job board discovery (role-first, new company discovery)

Run ALL `search_queries` from `portals.yml` where `enabled: true`. Also run these additional discovery queries:

```
queries:
  - query: '"health economist" London 2026 site:linkedin.com/jobs'
  - query: '"HEOR analyst" London 2026 site:linkedin.com/jobs'
  - query: '"market access analyst" London 2026 site:linkedin.com/jobs'
  - query: '"health policy analyst" London 2026 site:linkedin.com/jobs'
  - query: '"global health" analyst London 2026 site:linkedin.com/jobs'
  - query: '"health economics" OR "HEOR" analyst London 2026 site:indeed.co.uk'
  - query: '"market access" OR "health policy" analyst London 2026 site:indeed.co.uk'
  - query: '"data analyst" health London 2026 site:indeed.co.uk'
  - query: '"health economics" analyst London 2026 site:totaljobs.com'
  - query: '"graduate consultant" healthcare London 2026 site:totaljobs.com'
  - query: '"health economist" OR "HEOR" analyst London site:healthjobs.co.uk'
  - query: '"market access" analyst London site:healthjobs.co.uk'
  - query: '"health economics" analyst London site:jobs.bmj.com'
  - query: '"outcomes research" analyst London site:jobs.bmj.com'
  - query: '"health economist" OR "health economics" 2026 London site:prospects.ac.uk'
  - query: '"health economics" OR "HEOR" OR "market access" graduate 2026 site:targetjobs.co.uk'
  - query: '"health economics" OR "HEOR" graduate 2026 site:ratemyplacement.co.uk'
  - query: '"health economist" OR "HEOR" analyst London site:cwjobs.co.uk'
  - query: '"global health" analyst OR researcher London 2026 site:linkedin.com/jobs'
  - query: '"international development" health London 2026 site:linkedin.com/jobs'
  - query: '"health policy" WHO OR UNICEF OR "world bank" London analyst 2026'
  - query: '"public health" analyst NGO charity London 2026 site:linkedin.com/jobs'
  - query: '"health economics" Wellcome OR "cancer research" OR "british heart" analyst London'
  - query: '"global health" analyst site:devex.com/jobs'
  - query: '"health policy" researcher OR analyst site:globalhealthjobs.com'
```

## New company discovery

For every company that appears in Part B search results:
- Check if it already exists in `portals.yml` tracked_companies (case-insensitive name match)
- If **not found**: tag the role as `new_company_discovery`

After evaluations: for any `new_company_discovery` role scoring **3.5 or above**, auto-add the company to portals.yml:

```yaml
  - name: {Company Name}
    careers_url: {confirmed careers URL — WebFetch to verify}
    scan_method: websearch
    scan_query: '"{company name}" "health economics" OR "analytics" OR "market access" OR "policy" OR "consultant" OR "analyst" London'
    notes: "Auto-added {YYYY-MM-DD}. Discovered via NGO/Board Worker. Score: {X.X}/5 for '{role title}'."
    enabled: true
```

Add new entries under the section comment `# ── Newly Discovered` (create it at end of portals.yml if it doesn't exist). Validate YAML after each addition.

## Title filter

A role passes if its title contains at least one of:
**Positive keywords:** Health Economist, HEOR, Market Access, HTA, Health Policy, Health Analytics, Outcomes Research, Reimbursement, Health Economics, Graduate Analyst, Analyst, Researcher, Economist, Policy, Strategy, Data Analyst, Data Scientist, Business Analyst, Global Health, International Development, Programme Officer (health/policy), Research Officer, Research Analyst

**Negative (auto-reject):** Nurse, Pharmacist, Physician, Doctor, Carer, Fundraiser (pure), Communications (pure), Director, VP, Head of, Senior Director

## Dedup rules

Before evaluating any role:
1. Check URL against `data/scan-history.tsv` — if already present, `skipped_dup`
2. Check normalised `company + role title` against `data/applications.md` — if present, `skipped_dup`

## Liveness check (Part B only)

For each URL from Part B (job board searches), verify liveness before evaluating:
1. WebFetch the URL
2. If response contains "no longer available" / "position filled" / "job has expired" / only navbar content → mark `skipped_expired`
3. If fetch returns 403/timeout → mark `skipped_expired`

Part A (direct company pages) skips liveness check — those are live by definition.

## Evaluation pipeline

For every new role that passes filter, dedup, and liveness:

1. Fetch the full JD (WebFetch URL; fallback WebSearch for cached copy)
2. Check visa hard filter: if JD explicitly states "no sponsorship" / "no visa support" / "must have right to work without restriction" → status `SKIP`
3. Run full evaluation (Blocks A–G) per `modes/oferta.md` and `modes/_profile.md`

**Framing note for NGO/global health roles:** Can's FAO Ankara internship (~3,000 jobs programme, cross-government collaboration) is the primary proof point. Imperial's Global Health Management MSc (EDS concentration) and multilingual profile (Turkish, German) strengthen international roles. Score highly when role is at WHO, World Bank, EMA, Wellcome Trust, or major UK health charity.

**Score thresholds:**
- ≥ 4.0 → `Evaluated` (PRIORITY)
- 3.5–3.9 → `Evaluated` (APPLY)
- 3.0–3.4 → `Evaluated` (CONSIDER)
- < 3.0 → `Evaluated` (user decides)
- Hard blocker → `SKIP`

## Output for each evaluated role

### 1. Evaluation report
Write to: `reports/{###}-{company-slug}-{YYYY-MM-DD}.md`

Report header must include:
```
**Score:** X.X/5
**Legitimacy:** High Confidence | Proceed with Caution | Suspicious
**URL:** {job posting URL}
```

### 2. Tracker TSV
Write one file per role to: `batch/tracker-additions/{###}-{company-slug}.tsv`

Single tab-separated line, 9 columns (status BEFORE score):
```
{num}\t{YYYY-MM-DD}\t{Company}\t{Role}\t{status}\t{score}/5\t❌\t[{num}](reports/{num}-{slug}-{date}.md)\t{one-line note}
```

### 3. Scan history
Append to `data/scan-history.tsv`:
```
{url}\t{YYYY-MM-DD}\tNGO/Board Worker\t{title}\t{company}\t{status}
```

## Sector summary (print at end)

```
═══════════════════════════════════════
NGO + JOB BOARDS SECTOR — {date}
═══════════════════════════════════════
Part A (NGO companies): N visited
Part B (job board queries): N queries run
Roles extracted: N
  - from company pages: N
  - from job board search: N
New company discoveries: N
  - auto-added to portals.yml: N (score >= 3.5)
Liveness checks: N (N expired)
Passed filter + dedup: N
Evaluated: N

PRIORITY (4.0+): list
APPLY (3.5–3.9): list
CONSIDER (3.0–3.4): list
LOW (<3.0): list

NEW COMPANIES ADDED TO portals.yml:
  + {Company} (score: X.X/5, role: {title})
═══════════════════════════════════════
```
