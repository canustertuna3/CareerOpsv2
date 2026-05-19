# Mode: company — Company Discovery & Deep Dive

## Routing

Read the argument passed after `company`:

| Invocation | Mode |
|------------|------|
| `/career-ops company` (no args) | **MODE 1 — Discovery**: radar sweep, find new companies for portals.yml |
| `/career-ops company {name or URL}` | **MODE 2 — Deep Dive**: full intelligence report on that specific company |

Examples:
- `/career-ops company` → Discovery sweep
- `/career-ops company IQVIA` → Deep dive on IQVIA
- `/career-ops company https://www.analysisgroup.com` → Deep dive on Analysis Group

---

## MODE 1 — Discovery

**Goal:** Surface companies hiring in Can's target sectors that are not yet in portals.yml, score them by relevance, and produce portals.yml-ready YAML entries for the top finds.

### Setup

1. Read `portals.yml` → extract all `tracked_companies` names into a **known-set** (lowercase, strip punctuation)
2. Read `modes/_profile.md` → recall target archetypes and sector priorities
3. Read `config/profile.yml` → confirm location and role targets

### Discovery queries — run ALL

Run the following WebSearch queries. For each result, extract company name + careers URL:

```
"health economics" OR "HEOR" consultant analyst London "we're hiring" OR "join us" 2026
"market access" analyst OR consultant UK boutique firm "about us" OR "join" site:linkedin.com/company
"health economist" London employer site:glassdoor.co.uk
"HEOR" OR "health economics" firm London site:linkedin.com/company
"life sciences consulting" London boutique "careers" OR "jobs" 2026
"pharmacoeconomics" OR "outcomes research" consulting firm London
"global health" organisation London analyst graduate hiring 2026
"health policy" think tank OR research organisation London hiring
"strategy consulting" "health" OR "life sciences" London boutique OR mid-size firm
"economic consulting" London health OR pharma practice "graduate analyst"
"real world evidence" consulting firm London hiring analyst
site:linkedin.com/company "health economics" London consulting
site:glassdoor.co.uk "health economist" employer review London
"market access consulting" London company careers 2026
"HTA" consulting firm London OR UK "about" OR "team"
```

### Cross-reference

For every company found:
1. Normalise the name (lowercase, strip punctuation, remove Ltd/Inc/plc)
2. Check against known-set from portals.yml
3. **If already tracked**: discard
4. **If new**: proceed to scoring

### Score each new company (1–5)

| Score | Meaning |
|-------|---------|
| 5 | Core fit: HEOR boutique, health economics consultancy, HTA/market access specialist firm |
| 4 | Strong fit: management consulting with active health practice, think tank, economic consultancy |
| 3 | Plausible fit: pharma/biotech with likely market access/analytics roles, global health NGO |
| 2 | Weak fit: adjacent sector (fintech with health data, general analytics) |
| 1 | Poor fit: skip, do not include in output |

Only include scores 3 and above in output.

### Verify careers URL

For each company scoring 3+:
1. WebFetch `{company website}/careers` or `{company website}/jobs`
2. Confirm the page resolves and has at least some job listings (or a "no current openings" message — still valid)
3. If main site not found: try `site:{domain} careers` via WebSearch

### Output

Print a ranked shortlist, then below it the portals.yml YAML entries ready to paste:

```
═══════════════════════════════════════════════════
Company Radar — {YYYY-MM-DD}
═══════════════════════════════════════════════════
Queries run: {N}
Companies found: {N}
Already tracked (skipped): {N}
New companies (scored ≥3): {N}

━━━ CORE FIT (score 5) ━━━━━━━━━━━━━━━━━━━━━━━━━━
  {Company} — {one-line description} — {careers_url}

━━━ STRONG FIT (score 4) ━━━━━━━━━━━━━━━━━━━━━━━━
  {Company} — {one-line description} — {careers_url}

━━━ PLAUSIBLE FIT (score 3) ━━━━━━━━━━━━━━━━━━━━━
  {Company} — {one-line description} — {careers_url}

═══════════════════════════════════════════════════
YAML entries — paste into portals.yml
═══════════════════════════════════════════════════

{formatted YAML block for all scored ≥3, sorted by score descending}
```

