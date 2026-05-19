# Mode: coverletter — Personalised Cover Letter Generator

Generates a 250–300 word cover letter tailored to the role and company, then scores the full application package using the quality rubric. Flags anything below 7.0/10 for revision before the application can be marked ready.

---

## Trigger detection

| Invocation | Action |
|---|---|
| `/career-ops coverletter` | Prompt: "Paste the JD (or give report number) and the path to your tailored CV." |
| `/career-ops coverletter {company}` | Auto-resolve JD from most recent report; auto-resolve CV from output/ |
| `/career-ops coverletter {company} {role}` | Direct resolution of both |
| `/career-ops coverletter {report number}` | Read JD from that report; resolve CV by company slug |

---

## Input resolution

Read these before generating anything. **Never hardcode Can's metrics — always read from cv.md.**

**Input 1 — Job Description**

| If user provides... | Action |
|---|---|
| Report number (e.g. `014`) | Read `reports/014-*.md` — Block A contains JD keywords and requirements |
| Company name only | Search `reports/` for most recent report matching that company |
| URL | WebFetch the URL |
| Pasted text | Use as-is |

**Input 2 — Tailored CV**

| If user provides... | Action |
|---|---|
| File path | Read the file |
| Company name only | Search `output/` for `cv-{company-slug}-*.html` or `*.pdf` |
| Pasted text | Use as-is |
| Nothing found | Ask: "I need the tailored CV for this role — paste the text or provide the file path." |

**Also read:**
- `cv.md` — all proof points with exact metrics
- `modes/_profile.md` — archetypes, comp targets, negotiation tone
- `config/profile.yml` — graduation date, visa status, contact info
- `reports/{matching}.md` — Block B gaps (for D5 quality scoring and gap mitigation in closing)

---

## Step 1 — Company research

Before writing a single word, run targeted research to find a genuine hook. Generic openers fail the D4 scoring check.

**WebSearch queries (run 2–3, stop when you have a usable hook):**
- `"{company}" recent publication OR methodology OR case study {current year}`
- `"{company}" HEOR OR "market access" OR "health economics" what they do` (adapt to sector)
- `"{company}" news OR expansion OR launch {current year}`
- `"{company}" clients OR therapeutic areas OR practice areas`

**What to extract:**
- One specific, verifiable fact about their work: a named methodology, a specific therapeutic area they're known for, a recent publication, a client type, a named product or service
- The salutation target: search for hiring manager, head of team, or graduate recruiter name on LinkedIn or the careers page. Use "Dear {Name}" if found. Fall back to "Dear Hiring Team" — never "Dear Sir/Madam" or "To Whom It May Concern"

**Hook test:** If the hook sentence could be used for any company in the same sector, it fails. It must be specific to this company.

---

## Step 2 — Role type classification

Classify before writing. This drives paragraph 2 (primary proof point selection).

| Role type | Primary proof point | Secondary proof point |
|---|---|---|
| **HEOR / Health Economics** | Amgen Coverage & Pricing — IRA analysis, Medicare Part D, payer evidence, [read metrics from cv.md] | Imperial MSc health economics modules + HTA coursework |
| **Consulting / Strategy** | EY Strategy Consulting — financial modelling, €2.3B investment, 360° frameworks, [read metrics] | Bruin Group Consulting — team leadership, go-to-market, client delivery |
| **Market Access / Pharma** | Amgen Coverage & Pricing — coverage scenario framework, $28.2B portfolio, cross-functional delivery | Imperial health economics + EY quantitative modelling |
| **Policy / Think Tank / NGO** | FAO UN Ankara — UN resilience programme, ~3,000 jobs, Chief Advisor of President of Turkey | Imperial health policy modules + Evidence for Policy module |
| **Data / Analytics** | Amgen — 20+ asset analysis, R/Python applied to cross-asset data | EY — 1,500+ data points, demand forecasting model |
| **Default (mixed)** | EY + Amgen combined narrative | Imperial MSc as bridge |

Read all metrics from `cv.md`. Do not approximate or round numbers.

---

## Step 3 — Generate the cover letter

**Hard rules — violations will fail the quality check:**

