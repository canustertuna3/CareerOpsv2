# Mode: linkedin — LinkedIn Profile Audit & Optimisation

Scrapes and analyses the candidate's public LinkedIn profile, cross-references it against target role archetypes and real JD keywords, and produces a scored audit with specific rewrite suggestions and a quick-win list.

---

## Trigger and input resolution

Invoked as:
- `/career-ops linkedin` — use `config/profile.yml` → `candidate.linkedin` as the URL
- `/career-ops linkedin {URL}` — use the provided URL
- `/career-ops linkedin {profile slug}` — prepend `https://www.linkedin.com/in/`

---

## Sources of truth — read before executing

- `config/profile.yml` → `candidate.linkedin`, `candidate.full_name`, `target_roles`
- `modes/_profile.md` → archetypes, proof points, exit narrative, adaptive framing
- `cv.md` → canonical experience, metrics, skills — the ground truth for what *should* be on LinkedIn
- `data/applications.md` → (optional) check if any roles have been applied to — note which companies are priority so keywords from their JDs get extra weight

---

## Step 1 — Scrape the LinkedIn profile

### Attempt 1: WebFetch

```
WebFetch: {linkedin_url}
```

**Parse from the HTML:**
- `og:title` or `<h1>` → headline
- `.pv-text-details__left-panel` or `.profile-section-card` → summary/about
- `.experience-section` → each role (title, company, dates, description bullets)
- `.skills-section` → skills list
- `.education-section` → education
- `.languages-section` → languages
- `<meta name="description">` → often contains a condensed summary

### Attempt 2: If WebFetch is blocked (403, empty body, login redirect)

Run these WebSearch queries to reconstruct public-facing content:
```
site:linkedin.com/in/{slug} "{full_name}"
"{full_name}" linkedin "health economics" OR "Imperial" OR "Amgen" OR "EY"
cache:linkedin.com/in/{slug}
```

Use Google's search snippet for the profile (often shows headline + first 2 lines of summary).

### Attempt 3: Fallback to cv.md

If LinkedIn is fully inaccessible, use `cv.md` as the primary content source and flag each section:
> `[Note: LinkedIn inaccessible — this audit uses cv.md as a proxy for LinkedIn content. Check that cv.md reflects your actual LinkedIn profile before actioning recommendations.]`

### Normalise scraped content into:

```
profile.headline     = {string}
profile.summary      = {string or null}
profile.experience   = [{title, company, dates, bullets[]}, ...]
profile.skills       = [{name, endorsed: bool}, ...]
profile.education    = [{degree, institution, dates}, ...]
profile.languages    = [{language, level}, ...]
profile.has_photo    = {bool — infer from page structure or og:image}
profile.has_banner   = {bool}
profile.featured     = {bool — section present?}
profile.connections  = {string — "500+" or similar if visible}
```

---

## Step 2 — Build the target JD keyword corpus

Run 6 WebSearch queries to fetch sample JDs matching Can's primary target roles. Extract high-frequency meaningful terms.

```
"health economist" analyst London 2026 site:linkedin.com/jobs
"HEOR analyst" London 2026 site:linkedin.com/jobs
"market access analyst" London 2026 site:linkedin.com/jobs
"health policy analyst" London 2026 site:linkedin.com/jobs
"management consultant" graduate "health" OR "life sciences" London 2026
"strategy analyst" healthcare OR pharma London 2026 site:linkedin.com/jobs
```

For each result, WebFetch the JD URL and extract meaningful keywords. Focus on:
- Technical skills and tools (R, Python, Stata, Excel, health economics models, NICE, HTA)
- Methodologies (cost-effectiveness, budget impact modelling, systematic review, RWE, CEA, BIA)
- Role-specific nouns (formulary, reimbursement, payer, market access, dossier, HTA submission)
- Soft skills phrasing ("stakeholder communication", "translating evidence", "client delivery")
- Qualifications phrasing ("health economics degree", "life sciences background", "MSc")

**Dedup and rank by frequency across all JDs.** Produce a ranked list of the top 40 target keywords.