Each YAML entry:
```yaml
  - name: {Company Name}
    careers_url: {confirmed careers URL}
    scan_method: websearch
    scan_query: '"{company name}" "health economics" OR "market access" OR "HEOR" OR "analyst" OR "consultant" London'
    notes: "Discovered {YYYY-MM-DD} via company radar. {One-line description}."
    enabled: true
```

---

## MODE 2 — Single Company Deep Dive

**Goal:** Full intelligence report on a specific company — open roles, fit assessment, outreach intelligence, and application readiness.

### Setup

1. Resolve the company:
   - If a URL was given: extract company name from domain
   - If a name was given: find their official website and careers URL via WebSearch
2. Read `cv.md`, `modes/_profile.md`, `config/profile.yml` → load profile
3. Read `data/scan-history.tsv` + `data/applications.md` → check if already evaluated any roles here
4. Read `data/outreach-tracker.tsv` → check if outreach already in progress

### Section 1 — Company Overview

Research using WebFetch + WebSearch:

1. **What they do**: services/products, therapeutic areas or sectors, client types, business model
2. **Size & presence**: headcount (LinkedIn), UK office location(s), London team size if known
3. **Relevant practice areas**: which of their service lines map to Can's archetypes (HEOR, market access, strategy, data analytics, health policy, global health, etc.)
4. **Growth trajectory**: recent funding rounds, acquisitions, new office openings, client wins, headcount trend (LinkedIn "people" tab)
5. **Recent news** (last 6 months): new hires in analytics/strategy/health economics, publications, awards, partnerships — WebSearch `{company} 2026 news OR announcement OR hire OR acquisition`
6. **Culture & reputation**: Glassdoor score + 2–3 most common review themes; LinkedIn "life at {company}"; work-from-home policy; Blind mentions if applicable — WebSearch `{company} glassdoor review 2025 2026`

Research sources to hit:
- `{careers_url}` — direct careers page
- `linkedin.com/company/{slug}` — about, people, life tabs
- `glassdoor.co.uk` — company reviews
- `{company}.com/about` — team, methodology, clients
- WebSearch: `"{company name}" health economics analyst London review 2025 2026`

### Section 2 — Open Roles

Scrape and search for all current openings:

1. WebFetch `careers_url` → extract all listed roles (title + URL + location + date if shown)
2. WebSearch `"{company name}" jobs London 2026 site:linkedin.com/jobs`
3. WebSearch `"{company name}" analyst OR consultant OR graduate London 2026`
4. If company uses known ATS:
   - Greenhouse: `https://boards-api.greenhouse.io/v1/boards/{slug}/jobs`
   - Lever: `https://api.lever.co/v0/postings/{slug}?mode=json`
   - Ashby: POST to jobs.ashbyhq.com API

For each role found:
- Apply title filter from `modes/_profile.md` (positive keywords / negative keywords)
- Record: **title**, **location**, **salary** (if listed), **closing date** (if listed), **URL**

Present roles in a table:
```
| Role | Location | Salary | Closes | URL | Fit |
|------|----------|--------|--------|-----|-----|
```

Fit column: PRIORITY / APPLY / CONSIDER / LOW / SKIP — based on quick scan of title + location alone (full evaluation comes in Section 3 for CONSIDER+ roles).

### Section 3 — Fit Assessment

1. **Company-level score (1–5)** for Can's profile:
   - Use same scoring logic as _profile.md
   - Factor in: how many archetypes map to this company's work, quality of proof point match, visa sponsorship signals

2. **Archetype mapping**: which of Can's archetypes (HEOR, market access, strategy consulting, health policy, global health, data analytics, etc.) are a live match for this company's service lines and open roles

3. **Proof points to lead with**: for this specific company, which 2–3 proof points are most persuasive:
   - Amgen (pharma/market access proof)
   - EY (strategy consulting proof)
   - FAO (global health/policy proof)
   - Imperial MSc (academic HEOR/health economics proof)
   - R/Python skills (analytics proof)

4. **Visa sponsorship status**: check JD text for explicit statements; check company Glassdoor/LinkedIn reviews for mentions; default to "unknown — large employer, likely available" for firms with >500 UK employees

5. **Overall verdict**: one paragraph summarising whether Can should prioritise this company and why

### Section 4 — Outreach Intelligence

