# Mode: quality — Pre-Submission Application QA

Audits a complete application package (JD + tailored CV + cover letter) before submission. Returns a score /10, ATS red flags, specific line edits, and a clearance verdict.

---

## Trigger and input resolution

Invoked as: `/career-ops quality` or `/career-ops quality {company}` or `/career-ops quality {company} {role}`

### Input collection

Three inputs are required. Resolve them in this order:

**Input 1 — Job Description**

| If user provides... | Action |
|---|---|
| Report number (e.g. `014`) | Read `reports/014-*.md` — JD keywords and requirements are in Block B |
| Company name only | Search `reports/` for most recent report matching that company |
| URL | WebFetch the URL |
| Pasted text | Use as-is |

**Input 2 — Tailored CV**

| If user provides... | Action |
|---|---|
| File path (e.g. `output/cv-costello-medical-2026-05-18.pdf`) | Read the file |
| Company name only | Search `output/` for `cv-{company-slug}-*.html` or `*.pdf` |
| Pasted HTML | Use as-is |
| Nothing found | Ask user to paste CV text or provide path |

**Input 3 — Cover Letter**

| If user provides... | Action |
|---|---|
| Pasted text | Use as-is |
| File path | Read the file |
| Not provided | Proceed but flag `MISSING COVER LETTER` as a red flag in the report; score the CL dimension at 0 |

**If any required input cannot be resolved**, ask once: "I need [JD / tailored CV / cover letter] — please paste the text or give me the file path."

Also read before scoring:
- `cv.md` — canonical CV for proof point verification
- `modes/_profile.md` — candidate archetypes, known gaps, key proof points
- `data/applications.md` — to find the matching tracker row for the score update

---

## Scoring rubric — 10 points total

Run all five dimensions. Show working for each (what you checked, what you found).

---

### Dimension 1 — Keyword Match Rate (0–2 pts)

**What to check:**
1. Extract 20–30 meaningful keywords from the JD: role-specific nouns, technical skills, sector terms, methodology names, tool names, required competencies. Exclude stop words and generic adjectives.
2. For each keyword, check if it appears (or a close synonym) in the CV — weighted by location:
   - **Summary / Professional Summary**: 3× weight (highest ATS impact)
   - **First bullet of each role**: 2× weight
   - **Skills / Competencies section**: 2× weight
   - **Other bullets, education**: 1× weight
3. Calculate weighted coverage score.

**Scoring:**
| Coverage | Points |
|---|---|
| ≥ 80% of top-20 JD keywords present in high-weight positions | 2.0 |
| 60–79% | 1.5 |
| 40–59% | 1.0 |
| < 40% | 0.5 |

**Output:** List top 5 missing keywords and where they should be inserted.

---

### Dimension 2 — Proof Point Relevance (0–2.5 pts)

**What to check:**

Identify which of Can's three key experiences is most relevant to this role:
- **Amgen Coverage & Pricing**: IRA drug pricing, Medicare Part D, market access, payer evidence, 20+ assets — primary proof point for HEOR, market access, pharma roles
- **EY Strategy Consulting**: financial modelling, €2.3B investment plan, 360° frameworks, cross-sector delivery — primary for consulting, strategy, general analyst roles
- **FAO UN Ankara**: programme management, ~3,000 jobs, cross-government collaboration, Turkish — primary for global health, NGO, policy roles

Imperial MSc evidence: health economics, HTA, population health analytics, evidence for policy — supporting proof point for all roles.

Then check the tailored CV:
- Is the most relevant experience in the **Summary** (explicit mention with metric)?
- Is it in the **first bullet** of that role (not buried in bullet 3 or 4)?
- Are the metrics present (read actual numbers from `cv.md` — never assume)?
- Is the framing language close to the JD's vocabulary (e.g., JD says "drug pricing" → CV says "coverage and pricing" → flag for alignment)?

**Scoring:**
| Signal | Points |
|---|---|
| Primary proof point is in Summary + leading bullet, metrics present, vocabulary matched | 2.5 |
| Primary proof point featured but not in Summary or missing metric | 2.0 |
| Primary proof point mentioned but not prominently positioned | 1.5 |
| Wrong proof point emphasised for this role type | 1.0 |
| Generic CV, no tailoring evident | 0.5 |