Banned phrases (automatic D4 penalty, -0.25 each):
- "I am writing to express my interest in"
- "I am writing to apply"
- "I am passionate about"
- "I am excited about"
- "I am thrilled to"
- "proven track record"
- "results-oriented"
- "strong communicator"
- "dynamic team player"
- Generic closing without a specific ask: "I look forward to hearing from you" as a standalone sentence

Required elements (D4 positive signals, +0.25 each):
- Company name appears ≥ 2 times in the body
- Opening hook references something specific and verifiable from Step 1
- At least one metric from Can's CV (exact figure from cv.md)
- Graduation date (August 2026) mentioned naturally
- Visa note: mention Graduate Route visa eligibility if role requires UK right to work
- Closing contains a specific call to action tied to the role

**Word limit:** 250–300 words. Count before finalising. If outside range: trim/expand before proceeding. Do not sacrifice a specific detail to hit the count — cut filler instead.

### Cover letter structure

```
{Date — YYYY-MM-DD format, right-aligned if formatting allows}

{Company Name}
{City if known}

Dear {Hiring Manager Name} / Dear Hiring Team,

[OPENING HOOK — 1 sentence]
Not "I am writing to apply." Open with the specific thing you found in Step 1.
Pattern: "{Company}'s [specific work/methodology/publication/client type] is precisely what drew me to this role."
Or: "Your recent [publication/expansion/project] on [topic] reflects exactly the kind of [problem/question] I have been working on at [Amgen/Imperial/EY]."

[PARAGRAPH 1 — Why this role, 3 sentences, ~60 words]
Connect Can's background arc to their specific need. Use language from the JD.
Include graduation date here: "Graduating from Imperial Business School in August 2026 with an MSc in Global Health Management..."
Reference one JD requirement by name — not generic, not paraphrased into vagueness.

[PARAGRAPH 2 — Primary proof point, 3–4 sentences, ~80 words]
The single strongest experience for this role type (see Step 2 classification).
Lead with a metric. Connect it to what they need.
Pattern: "At [Company], I [action with metric], which [outcome relevant to their work]."
Add Imperial MSc as supporting evidence for HEOR/policy roles; EY for consulting.

[PARAGRAPH 3 — Second proof point / breadth, 2–3 sentences, ~55 words]
Different experience from P2. Shows range — not repetition.
One metric. One connection to the role.

[CLOSING — 2–3 sentences, ~45 words]
Specific ask, not generic. Reference the role or something about their process.
Pattern: "I would welcome the opportunity to discuss how my [specific thing from P2 or P3] could contribute to [company's named work]. I am available at your convenience — please find my CV attached."
Visa note if relevant: "I am eligible to work in the UK under the Graduate Route visa, available upon completing my degree in August 2026."

Yours sincerely,

Can Ustertuna
[email from config/profile.yml]
[LinkedIn URL from config/profile.yml]
```

---

## Step 4 — Inline quality scoring

After generating the letter, apply the full quality rubric from `modes/quality.md` to the package (JD + tailored CV + generated cover letter). You have all three in scope — score all five dimensions now without a separate invocation.

Run all five dimensions. Show working for each.

**D1 Keyword Match Rate (0–2):** Extract 20–30 JD keywords. Check weighted presence in tailored CV (Summary 3×, first bullets 2×, Skills 2×, other 1×). Score per quality.md rubric.

**D2 Proof Point Relevance (0–2.5):** Is the primary proof point (per role type classification) in the CV Summary and leading bullet? Are metrics present? Vocabulary matched to JD?

**D3 ATS Compatibility (0–2):** Check tailored CV for hard blockers (tables, header-only content, non-standard headers, image text, multi-column, special characters) and soft checks (JD keywords in Summary, title mirror, Skills section, format).

**D4 Cover Letter Personalisation (0–2):** Apply penalty/bonus triggers from quality.md to the generated letter. Count penalties and bonuses explicitly.

**D5 Gap Mitigation (0–1.5):** If evaluation report exists, read Block B gaps. Check whether gaps are addressed in CV or closing paragraph of CL. Score per quality.md rubric.