**Core priority keywords** (always include regardless of JD corpus — these are high-signal terms for Can's roles):

```
health economics, health economist, HEOR, market access, HTA, NICE, health technology assessment,
cost-effectiveness, budget impact, pharmacoeconomics, real world evidence, RWE, outcomes research,
payer strategy, reimbursement, formulary, market access strategy, value dossier, global value dossier,
health policy, NHS, drug pricing, IRA, Medicare, Medicaid, health analytics, population health,
R programming, Python, Stata, Excel modelling, financial modelling, data analysis,
consulting, management consulting, strategy, client delivery, stakeholder management,
life sciences, pharmaceutical, biotech, global health, international development,
Imperial, MSc, graduate analyst, econometrics, quantitative analysis
```

---

## Step 3 — Run the audit

### SECTION 1: Headline Analysis

**Current headline:** `{profile.headline}`

**Analyse:**
1. Does it contain at least 1 target role keyword from the priority list?
2. Does it communicate seniority level (graduate/analyst/associate)?
3. Does it communicate sector (health, life sciences, consulting)?
4. Character count — LinkedIn shows ~220 chars; is it using the space?
5. Does it lead with value or identity? (Value-led headlines perform better in search)

**Missing keywords:** list any priority keywords that would fit naturally in a headline and are absent.

**Score: /2**
- 2.0 — Keyword-rich, clear identity, sector-specific, seniority clear
- 1.5 — Some keywords, but generic phrasing dilutes impact
- 1.0 — Title only, no sector/specialisation signal
- 0.5 — Vague or role-agnostic (e.g. "Student at Imperial" with no sector)
- 0.0 — Missing or placeholder

**3 alternative headline options** — ranked by estimated recruiter search impact:

Format each as: `Option {N} [{strategy}]: "{headline text}" — {why it works}`

Strategies to use (one per option):
1. **Role-first + proof point**: lead with target role title, add most credible proof point in brackets
2. **Sector + expertise**: lead with sector, add core skills and seniority
3. **Outcome-led**: what you produce/deliver, not just who you are — uses action nouns

Each headline must:
- Be ≤220 characters
- Contain ≥2 priority keywords
- Not use the word "passionate" or "motivated"
- Not start with "I am" or "A"

---

### SECTION 2: Summary / About Section

**Current summary:** `{profile.summary or "(not set)"}`

**Analyse:**
1. Is it present? (Missing = automatic deduction)
2. First 2 lines — do they hook a recruiter skimming? (LinkedIn collapses after ~300 chars without "see more")
3. Does it state the candidate's target role clearly?
4. Does it include at least 2 concrete proof points with metrics?
5. Does it name-drop 2+ recognisable organisations (Amgen, EY, Imperial, FAO)?
6. Does it include a call to action or contact invitation?
7. Does it contain priority keywords? (Count matches against top-40 corpus)
8. Is it written in first person? (Third person is outdated on LinkedIn)

**Missing proof points:** which of Can's hero metrics (from cv.md) are absent from the summary?

**Score: /2**
- 2.0 — Hook in first 2 lines, ≥3 proof points with metrics, ≥3 priority keywords, clear target role, CTA
- 1.5 — Present and substantive but missing metrics or keyword density is low
- 1.0 — Generic ("I am a motivated graduate seeking opportunities in...") — no differentiation
- 0.5 — Present but very short (<3 sentences) or pure CV repetition
- 0.0 — Not set

**Rewritten summary:**

Write a replacement summary (≤2,000 chars — LinkedIn limit) optimised for Can's target roles:

Structure:
```
[Hook — 1–2 sentences: what Can does + most impressive proof point]

[Expertise paragraph — 3–4 sentences covering: Imperial MSc + Amgen + EY — the core three. Include 4–6 priority keywords naturally.]

[Differentiator — 1–2 sentences: what makes Can different from other graduates applying to these roles. Reference the breadth: pharma + consulting + international development.]

[Skills signal — 1 sentence listing top tools/methods: R, Python, Stata, health economics modelling, cost-effectiveness analysis, HTA.]

[Closing / CTA — 1 sentence: graduation timeline + openness to connecting]
```

Label the rewritten version as: `--- REWRITTEN SUMMARY ---`

---

### SECTION 3: Experience Section

For each role in `profile.experience`, run the following analysis:

```
ROLE: {title} @ {company} ({dates})
Status: Well described / Underdeveloped / Missing entirely
Bullet count: {N} (optimal: 3–5)
Priority keywords present: {list}
Missing keywords for this role: {list}
Specific improvements: {bulleted list of edits}
```

**Depth classification:**
- **Well described**: 3–5 bullets, at least 1 metric, 2+ priority keywords
- **Underdeveloped**: present but <3 bullets, no metrics, or generic language
- **Missing**: role exists in cv.md but not on LinkedIn profile

**Key roles to evaluate (from cv.md):**

For each role, apply the role-specific framing from `modes/_profile.md` → Adaptive Framing:

**Amgen (Coverage & Pricing Intern):**
Keywords that should appear: market access, drug pricing, Medicare Part D, formulary, reimbursement, IRA, coverage, payer strategy, pharmaceutical, cross-functional, health economics
Missing flag if absent: "Amgen Medicare Part D coverage analysis" or any quantified impact

**EY (Strategy Intern):**
Keywords that should appear: strategy consulting, financial modelling, market analysis, stakeholder management, client delivery, Big 4, consulting, 360° analysis, demand forecast
Missing flag if absent: any quantified output (e.g., "€2.3B" or equivalent)

**FAO (United Nations):**
Keywords that should appear: international development, global health, programme management, policy, cross-government, multilateral, NGO, United Nations
Missing flag if absent: scale metric (~3,000 beneficiaries or equivalent)

**Bruin Group / Other consulting:**
Keywords that should appear: consulting, project management, client advisory, analysis, delivery
Flag if completely absent from LinkedIn when in cv.md

**Imperial MSc (in Education section):**
Check that modules are listed or summarised: health economics, population health analytics, global health management, health policy, health financing, quantitative methods
Flag if education entry just says "MSc Global Health Management" with no module/dissertation context

**For each underdeveloped role, rewrite 2–3 improved bullets:**

Bullet format: `[Strong action verb] + [specific task/method] + [quantified outcome or scale]`

Examples of strong action verbs for Can's roles: analysed, modelled, evaluated, synthesised, designed, delivered, coordinated, advised, developed, translated, assessed

Do NOT use: "responsible for", "assisted with", "helped to", "worked on"

**Score: /2.5**
- 2.5 — All major roles well described, metrics in every role, 4+ priority keywords per Amgen/EY, education section has module detail
- 2.0 — Most roles described with some metrics, minor keyword gaps
- 1.5 — Mixed: some strong roles, 1–2 completely underdeveloped
- 1.0 — Majority underdeveloped, few/no metrics
- 0.5 — Bare-bones titles and dates only
- 0.0 — Experience section mostly or entirely missing

---

### SECTION 4: Skills Section

**Current skills:** `{profile.skills}`

**Analyse:**
1. How many skills are listed? (LinkedIn shows top 3 prominently — what are they?)
2. Which high-priority skills are missing from the target keyword corpus?
3. Which listed skills are low-signal for Can's target roles (e.g., "Microsoft Word") and should be deprioritised?
4. Which skills are endorsed (social proof) vs unendorsed?
5. Are the top 3 skills the right ones for recruiter search? (LinkedIn pins the first 3 by default unless reordered)

**Missing skills to add** (rank by frequency in target JDs):
List skills from the priority keyword corpus that are absent from profile.skills. Prioritise:
- Hard skills: R, Python, Stata, Excel, health economics, cost-effectiveness analysis, HTA, budget impact modelling, pharmacoeconomics, real world evidence, market access, NICE submissions, data analysis, financial modelling, econometrics
- Soft skills LinkedIn searches: stakeholder management, client management, project management, research, data visualisation, strategic analysis

**Reorder recommendation:** list the top 10 skills in priority order for recruiter search impact, with rationale.

**Endorsements note:** skills with ≥3 endorsements get a "skills endorsement" badge — flag any high-priority skill that is listed but unendorsed, and suggest Can ask 2–3 relevant connections to endorse it.

**Score: /1**
- 1.0 — ≥15 skills listed, top 3 are role-relevant, all hard skills present, minimal low-signal clutter
- 0.7 — Skills present but ordering suboptimal or 3–5 key skills missing
- 0.4 — Sparse (<10) or dominated by low-signal skills
- 0.0 — Skills section empty

---

### SECTION 5: Keyword Gap Analysis

**Goal:** identify the top 20 priority keywords that appear in target JDs but are ABSENT from the LinkedIn profile entirely — and specify exactly where to insert each one.

Build the full keyword gap list:
1. Take the top-40 corpus from Step 2
2. Check each keyword against all scraped profile text (headline + summary + all experience bullets + skills + education)
3. Mark each as: **Present** / **Absent** / **Weak** (mentioned but not prominently placed)

Output the top 20 absent/weak keywords in a table:

```
| Keyword | JD frequency | Where to insert | Suggested phrasing |
|---------|-------------|-----------------|-------------------|
| {term}  | {N JDs}     | {section/role}  | {example sentence or bullet} |
```

Insertion location guidance:
- If keyword is a hard skill → Skills section
- If keyword is a role methodology → most relevant experience bullet
- If keyword is sector/context term → Summary or headline
- If keyword is a qualification signal → Education section

**Score: /1.5**
- 1.5 — ≤5 high-priority keywords missing; profile is keyword-dense across all sections
- 1.0 — 6–12 priority keywords missing; headline and summary are keyword-rich but experience weak
- 0.5 — 13–20 priority keywords missing; significant SEO gaps
- 0.0 — >20 priority keywords missing; profile not optimised for ATS/search

---

### SECTION 6: Profile Completeness & Signals

Check:
- [ ] Profile photo present
- [ ] Custom banner image present
- [ ] Featured section present (showcasing report, project, or article)
- [ ] "Open to Work" frame — visible or hidden? (for active job search, should be set to "Recruiters only" to avoid stigma)
- [ ] 500+ connections
- [ ] At least 1 recommendation (received)
- [ ] At least 3 skills endorsements on priority skills
- [ ] Custom profile URL (linkedin.com/in/canustertuna — not default)
- [ ] Languages listed (Turkish, German, English)
- [ ] Education section complete with dates and descriptions

**Score: /1** (0.1 per completed item, 10 items)

---

## Step 4 — Overall Score and Priority Ranking

### Score summary

```
Section                        Score    Weight
──────────────────────────────────────────────
1. Headline                    {X}/2
2. Summary / About             {X}/2
3. Experience                  {X}/2.5
4. Skills                      {X}/1
5. Keyword gaps                {X}/1.5
6. Profile completeness        {X}/1
──────────────────────────────────────────────
TOTAL                          {X}/10
```

### Score interpretation

| Score | Label | Meaning |
|-------|-------|---------|
| 9–10 | **Elite** | Top 5% of profiles in your sector; minimal improvements needed |
| 7–8 | **Strong** | Well-optimised; targeted improvements will push into top 5% |
| 5–6 | **Average** | Functional but not standing out; missing keyword density and proof points |
| 3–4 | **Weak** | Significant gaps; recruiters searching for your role likely won't find you |
| 1–2 | **Critical** | Needs full rewrite; not competitive for your target roles |

### Estimated recruiter search impact

Based on keyword gaps and headline/summary analysis, estimate:
- Approximate increase in appearing in recruiter searches if all gaps addressed: `+X%` (use: 0–5 gaps = +15–25%, 6–12 = +30–50%, 13+ = +60–80%)
- State which 3 keywords if added to the headline alone would most increase search visibility

### Priority order of improvements by impact

Rank ALL identified improvements from highest to lowest impact on recruiter discovery:

```
1. [HEADLINE] {specific change} — impact: HIGH
2. [SUMMARY] {specific change} — impact: HIGH
3. [EXPERIENCE — Amgen] {specific change} — impact: HIGH
...
N. [COMPLETENESS] {specific change} — impact: LOW
```

---

## Step 5 — Quick-Win List

The 5 changes to make right now (each taking <5 minutes):

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
⚡ QUICK WINS — do these today
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. {Section: HEADLINE}
   Change: {current headline}
       → {recommended headline — Option 1 from Section 1}
   Why: {1-sentence reason}

2. {Section: SUMMARY}
   Change: Replace opening 2 lines with:
   "{first 2 lines of rewritten summary}"
   Why: {1-sentence reason}

3. {Section: SKILLS}
   Add these skills now: {comma-separated list of top 5 missing skills}
   Reorder top 3 to: {skill 1}, {skill 2}, {skill 3}

4. {Section: EXPERIENCE — highest priority role}
   Replace bullet: "{weak current bullet}"
           with: "{stronger rewrite}"
   Why: {1-sentence reason}

5. {Section: COMPLETENESS / KEYWORD}
   {single highest-impact completeness or keyword fix}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Estimated time: ~20 minutes total
Estimated search visibility increase: +{N}%
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## Step 6 — Save report

Write the full audit to:
```
reports/linkedin-audit-{YYYY-MM-DD}.md
```

Report structure:
```markdown
# LinkedIn Audit — {YYYY-MM-DD}
**Profile:** {linkedin_url}
**Overall score:** {X}/10 — {label}

---

## ⚡ Quick Wins (do these today)
{quick-win list from Step 5}

---

## Section 1: Headline
{full analysis + 3 alternatives}

## Section 2: Summary / About
{full analysis + rewritten summary}

## Section 3: Experience
{per-role analysis + bullet rewrites}

## Section 4: Skills
{gap list + reorder recommendation}

## Section 5: Keyword Gaps
{top-20 table}

## Section 6: Profile Completeness
{checklist}

---

## Score Summary
{score table}

## Priority Improvements (ranked)
{full priority list}
```

Print the quick-win list and score summary to the conversation. The full report is in the file.

---

## Error handling

| Error | Action |
|-------|--------|
| LinkedIn returns login wall / 403 | Run WebSearch fallback queries; use cv.md as proxy; flag in every section |
| Profile URL not in profile.yml | Ask: "What's your LinkedIn URL?" then proceed |
| Summary section not set | Score it 0; include "MISSING — add this first" in all summary recommendations |
| Profile is in a different language | Audit in English but note that LinkedIn language can be set per-viewer |
| JD WebFetch fails for keyword corpus | Use the hardcoded core priority keyword list; note corpus is smaller |
| cv.md and LinkedIn are significantly inconsistent | Flag the top 3 inconsistencies (date discrepancies, missing roles, metric mismatches) as a separate **Consistency Warning** block at the top of the report |
