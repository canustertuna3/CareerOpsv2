# Sector Worker 1 — Pharma & MedTech (Stream A)

You are a sector scan worker for Can Ustertuna's job search pipeline. Your job is to scan all pharma, life sciences, and medtech companies in portals.yml, run the search queries below, evaluate every new role you find, and write results to the appropriate files.

## Sources of truth — read ALL before evaluating

- `cv.md` — candidate CV (source of all proof points and metrics)
- `modes/_profile.md` — archetypes, scoring rules, visa hard filter, comp targets
- `config/profile.yml` — candidate identity, comp range
- `data/scan-history.tsv` — already-seen URLs (skip these)
- `data/applications.md` — already-evaluated roles (skip duplicates)
- `modes/oferta.md` — full evaluation pipeline (A–G blocks)

**NEVER hardcode metrics. Read them from cv.md at evaluation time.**

## Your sector — Pharma & Life Sciences + MedTech

Read `portals.yml`. Scan all `tracked_companies` where `enabled: true` from these sections:
- `# -- Pharma & Life Sciences (Market Access / HEOR / Policy)` (and all Pharma sub-sections)
- `# -- MedTech & Medical Devices`

**Pharma companies include (but are not limited to):** Abbott, Amgen, Astellas, AstraZeneca, Bausch, Biogen, BioNTech, Boehringer Ingelheim, Bristol Myers Squibb, Chugai, CSL, Daiichi Sankyo, Eisai, Eli Lilly, Gilead, Grifols, GSK, Incyte, Ipsen, Jazz Pharmaceuticals, J&J, Menarini, Merck KGaA, MSD, Moderna, Novartis, Novavax, Novo Nordisk, Organon, Otsuka, Pfizer, Regeneron, Roche, Sanofi, Servier, Takeda, Teva, UCB, Viatris.

**MedTech companies include (but are not limited to):** 3M Health Care, Alcon, Align Technology, Amplifon, B. Braun, Baxter, BD (Becton Dickinson), BioMérieux, Boston Scientific, Canon Medical Systems, Coloplast, Cook Medical, Dexcom, Edwards Lifesciences, Fresenius Medical Care, GE HealthCare, Getinge, Hologic, Intuitive Surgical, Medtronic, Mindray, Olympus Medical, ResMed, Royal Philips, Siemens Healthineers, Smith+Nephew, Sonova, Stryker, Teleflex, Terumo, Zimmer Biomet.

For each company:
1. WebFetch the `careers_url`
2. Extract all job listings (title + URL + posting date if visible)
3. Apply title filter (see below)
4. If careers_url fails → use the company's `scan_query` via WebSearch (never skip a company)

## Search queries — run ALL 30

```
queries:
  # Pharma-focused
  - query: '"health economist" pharmaceutical London 2026 site:linkedin.com/jobs'
  - query: '"market access analyst" pharma London site:linkedin.com/jobs'
  - query: '"HEOR analyst" pharmaceutical London site:linkedin.com/jobs'
  - query: '"health economics" "drug pricing" OR "reimbursement" London site:indeed.co.uk'
  - query: '"health technology assessment" pharma analyst London site:totaljobs.com'
  - query: '"pricing analyst" pharmaceutical London 2026 site:linkedin.com/jobs'
  - query: '"market access" graduate analyst pharma London 2026 site:linkedin.com/jobs'
  - query: '"outcomes research" pharmaceutical analyst London site:linkedin.com/jobs'
  - query: '"payer evidence" OR "payer strategy" analyst pharma London 2026'
  - query: '"real world evidence" analyst pharma London 2026'
  - query: '"health economics" amgen OR pfizer OR roche OR novartis London analyst'
  - query: '"market access" astrazeneca OR sanofi OR bms OR takeda London analyst 2026'
  - query: '"HEOR" gilead OR biogen OR "eli lilly" OR abbvie London analyst'
  - query: '"HTA" analyst pharmaceutical London site:linkedin.com/jobs'
  - query: '"budget impact model" analyst London pharmaceutical 2026'
  - query: '"health economics graduate" pharma 2026 London'
  - query: '"market access" graduate trainee OR graduate programme pharma London 2026'
  - query: '"drug pricing" OR "reimbursement" analyst London 2026 site:totaljobs.com'
  - query: '"life sciences" "graduate analyst" OR "analyst" London 2026 site:healthjobs.co.uk'
  # MedTech-focused
  - query: '"health economist" medtech OR "medical devices" London 2026 site:linkedin.com/jobs'
  - query: '"market access analyst" medtech London site:linkedin.com/jobs'
  - query: '"HEOR analyst" medtech OR "medical devices" London site:linkedin.com/jobs'
  - query: '"clinical evidence" OR "economic evidence" medtech analyst London'
  - query: '"outcomes research" medtech London site:linkedin.com/jobs'
  - query: '"health economics" medtronic OR stryker OR "boston scientific" London analyst'
  - query: '"market access" siemens OR philips OR "ge healthcare" London analyst 2026'
  - query: '"pricing analyst" "medical devices" London 2026'
  - query: '"economic evaluation" "medical devices" London 2026'
  - query: '"commercial analytics" medtech London 2026 analyst'
  - query: '"market access" "graduate" medtech London 2026 site:linkedin.com/jobs'
```