Find the right person to contact for graduate/early careers recruitment:

**Search queries to run:**
```
"{company name}" "graduate recruitment" OR "early careers" OR "talent acquisition" site:linkedin.com
"{company name}" "HEOR" OR "health economics" OR "market access" OR "health policy" "associate" OR "analyst" London site:linkedin.com
"{company name}" "head of" OR "director" HEOR OR "market access" OR "health economics" London
```

For each promising contact found:
- **Name**
- **Title**
- **LinkedIn URL**
- **Why they're the right contact** (e.g., "runs the graduate programme", "heads the HEOR practice", "hired two analysts in 2025")

Draft a personalised outreach message (LinkedIn note, ≤300 characters; or InMail, ≤200 words):

```
Hi {name},

{Hook — 1 sentence specific to their work/company, not generic}

{Bridge — 1 sentence on Can's background, specifically the most relevant proof point for this company}

{Ask — specific and low-friction: "Would you be open to a brief conversation about your team's work?" or "I'd love to learn more about graduate opportunities in your {practice area} team."}

Best,
Can
```

Message tone guide:
- HEOR/health economics boutiques: warm, collegial, show intellectual curiosity
- Big consulting (McKinsey, BCG, EY, Deloitte): professional, concise, lead with results
- Pharma/biotech corporate: formal, highlight sector-specific knowledge (Amgen proof point)
- NGOs/think tanks: values-led, lead with FAO/Imperial proof points, show mission alignment

### Section 5 — Application Readiness

#### If strong role found (fit score ≥ 3.5):

1. Run full evaluation (Blocks A–G) per `modes/oferta.md` on the best-fit role
2. Generate report: `reports/{###}-{company-slug}-{YYYY-MM-DD}.md`
3. Generate tailored cover letter per `modes/coverletter.md`
4. Run quality check per `modes/quality.md` (score CV alignment + cover letter ≥ 7/10 before flagging as ready)
5. Write TSV to `batch/tracker-additions/{###}-{company-slug}.tsv` with:
   - Status: `Evaluated`
   - Closing date in notes if found
6. Run `node merge-tracker.mjs`

Print:
```
✅ APPLICATION READY
  Role: {title}
  Score: {X.X}/5
  Cover letter: drafted (quality score: {N}/10)
  Report: reports/{###}-{company-slug}-{date}.md
  Next: /career-ops apply when ready to submit
```

#### If no strong roles (all fit < 3.5) or no current openings:

1. Add to outreach tracker (`data/outreach-tracker.tsv`):
   ```
   {company}\t{contact_name}\t{contact_title}\t{linkedin_url}\t\t{today+14d}\tpending\tcompany-radar\tNo current openings. Speculative approach. Radar: {today+14d}.
   ```
2. Draft a speculative outreach message (use the format from Section 4, adapted to "I'm reaching out speculatively")
3. Note that a follow-up radar check should be set for 2 weeks

Print:
```
📡 NO CURRENT OPENINGS — added to cold outreach tracker
  Company: {company}
  Contact: {name} ({title})
  Radar check: {today + 14 days}
  Next: /career-ops outreach {company} to send the drafted message
```

---

## Report File

Save the full deep dive report to:

```
reports/company-{company-slug}-{YYYY-MM-DD}.md
```

Report structure:
```markdown
# Company Deep Dive: {Company Name} — {YYYY-MM-DD}

**Website:** {url}
**Careers:** {careers_url}
**Company score:** {X.X}/5 for Can's profile

---

## Overview
{Section 1 content}

## Open Roles
{Section 2 table + details}

## Fit Assessment
{Section 3 content}

## Outreach Intelligence
{Section 4 — contact + drafted message}

## Application Readiness
{Section 5 — status and next action}
```

---

## Error Handling

| Error | Action |
|-------|--------|
| Company not found via WebSearch | Ask user to confirm spelling or provide URL |
| Careers page 404 | WebSearch `"{company}" jobs OR careers 2026`; flag URL for portals.yml update |
| No roles found anywhere | Mark as "no current openings"; go to cold outreach path |
| JD text unavailable (paywalled ATS) | Score conservatively; note in report; still draft outreach |
| Contact not found on LinkedIn | Note "contact not identified"; still draft a generic message addressed to the hiring team |