Output the full quality report block:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
QUALITY SCORE — {Company} — {Role}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  D1  Keyword Match Rate        {X.X}/2.0
  D2  Proof Point Relevance     {X.X}/2.5
  D3  ATS Compatibility         {X.X}/2.0
  D4  Cover Letter              {X.X}/2.0
  D5  Gap Mitigation            {X.X}/1.5
  ─────────────────────────────────────────
  TOTAL                         {X.X}/10.0

VERDICT: {READY TO SUBMIT | NEEDS WORK | DO NOT SEND}
```

---

## Step 5 — Threshold check and revision loop

**If total score ≥ 7.0:** Print the letter and quality report. Mark it ready. Proceed to Step 6 (save + tracker).

**If total score < 7.0:**

```
⚠️  BELOW THRESHOLD — {X.X}/10.0
This cover letter is not ready to submit. Fix the following before marking the application ready:

[List the specific penalty triggers found in D4 — exact phrases, exact fixes]
[List the highest-impact improvements across D1–D5 — max 3 items]
```

Then ask: "Want me to revise the cover letter now incorporating these fixes? [yes/no]"

- If **yes**: re-generate the letter with all flagged issues fixed. Re-score. If still below 7.0, show the delta and repeat up to one more time. If still failing after two revisions, output the best version and note: "Maximum revisions reached. Manual review required."
- If **no**: save the draft with `[DRAFT - BELOW THRESHOLD]` prefix in the filename. Do NOT update the tracker as ready.

**Score escalation** — if D4 < 1.0 (cover letter is fundamentally generic):
Print a separate `DO NOT SEND` verdict for the CL specifically, even if overall score is ≥ 7.0 on CV strength alone. A poor cover letter undermines a strong CV at analyst level.

---

## Step 6 — Save and tracker update

**Save the cover letter** to:
```
output/{company-slug}-{role-slug}-coverletter.md
```

File format:
```markdown
# Cover Letter: {Company} — {Role}
**Generated:** {YYYY-MM-DD}
**Quality score:** {X.X}/10 — {VERDICT}
**Word count:** {N}

---

{cover letter text — plain prose, no markdown headers within the body}
```

**Update applications.md** (if a matching tracker row exists):
- Append ` | CL: output/{company-slug}-{role-slug}-coverletter.md ({X.X}/10)` to the Notes cell
- If score ≥ 7.0: do not change status (user decides when to mark Applied)
- If score < 7.0 and user declined revision: append ` | CL NEEDS WORK` to Notes

Print:
```
✅ Saved → output/{company-slug}-{role-slug}-coverletter.md
```

---

## Re-run behaviour

If the user re-runs coverletter for the same company+role:
1. Check if `output/{company-slug}-{role-slug}-coverletter.md` already exists
2. If yes: "A cover letter already exists for {company} — {role} (score: {X.X}/10, generated {date}). Overwrite with a new version? [yes/no]"
3. If overwriting: archive the old version as `output/{company-slug}-{role-slug}-coverletter-v{N}.md` before writing the new one

---

## Output format — full response

Present in this order:

1. **Research summary** (2–3 bullet points from Step 1 — what hook you found and why)
2. **Cover letter** (full text, formatted for copy-paste)
3. **Quality report** (full scoring block from Step 4)
4. **Verdict + next steps** (threshold check from Step 5)
5. Save confirmation

---

## Rules

- **NEVER use banned phrases.** Rewrite until they are gone — do not soften them or partially include them.
- **NEVER hardcode metrics.** Read all numbers from `cv.md` at generation time.
- **NEVER exceed 300 words.** Count precisely. Cut filler, not specifics.
- **NEVER skip the research step.** A hook without research is a generic hook. Do Step 1 first.
- **DO include graduation date** (August 2026) and visa eligibility where relevant — these reduce recruiter uncertainty and are D4 positive signals.
- **DO match tone to company type**: formal for pharma/MBB, direct for HEOR boutiques, warmer for NGOs/think tanks, sharp and data-led for consulting.
- Generate in the language of the JD (EN default). Do not translate unless the JD is in another language.