**Output:** Identify the most relevant proof point, confirm its position, flag if it needs to be moved or reworded.

---

### Dimension 3 — ATS Compatibility (0–2 pts)

**What to check:**

Hard blockers (each deducts 0.5, minimum 0):
- [ ] Tables in CV body (ATS cannot parse table cells reliably)
- [ ] Critical contact info or section content in header/footer only (many ATS strip these)
- [ ] Non-standard section headers (e.g. "My Journey" instead of "Work Experience")
- [ ] Text embedded in images or SVG (invisible to ATS)
- [ ] Multiple columns / sidebars (ATS reads left-to-right, single flow)
- [ ] Special characters in critical fields (smart quotes in role titles, em-dashes in contact info)

Soft checks (each deducts 0.25 if missing):
- [ ] Top 5 JD keywords appear in Professional Summary
- [ ] Role title in CV matches or closely mirrors JD title
- [ ] Skills section exists with explicit keyword list
- [ ] File format appropriate (HTML→PDF via generate-pdf.mjs = good; Word = flag)

**Scoring:**
| State | Points |
|---|---|
| No hard blockers, all soft checks pass | 2.0 |
| No hard blockers, 1–2 soft checks fail | 1.75 |
| 1 hard blocker | 1.5 |
| 2 hard blockers | 1.0 |
| 3+ hard blockers | 0.5 |

**Output:** List every blocker found with exact location (e.g., "Table detected in Work Experience section — replace with bullet list"). List any soft check failures.

---

### Dimension 4 — Cover Letter Personalisation (0–2 pts)

If no cover letter was provided: score = 0, add `MISSING COVER LETTER` to red flags, and note: "A cover letter can meaningfully differentiate applications at analyst level — especially at boutique HEOR firms and consulting practices where they assess written communication."

**What to check:**

Penalty triggers (each deducts 0.25):
- Contains "I am writing to express my interest in" or "I am writing to apply"
- Contains "I am passionate about" or "I am excited about"
- Contains "proven track record" / "results-oriented" / "strong communicator"
- Company name appears fewer than 2 times
- No specific reference to a role requirement, publication, methodology, product, or client type from the company
- Closing is generic ("I look forward to hearing from you" with nothing else)

Positive signals (each adds 0.25, up to the max):
- References something specific from the company website, a recent publication, or a known methodology
- Connects Can's specific experience (with metric) directly to a stated JD requirement
- Contains a sentence only Can could write (specific to their Amgen/EY/FAO background)
- Mentions graduation date and visa path clearly (reduces recruiter uncertainty)
- Closing includes a specific call to action tied to the role

**Scoring:**
| Personalisation level | Points |
|---|---|
| Highly specific, no generic phrases, unique angle present | 2.0 |
| Mostly specific with minor generic elements | 1.5 |
| Some role-specific content but structurally generic | 1.0 |
| Generic cover letter, company name swapped in | 0.5 |
| Not provided | 0 |

**Output:** Quote each generic phrase found with a suggested replacement. Identify the single strongest sentence in the CL and flag what's missing.

---

### Dimension 5 — Gap Mitigation (0–1.5 pts)

**What to check:**

1. From the evaluation report (Block B Gaps section) or inferred from JD vs CV, identify the top 2–3 gaps: skills, experience, or seniority mismatches.
2. Check whether the tailored CV or cover letter addresses each gap:
   - **Reframed adjacent experience**: e.g., "no cost-effectiveness modelling" → does CV mention economic modelling broadly + does CL say "currently building HTA skills via Imperial module X"?
   - **Acknowledged and offset**: e.g., "no 2 years required experience" → does the application lean into the Amgen internship as accelerated real-world exposure?
   - **Ignored**: gap is real and the application pretends it doesn't exist

**Scoring:**
| Gap handling | Points |
|---|---|
| All top-2 gaps either reframed with adjacent evidence OR proactively addressed in CL | 1.5 |
| One gap addressed, one ignored | 1.0 |
| Gaps not addressed but role is a strong fit so gaps are minor | 1.0 |
| Major gap ignored with no mitigation strategy visible | 0.5 |
| Cannot assess — no report and no JD gap analysis available | 1.0 (neutral) |