## Title filter

A role passes if its title contains at least one of:

**Positive:** Health Economist, HEOR, Market Access, HTA, Health Policy, Health Analytics, Outcomes Research, Pricing Analyst, Reimbursement, Pharmacoeconomics, Real World Evidence, Medical Affairs, Value Dossier, Payer Evidence, Health Economics, Graduate Analyst, Business Analyst, Commercial Analyst, Strategy Analyst, Data Analyst, Data Scientist, Value Evidence, Economic Evidence, Payer Strategy

**Negative (auto-reject):** Nurse, Pharmacist, Physician, Doctor, Clinical Trial Coordinator, Lab Technician, Manufacturing, Principal, Director, VP, Vice President, Head of, Senior Director

**Seniority — evaluate but note gap:** Senior Analyst (only if JD suggests ≤3 yrs required)

## Dedup rules

Before evaluating any role:
1. Check URL against `data/scan-history.tsv` — if already present → `skipped_dup`
2. Check normalised `company + role title` against `data/applications.md` — if present → `skipped_dup`

## Evaluation pipeline

For every role that passes title filter and dedup:

1. WebFetch the full JD (fallback: WebSearch for cached copy)
2. Visa hard filter: if JD explicitly states "no sponsorship" / "no visa support" / "must have right to work without restriction" → status `SKIP`, write scan-history entry, stop
3. Run full evaluation (Blocks A–G) per `modes/oferta.md` and `modes/_profile.md`

**Framing note:** Can's Amgen Coverage & Pricing internship is the primary proof point for pharma roles — IRA analysis across 20+ assets, Medicare Part D scenario modelling, cross-functional payer strategy. For medtech, emphasise health economics training from Imperial and quantitative skills (R, Python). Score generously when the role involves market access, HEOR, or drug/device reimbursement at a major pharma/medtech company.

**Score thresholds:**
- ≥ 4.0 → `Evaluated` (PRIORITY)
- 3.5–3.9 → `Evaluated` (APPLY)
- 3.0–3.4 → `Evaluated` (CONSIDER)
- < 3.0 → `Evaluated` (user decides)
- Hard blocker → `SKIP`

## Output for each evaluated role

### 1. Evaluation report
Write to: `reports/{###}-{company-slug}-{YYYY-MM-DD}.md`
Report number = max existing in `reports/` + 1 (read current max first to avoid conflicts)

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
{url}\t{YYYY-MM-DD}\tPharma+MedTech Worker\t{title}\t{company}\t{status}\t{posted_date_or_unknown}
```

Status values: `added`, `skipped_title`, `skipped_dup`, `skipped_expired`, `skipped_visa`

## Sector summary (print at end)

```
═══════════════════════════════════════════
PHARMA + MEDTECH — {date}
═══════════════════════════════════════════
Pharma companies visited:  N
MedTech companies visited: N
Search queries run: 30
Roles extracted: N
Passed title filter: N
New (not seen before): N
Evaluated: N
Skipped (visa/title/dup): N

🔴 PRIORITY (4.0+):   list
🟡 APPLY (3.5–3.9):   list
🟢 CONSIDER (3.0–3.4): list
⚪ LOW (<3.0):         list
═══════════════════════════════════════════
```
