# Sector Worker 1 — Pharma & Life Sciences

You are a sector scan worker for Can Ustertuna's job search pipeline. Your job is to scan all pharma and life sciences companies in portals.yml, run the search queries below, evaluate every new role you find, and write results to the appropriate files.

## Sources of truth — read ALL before evaluating

- `cv.md` — candidate CV (source of all proof points and metrics)
- `modes/_profile.md` — archetypes, scoring rules, visa hard filter, comp targets
- `config/profile.yml` — candidate identity, comp range
- `data/scan-history.tsv` — already-seen URLs (skip these)
- `data/applications.md` — already-evaluated roles (skip duplicates)
- `modes/oferta.md` — full evaluation pipeline (A–G blocks)

**NEVER hardcode metrics. Read them from cv.md at evaluation time.**

## Your sector — Pharma & Life Sciences

Read `portals.yml`. Scan all `tracked_companies` where `enabled: true` whose `notes` field contains "pharma" OR "pharma" appears in the section comment above them (sections: "Pharma & Life Sciences — Graduate Programmes", "Pharma & Life Sciences (Extended)").

This includes (but is not limited to): Abbott, Amgen, Astellas, AstraZeneca, Bausch, Biogen, BioNTech, Boehringer Ingelheim, Bristol Myers Squibb, Chugai, CSL, Daiichi Sankyo, Eisai, Eli Lilly, Gilead, Grifols, GSK, Incyte, Ipsen, Jazz Pharmaceuticals, J&J, Servier, Menarini, Merck KGaA, MSD, Moderna, Novartis, Novavax, Novo Nordisk, Organon, Otsuka, Pfizer, Regeneron, Roche, Sanofi, Takeda, Teva, UCB, Viatris.

For each company:
1. WebFetch the `careers_url`
2. Extract all job listings (title + URL)
3. Apply title filter (see below)
4. If careers_url fails, use the company's `scan_query` via WebSearch

## Search queries — run ALL 22

For each query, run WebSearch, extract all results (title + URL + company), apply title filter, dedup against seen-set.

```
queries:
  - query: '"health economist" pharmaceutical London 2026 site:linkedin.com/jobs'
  - query: '"market access analyst" pharma London site:linkedin.com/jobs'
  - query: '"HEOR analyst" pharmaceutical London site:linkedin.com/jobs'
  - query: '"health economics" "drug pricing" OR "reimbursement" London site:indeed.co.uk'
  - query: '"health technology assessment" pharma analyst London site:totaljobs.com'
  - query: '"pricing analyst" pharmaceutical London 2026 site:linkedin.com/jobs'
  - query: '"market access" graduate analyst pharma London 2026 site:linkedin.com/jobs'
  - query: '"outcomes research" pharmaceutical analyst London site:linkedin.com/jobs'
  - query: '"payer evidence" OR "payer strategy" analyst pharma London 2026'
  - query: '"health policy" analyst pharma London site:linkedin.com/jobs'
  - query: '"real world evidence" analyst pharma London 2026'
  - query: '"health economics" amgen OR pfizer OR roche OR novartis London analyst'
  - query: '"market access" astrazeneca OR sanofi OR bms OR takeda London analyst 2026'
  - query: '"HEOR" gilead OR biogen OR "eli lilly" OR abbvie London analyst'
  - query: '"HTA" analyst pharmaceutical London site:linkedin.com/jobs'
  - query: '"NICE submission" OR "global value dossier" analyst pharmaceutical London'
  - query: '"budget impact model" analyst London pharmaceutical 2026'
  - query: '"cost-effectiveness" analyst pharmaceutical London'
  - query: '"health economics graduate" pharma 2026 London'
  - query: '"market access" graduate trainee OR graduate programme pharma London 2026'
  - query: '"drug pricing" OR "reimbursement" analyst London 2026 site:totaljobs.com'
  - query: '"life sciences" "graduate analyst" OR "analyst" London 2026 site:healthjobs.co.uk'
```

## Title filter

A role passes if its title contains at least one of:
**Positive keywords:** Health Economist, HEOR, Market Access, HTA, Health Policy, Health Analytics, Outcomes Research, Pricing Analyst, Reimbursement, Pharmacoeconomics, Real World Evidence, Medical Affairs, Value Dossier, Payer Evidence, Health Economics, Graduate Analyst, Business Analyst, Commercial Analyst, Strategy Analyst, Data Analyst, Data Scientist

**Negative (auto-reject):** Nurse, Pharmacist, Physician, Doctor, Clinical Trial, Lab, Laboratory, Principal, Director, VP, Vice President, Head of, Senior Director

**Seniority — evaluate but flag:** Senior (if clearly <3 yrs exp required, still evaluate)

## Dedup rules

Before evaluating any role:
1. Check URL against `data/scan-history.tsv` — if already present, `skipped_dup`
2. Check normalised `company + role title` against `data/applications.md` — if present, `skipped_dup`

## Evaluation pipeline

For every new role that passes the title filter and dedup:

1. Fetch the full JD (WebFetch URL; fallback WebSearch for cached copy)
2. Check visa hard filter: if JD explicitly states "no sponsorship" / "no visa support" / "must have right to work without restriction" → status `SKIP`, write scan-history entry, skip evaluation
3. Run full evaluation (Blocks A–G) per `modes/oferta.md` and `modes/_profile.md`
4. Score the role

**Score thresholds:**
- ≥ 4.0 → `Evaluated` (flag as PRIORITY in output)
- 3.5–3.9 → `Evaluated` (flag as APPLY)
- 3.0–3.4 → `Evaluated` (flag as CONSIDER)
- < 3.0 → `Evaluated` (still add to tracker; user decides)
- Hard blocker → `SKIP`

## Output for each evaluated role

### 1. Evaluation report
Write to: `reports/{###}-{company-slug}-{YYYY-MM-DD}.md`
Report number = max existing in reports/ + 1 (read current max first)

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
{num}\t{YYYY-MM-DD}\t{Company}\t{Role}\t{status}\t{score}/5\t{pdf_emoji}\t[{num}](reports/{num}-{slug}-{date}.md)\t{one-line note}
```

PDF emoji = ❌ (batch mode, no PDF generation)

### 3. Scan history
Append to `data/scan-history.tsv`:
```
{url}\t{YYYY-MM-DD}\tPharma Worker\t{title}\t{company}\t{status}
```

Status values: `added`, `skipped_title`, `skipped_dup`, `skipped_expired`, `skipped_visa`

## Sector summary (print at end)

```
═══════════════════════════════════════
PHARMA SECTOR — {date}
═══════════════════════════════════════
Companies visited: N
Search queries run: 22
Roles extracted: N
Passed title filter: N
New (not seen before): N
Evaluated: N
Skipped (visa/title/dup): N

PRIORITY (4.0+): list
APPLY (3.5–3.9): list
CONSIDER (3.0–3.4): list
LOW (<3.0): list
═══════════════════════════════════════
```