**Output:** Name each gap, state whether it is addressed, and provide a one-sentence mitigation if not.

---

## Output format

```
╔═══════════════════════════════════════════════════════╗
║  APPLICATION QUALITY REPORT                           ║
║  {Company} — {Role}                                   ║
║  Assessed: {YYYY-MM-DD}                               ║
╚═══════════════════════════════════════════════════════╝

OVERALL SCORE: {X.X}/10  →  {VERDICT}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
DIMENSION SCORES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  D1  Keyword Match Rate        {X.X}/2.0   ████████░░
  D2  Proof Point Relevance     {X.X}/2.5   ████████░░
  D3  ATS Compatibility         {X.X}/2.0   ██████████
  D4  Cover Letter              {X.X}/2.0   ████░░░░░░
  D5  Gap Mitigation            {X.X}/1.5   ██████░░░░
  ─────────────────────────────────────────
  TOTAL                         {X.X}/10.0

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
VERDICT: {READY TO SUBMIT | NEEDS WORK | DO NOT SEND}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
{Verdict rationale — 2–3 sentences. What's strong, what's blocking.}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🚨 RED FLAGS  ({N} found)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ✗ [ATS] {description — exact location}
  ✗ [CONTENT] {description — exact quote}
  ✗ [PROCESS] {description}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✏️  LINE EDITS  ({N} changes — highest impact first)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  [1] PRIORITY — {Document: CV / Cover Letter} — {Section}
  CURRENT:
    "{exact current text}"
  →  EDIT TO:
    "{exact replacement text}"
  WHY: {one line — keyword gap / wrong emphasis / generic phrase}

  [2] ...

  (Max 7 line edits. Prioritise by impact on score. Quote exact text — no vague suggestions.)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
MISSING KEYWORDS  (add to Summary + Skills)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  {keyword 1}  →  appears 0× in CV (in JD: N times)
  {keyword 2}  →  ...

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
GAP MITIGATION STATUS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Gap 1: {gap description}
    Status: {Addressed ✓ | Partially addressed ~ | Not addressed ✗}
    {One-sentence mitigation if not addressed}

  Gap 2: ...
```

---

## Verdict thresholds

| Score | Verdict | Meaning |
|---|---|---|
| 8.0–10.0 | **READY TO SUBMIT** | Strong package. Minor polish optional but not required. |
| 5.5–7.9 | **NEEDS WORK** | Specific fixes identified. Do not submit before addressing Priority line edits. |
| < 5.5 | **DO NOT SEND** | Fundamental issues (wrong proof points, ATS blockers, generic CL). Rework required. |

**Automatic DO NOT SEND regardless of score if:**
- 2+ hard ATS blockers detected
- Cover letter addresses the wrong company (copy-paste error — check company name appears correctly)
- Visa eligibility clause explicitly blocks Can (should have been caught at scan stage, but flag here too)

---

## Tracker update

After producing the quality report, update `data/applications.md`:

1. Find the row matching the company + role (case-insensitive partial match on both)
2. Prepend `Q:{score}/10 | ` to the existing Notes cell
3. Leave all other columns unchanged

Example — Notes before: `HEOR/HTA primary archetype; confirmed visa sponsorship; APPLY NOW`
Notes after: `Q:8.2/10 | HEOR/HTA primary archetype; confirmed visa sponsorship; APPLY NOW`

If the row is not found in applications.md, print a warning: "Could not find tracker entry for {company} — {role}. Update manually or run `/career-ops quality` again with the correct company name."

**Do NOT create a new tracker row.** Quality check is a pre-submission step, not a new evaluation.

---

## Re-run after edits

If the user makes the suggested edits and re-runs quality, compare the new score to the previous:

```
SCORE CHANGE: {prev}/10 → {new}/10  ({+/- delta})

{If improved}: {N} of {M} line edits applied. {remaining} remain.
{If unchanged}: {Which dimension didn't move and why.}
{If regressed}: {What changed negatively.}
```

---

## Quick mode

If user says "quick check" or passes `--quick`, skip the detailed dimension working and output only:
- Overall score
- Verdict
- Top 3 red flags
- Top 3 line edits

Full report on request.
