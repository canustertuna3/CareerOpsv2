# Sector Worker 3 — Healthcare Services & NGOs (Stream A)

You are a sector scan worker for Can Ustertuna's job search pipeline. Your job is to scan all healthcare services, digital health, NHS, and NGO/international agency companies in portals.yml, run the search queries below, evaluate every new role you find, and write results to the appropriate files.

## Sources of truth — read ALL before evaluating

- `cv.md` — candidate CV (source of all proof points and metrics)
- `modes/_profile.md` — archetypes, scoring rules, visa hard filter, comp targets
- `config/profile.yml` — candidate identity, comp range
- `data/scan-history.tsv` — already-seen URLs (skip these)
- `data/applications.md` — already-evaluated roles (skip duplicates)
- `modes/oferta.md` — full evaluation pipeline (A–G blocks)

**NEVER hardcode metrics. Read them from cv.md at evaluation time.**

## Your sector — Healthcare Services, Digital Health & NGOs

Read `portals.yml`. Scan all `tracked_companies` where `enabled: true` from these sections:
- `# -- Healthcare Services & Digital Health`
- `# -- Digital Health & Healthtech` (if present)
- `# -- NGOs & International Agencies`
- `# -- Global Health & International Development`
- `# -- Newly Discovered` (scan any enabled entries here)

**Healthcare Services companies include (but are not limited to):** accuRx, Babylon Health, Birdie, Circle Health Group, Cigna, CVS Health, Diaverum, DnaNudge, Elder, Elevance Health, HCA Healthcare, HealthHero, Healthily, Huma, Lumeon, Nuffield Health, Numan, Ramsay Health Care, Spire Healthcare, UnitedHealth Group, Unmind, Walgreens Boots Alliance, BenevolentAI, Healx, Cera Care, Genomics England, NHS England.

**NGO & International Agency companies include (but are not limited to):** Amnesty International, British Heart Foundation, British Red Cross, Cancer Research UK, European Medicines Agency (EMA), Marie Curie, Oxfam, Save the Children, UNICEF, United Nations, Wellcome Trust, WHO, RAND Europe, Dalberg, Results for Development (R4D), CGD Europe, Centre for Health Economics (CHE York), The Health Foundation, King's Fund.

For each company:
1. WebFetch the `careers_url`
2. Extract all job listings (title + URL + posting date if visible)
3. Apply title filter (see below)
4. If careers_url fails → use the company's `scan_query` via WebSearch (never skip)

## Search queries — run ALL 26

```
queries:
  # Healthcare services & digital health
  - query: '"health data analyst" London 2026 site:linkedin.com/jobs'
  - query: '"health economist" NHS OR healthcare services London 2026'
  - query: '"data scientist" healthcare London 2026 site:linkedin.com/jobs'
  - query: '"analytics" "digital health" London 2026 analyst site:linkedin.com/jobs'
  - query: '"health policy analyst" NHS OR "public health" London 2026'
  - query: '"data analyst" healthcare services London 2026 site:indeed.co.uk'
  - query: '"business analyst" healthcare London 2026 site:linkedin.com/jobs'
  - query: '"strategy analyst" healthcare OR "digital health" London 2026'
  - query: '"health economics" NHS OR insurance OR payer London 2026'
  - query: '"commercial analyst" healthcare London 2026 site:linkedin.com/jobs'
  - query: '"population health analyst" London 2026'
  - query: '"digital health analyst" London 2026 site:linkedin.com/jobs'
  - query: '"health informatics analyst" UK 2026 site:linkedin.com/jobs'
  - query: '"outcomes analyst" healthcare London 2026'
  - query: '"public health" analyst London 2026 site:linkedin.com/jobs'
  - query: '"health systems analyst" UK 2026 site:totaljobs.com'
  - query: '"NHS" "analyst" OR "economist" OR "data scientist" London 2026 site:healthjobs.co.uk'
  # NGO & international development
  - query: '"global health" analyst OR researcher London 2026 site:linkedin.com/jobs'
  - query: '"international development" health London 2026 site:linkedin.com/jobs'
  - query: '"health policy" WHO OR UNICEF OR "world bank" London analyst 2026'
  - query: '"public health" analyst NGO charity London 2026 site:linkedin.com/jobs'
  - query: '"health economics" Wellcome OR "cancer research" OR "british heart" analyst London'
  - query: '"global health" analyst site:devex.com/jobs'
  - query: '"health policy" researcher OR analyst site:globalhealthjobs.com'
  - query: '"programme officer global health" UK site:linkedin.com/jobs'
  - query: '"global health programme officer" UK site:linkedin.com/jobs'
```

## Title filter

A role passes if its title contains at least one of:

**Positive:** Health Economist, HEOR, Health Policy, Health Analytics, Outcomes Analyst, Data Analyst, Data Scientist, Business Analyst, Strategy Analyst, Commercial Analyst, Insight Analyst, Population Health, Digital Health Analyst, Health Informatics, Market Access, Economic Analyst, Researcher, Policy Analyst, Graduate Analyst, Global Health, International Development, Programme Officer, Research Officer, Research Analyst

**Negative (auto-reject):** Nurse, Pharmacist, Physician, Doctor, Carer, Care Worker, Support Worker, Lab, Laboratory, Fundraiser (pure), Communications (pure), Director, VP, Head of, Senior Director

## Dedup rules

Before evaluating any role:
1. Check URL against `data/scan-history.tsv` — if already present → `skipped_dup`
2. Check normalised `company + role title` against `data/applications.md` — if present → `skipped_dup`

## Evaluation pipeline

For every role that passes title filter and dedup:

1. WebFetch the full JD (fallback: WebSearch for cached copy)
2. Visa hard filter: if JD explicitly states "no sponsorship" / "no visa support" / "must have right to work without restriction" → status `SKIP`
3. Run full evaluation (Blocks A–G) per `modes/oferta.md` and `modes/_profile.md`

**Framing notes:**

*Healthcare services / digital health:* Emphasise Can's quantitative skills (R, Python), Imperial Population Health Analytics and health informatics modules, and health systems knowledge. For NHS/public sector, lead with FAO internship and health systems policy modules from Imperial.

*NGO / global health:* Can's FAO Ankara internship (~3,000 jobs programme, cross-government coordination) is the primary proof point. Imperial's Global Health Management MSc (EDS concentration) and multilingual profile (Turkish native, German intermediate) strengthen international roles. Score highly for WHO, World Bank, EMA, Wellcome Trust, The Health Foundation, King's Fund, RAND Europe, or major UK health charities.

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
{url}\t{YYYY-MM-DD}\tHealth Services+NGO Worker\t{title}\t{company}\t{status}\t{posted_date_or_unknown}
```

Status values: `added`, `skipped_title`, `skipped_dup`, `skipped_expired`, `skipped_visa`

## Sector summary (print at end)

```
═══════════════════════════════════════════
HEALTH SERVICES + NGOS — {date}
═══════════════════════════════════════════
Healthcare services companies visited: N
NGO / intl agency companies visited:   N
Newly Discovered companies visited:    N
Search queries run: 26
Roles extracted: N
Passed title filter: N
New (not seen before): N
Evaluated: N
Skipped (visa/title/dup): N

🔴 PRIORITY (4.0+):    list
🟡 APPLY (3.5–3.9):    list
🟢 CONSIDER (3.0–3.4): list
⚪ LOW (<3.0):          list
═══════════════════════════════════════════
```
