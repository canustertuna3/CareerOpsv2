# Mode: interview — Full Interview Prep Pack

Generates a complete, role-type-aware interview prep pack. Pulls the cached evaluation report so no research is wasted. Specialised branches for consulting case prep (HEOR/health practice) and health economics technical prep. Saves to `interview-prep/`.

---

## Trigger detection

| Invocation | Action |
|---|---|
| `/career-ops interview` | Prompt: "Which company and role?" then proceed |
| `/career-ops interview {company}` | Search tracker for most recent Interview-status row matching that company |
| `/career-ops interview {company} {role}` | Resolve directly |
| `/career-ops interview {report number}` | Read that report number directly |
| Status change to `Interview` in `data/applications.md` | Auto-trigger: extract company + role from the updated row |

**Auto-trigger detection:** If the user says "I have an interview at {company}" or "I got an interview for {role} at {company}" or edits applications.md to set status = `Interview`, treat it as an invocation with those company + role values.

---

## Input resolution

Read these files before generating anything. **Never hardcode metrics — read from cv.md every time.**

| File | What to extract |
|---|---|
| `data/applications.md` | Tracker row: score, report link, notes |
| `reports/{matching report}.md` | Full evaluation — Block A (JD), Block B (gaps), Block F (interview notes if any) |
| `cv.md` | All proof points with exact metrics |
| `interview-prep/story-bank.md` | Existing prepared STAR+R stories |
| `modes/_profile.md` | Archetypes, comp targets, location policy, negotiation scripts |
| `config/profile.yml` | Identity, graduation date, visa status |

If no evaluation report exists for this company+role, print a warning: "No evaluation report found — generating prep from JD only. Run `/career-ops oferta` first for a richer prep pack." Then proceed with whatever is available.

---

## Role type classification

Classify the role before generating. Classification drives Sections D and E.

**Consulting** — triggers Section D (case framework):
- McKinsey, BCG, Bain, EY-Parthenon, Deloitte, PwC, KPMG, Accenture, PA Consulting, L.E.K., Simon-Kucher, OC&C, Roland Berger, Kearney, Monitor Deloitte, Oliver Wyman, Marakon, Alvarez & Marsal, FTI Consulting, Charles River Associates, Cornerstone Research, Analysis Group (strategy team)
- Any JD containing: "case interview", "structured problem solving", "client engagement", "management consulting"

**HEOR / Health Economics** — triggers Section E (technical health economics prep):
- IQVIA, Costello Medical, FIECON, Maverex, Coreva Scientific, Lumanity, Analysis Group (HEOR team), OHE, Evidera, ICON, Parexel, RTI Health Solutions, Mtech Access, Petauri, BresMed, Delta Hat, Visible Analytics, PRECISIONheor, Maple Health Group
- Any JD containing: QALY, cost-effectiveness, HTA, NICE submission, budget impact model, systematic review, health utility, indirect treatment comparison, economic model

**Market Access / Pharma** — triggers modified Section E (payer/reimbursement focus):
- Amgen, AstraZeneca, Pfizer, GSK, Novartis, Roche, Sanofi, J&J, MSD, Bayer, Takeda, Lilly
- JD containing: reimbursement, payer strategy, launch strategy, market access, pricing, formulary

**Policy / Think Tank** — modified Section B (policy-framing questions):
- The Health Foundation, King's Fund, Nuffield Trust, RAND Europe, Resolution Foundation, OHE (policy side), NICE (policy roles), NHS England, DHSC, WHO, World Bank

**Default** — for roles that don't fit the above: generate Sections A, B, C, F, G only. Skip D and E.

---

## Section A — Company Deep-Dive

Run the following research and structure results under these headings. **Cite sources.**

**WebSearch queries (run before writing — do not fabricate):**
- `"{company}" what does it do site:linkedin.com`
- `"{company}" recent news 2025 2026`
- `"{company}" culture values employees site:glassdoor.com`
- `"{company}" leadership team OR executive team`
- `"{company}" challenges OR growth strategy OR expansion`
- `"{company}" health economics OR HEOR OR market access` (adapt to sector)

**Output structure:**

```markdown
## A — Company Deep-Dive

### What they actually do
{2–3 sentences: business model, revenue model, clients they serve, sector position. Not marketing copy.}

### Scale & presence
{Headcount, offices, revenue if public, London team size if findable}

### Recent moves (last 12 months)
{Bullet list: acquisitions, product launches, leadership changes, notable publications, press mentions. Source + date for each.}

### Culture signals
{What Glassdoor / LinkedIn reviews / their own careers page actually says. Quote specific phrases. Note: {N} reviews reviewed.}

### Key people
{2–3 people relevant to this hire: name, title, what they've published or said publicly. Source each.}

### Challenges they're facing
{1–3 real challenges visible from public sources: competitive pressures, regulatory shifts, market context. Frame these as "what the person in this role is being hired to help solve."}

### Why Can fits this moment
{1 paragraph: connect their challenges to Can's proof points. Be specific — not "Can has relevant experience" but "Can's Amgen scenario framework work directly addresses their need to..."}
```

---

## Section B — Role-Specific Questions

Extract requirements from the JD (Block A of the evaluation report, or re-read the JD if available). Generate two tracks.

### Track 1 — Behavioural questions

Map to the top 5 competencies visible in the JD. For each:

```markdown
**Q: {behavioural question}**
[source: inferred from JD requirement: "{exact JD phrase}"]

Can's angle: {Which proof point to use. Which specific metric or outcome to lead with. One sentence — not the full story.}
```

Always include these for analyst/graduate roles:
- "Tell me about yourself" — 90-second narrative (see Section C framing)
- "Why {company}?" — use Section A company intelligence
- "Why health economics / consulting / [sector]?"
- "Tell me about a time you worked with data to influence a decision"
- "Describe a situation where you had to communicate complex analysis to a non-technical audience"
- "Tell me about a time you worked across functions / with a difficult stakeholder"

### Track 2 — Technical / role-specific questions

Based on the JD archetype. Examples by type:

| Role type | Likely technical questions |
|---|---|
| HEOR Analyst | What is a QALY? Walk me through a cost-effectiveness analysis. What's NICE's ICER threshold? What's the difference between a decision tree and a Markov model? |
| Market Access | How does HTA differ across NICE, G-BA, and HAS? What factors drive reimbursement success? |
| Strategy Consulting | Market sizing (health sector). Profitability case. M&A synergies in pharma. |
| Health Policy | How would you evaluate the impact of a new NHS programme? What's the role of economic evidence in policy? |
| Data Analyst | Walk me through an analysis you've done in R or Python. How do you validate a statistical model? |

For each technical question, add: **Strong answer framing for Can:** one sentence on the angle to take given his background.

---

## Section C — STAR Story Mapping

Map Can's five proof points to this role's competency requirements. Read exact metrics from `cv.md` — never estimate.

### Can's core proof points (always read actual numbers from cv.md)

| # | Experience | Primary themes | Best for |
|---|---|---|---|
| 1 | **Amgen Coverage & Pricing** | Drug pricing, IRA analysis, Medicare Part D, payer strategy, cross-functional delivery | HEOR, market access, pharma, analytical rigour, stakeholder management |
| 2 | **EY Strategy Consulting** | Financial modelling, infrastructure investment, 360° frameworks, European delivery | Consulting, strategy, quantitative problem solving, client communication |
| 3 | **FAO UN Ankara** | Programme management, cross-government, refugee employment, policy impact | Global health, NGOs, policy, working in ambiguity, stakeholder complexity |
| 4 | **Bruin Group Consulting at UCLA** | Team leadership, go-to-market strategy, client advisory, event management | Leadership, teamwork, client delivery, entrepreneurial initiative |
| 5 | **Imperial MSc** | Health economics, HTA, population health analytics, evidence for policy | Health economics knowledge, commitment to the sector, academic rigour |

### Story mapping table

For each competency question likely in this interview, identify the best story:

```markdown
| Competency | Likely question | Best story | Key metric to mention | Fit |
|---|---|---|---|---|
| Analytical rigour | "Tell me about a complex analysis" | Amgen IRA analysis | [read from cv.md] | Strong |
| Impact / results | "Most impactful achievement" | Amgen / EY | [read from cv.md] | Strong |
| Stakeholder management | "Influencing without authority" | Amgen cross-functional | [read from cv.md] | Strong |
| Leadership | "Led a team through difficulty" | Bruin Group | Team of 10, [read from cv.md] | Strong |
| Communication | "Complex idea to non-expert" | Amgen / FAO | [read from cv.md] | Strong |
| Motivation / "why us" | "Why health economics?" | Imperial + Amgen combination | Joining dots narrative | N/A |
| Working across cultures | "International/diverse team" | FAO (Turkey, UN context) | ~3,000 jobs, [read from cv.md] | Strong |
| Data under pressure | "Time-constrained analysis" | EY demand model | 1,500+ data points, [read from cv.md] | Strong |
```

Add or remove rows based on the JD competencies identified in Section B.

### "Tell me about yourself" — 90-second script

Draft a customised narrative for this specific role. Structure:
1. **Hook** (5 sec): One sentence that frames the whole story for this audience.
2. **Background** (20 sec): UCLA Economics + Political Science — economic rigour, policy thinking.
3. **Proof point 1** (20 sec): Whichever experience is most relevant to this role (read from role type classification).
4. **Proof point 2** (15 sec): Supporting experience — brief.
5. **Now** (15 sec): Imperial MSc, graduating August 2026, seeking exactly this type of role.
6. **Why them** (15 sec): One specific thing about this company / role that connects.

Write the full script. Can reads it aloud before the interview.

### Gaps from evaluation report

Read Block B of the evaluation report. For each flagged gap:

```markdown
**Gap: {gap description}**
Mitigation: {How to frame this honestly — what adjacent experience exists, what Can is actively doing to close it}
If asked directly: "{Exact scripted response — honest, specific, forward-looking}"
```

---

## Section D — Consulting Case Prep [CONSULTING ROLES ONLY]

Skip this section entirely if the role is not consulting.

### Framework primer

For health practice cases, the issue tree typically runs:

```
Problem
├── Market / landscape
│   ├── Market size and growth
│   ├── Competitive dynamics
│   └── Regulatory environment
├── Client / company
│   ├── Business model and revenue
│   ├── Capabilities and constraints
│   └── Strategic position
├── Patient / payer
│   ├── Clinical value (efficacy, safety, burden of disease)
│   ├── Economic value (cost-effectiveness, budget impact)
│   └── Access pathway (HTA, formulary, reimbursement)
└── Recommendation
    ├── Prioritised options (with trade-offs)
    ├── Implementation sequencing
    └── Risks and mitigations
```

Key frameworks for health cases:
- **4Cs** (Customer, Company, Competition, Cost) — for market entry / pricing
- **MECE issue tree** — for diagnosis problems
- **Value chain** — for operational / provider problems
- **ICER / budget impact** — for payer strategy problems (relevant if you know health economics — use this to differentiate)

### Practice Case 1 — Pharma pricing strategy

**Prompt:** "A mid-size pharma company has developed a novel oral treatment for moderate-to-severe plaque psoriasis. It has completed Phase 3 trials showing superior efficacy to the current biologic standard of care, but at higher cost. Your client is preparing for UK launch. How would you approach their pricing and reimbursement strategy?"

**Expected structure:**
1. Clarify: disease burden, patient population size, treatment pathway, timeline to launch
2. Landscape: existing treatments (biologics, small molecules), NICE precedents for psoriasis, NHS budget
3. NICE strategy: value dossier, ICER calculation, threshold considerations, patient access scheme options
4. Pricing: net vs list price dynamics, managed entry agreements, international reference pricing implications
5. Recommendation: anchor to clinical differentiation, propose a net price range, flag key risks

**Can's edge:** Amgen drug pricing internship is directly applicable here — can reference the Medicare Part D scenario framework as an analogue for HTA-structured access decisions. Reference it naturally: "In my Amgen internship, we built scenario frameworks across [N] strategic pathways — a similar structure applies here."

### Practice Case 2 — Health system cost efficiency

**Prompt:** "A large NHS hospital trust has readmission rates 20% above the national average for heart failure patients. The Trust Board has asked your team to diagnose the problem and recommend cost-effective interventions within a constrained budget. How would you approach this?"

**Expected structure:**
1. Clarify: time horizon, budget envelope, data availability, definition of readmission (30-day? 90-day?)
2. Diagnose: hospital-side factors (discharge planning, patient education, medication reconciliation) vs. community-side factors (GP follow-up, social care, pharmacy)
3. Data: what to analyse — readmission records by ward/consultant/discharge pathway; patient complexity; social deprivation index
4. Interventions: evidence-based options (heart failure nurse, telehealth monitoring, care coordination); cost-effectiveness of each
5. Recommendation: triage by impact/cost, quick wins vs structural changes, KPIs to track

**Can's edge:** Imperial modules on health systems policy and population health analytics provide direct framing. Use EQ-5D / QALY language naturally when discussing patient outcomes — this signals health economics depth that a pure strategy candidate lacks.

### Case practice tips for this company

Research whether this firm uses McKinsey-style (hypothesis-led) or BCG-style (data-led) structuring. Tailor accordingly:
- **McKinsey / Bain style**: state hypothesis first, then test. "My hypothesis is X because Y — let me confirm with a few questions."
- **BCG / Deloitte style**: explore openly, then synthesise. "Before jumping to a hypothesis, I want to understand the data."

Ask at the start: "Do you have a preference for hypothesis-led or data-led structuring?" — signals awareness.

---

## Section E — HEOR / Health Economics Technical Prep [HEOR AND MARKET ACCESS ROLES ONLY]

Skip this section if the role is consulting, policy/think tank, or other (unless JD explicitly mentions health economics methods).

### Core concepts — know these cold

**QALY (Quality-Adjusted Life Year)**
- Definition: 1 year in perfect health = 1 QALY; death = 0 QALY
- Calculation: utility weight × time in that health state
- Utility measurement: EQ-5D-5L (preferred by NICE), SF-6D, HUI3, TTO, SG
- Why it matters: denominator of every cost-utility analysis submitted to NICE

**ICER (Incremental Cost-Effectiveness Ratio)**
- Formula: (Cost_new − Cost_comparator) / (QALY_new − QALY_comparator)
- NICE thresholds: £20,000–£30,000/QALY (standard); up to £50,000/QALY for end-of-life criteria (≤24 months median survival, ≥3 month survival gain)
- Highly Specialised Technologies (HST): up to £100,000/QALY and beyond for ultra-rare diseases
- ICER above threshold: company usually offers a patient access scheme (PAS) — simple discount, complex arrangement, or outcomes-based

**Types of economic analysis**
| Type | When used | Outcome measure |
|---|---|---|
| Cost-utility analysis (CUA) | Most HTA submissions | QALY |
| Cost-effectiveness analysis (CEA) | When QALYs aren't appropriate | Natural unit (e.g., life-years, events avoided) |
| Cost-minimisation analysis (CMA) | When outcomes are equivalent | Cost only |
| Cost-benefit analysis (CBA) | Rarely in HTA; more in public health | Monetary value of outcomes |

**Decision models**
- **Decision tree**: short time horizon, no recurring events, simple pathways
- **Markov model**: chronic disease, recurring states, longer time horizon; states defined by health status; cycle length (e.g., monthly or annual)
- **Partitioned survival model**: common in oncology HTA; uses survival curves directly (OS, PFS) rather than state transitions

**Uncertainty analysis**
- **One-way DSA**: vary one parameter at a time; tornado diagram
- **PSA (Probabilistic Sensitivity Analysis)**: simultaneously vary all parameters across distributions; cost-effectiveness plane; CEAC (Cost-Effectiveness Acceptability Curve)
- **Scenario analysis**: alternative structural assumptions (e.g., different comparator, time horizon, discount rate)

**NICE appraisal types**
- **STA (Single Technology Appraisal)**: most common; one technology vs. comparators
- **MTA (Multiple Technology Appraisal)**: multiple technologies in same appraisal; uses NMA
- **Highly Specialised Technologies (HST)**: ultra-rare diseases; different committee, higher threshold
- **Managed Access Agreement (MAA)**: conditional reimbursement with outcome collection

**Evidence synthesis**
- Systematic review → indirect treatment comparison (ITC) when no head-to-head evidence
- Network meta-analysis (NMA): synthesises evidence from multiple trials in a network; used in MTA
- NICE DSU Technical Support Documents (TSDs) define methodology standards

**Budget Impact Analysis (BIA)**
- Separate from cost-effectiveness; financial perspective of payer (NHS England, ICB)
- Horizon: typically 3–5 years
- Shows: uptake assumptions, market share shift, annual cost to NHS
- NICE uses BIA alongside ICER for coverage decisions

### Likely technical interview questions for HEOR roles

- "Walk me through how NICE evaluates a new cancer drug."
- "What's the difference between a decision tree and a Markov model? When would you use each?"
- "How would you calculate an ICER?"
- "What is the EQ-5D and why does NICE prefer it?"
- "What is a PSA and what does a CEAC show?"
- "What's an indirect treatment comparison? When do you need one?"
- "What is a patient access scheme and why do companies offer them?"
- "How does HTA in Germany (G-BA / AMNOG) differ from NICE?"
- "What is a budget impact analysis and how does it differ from cost-effectiveness?"

For each: **Can's angle** — connect to Imperial module content (Health Economics module, HTA coursework) + Amgen internship (payer evidence context, cross-functional collaboration with health policy teams).

### Market access variant (for pharma roles)

Additional questions:
- "Walk me through a drug launch timeline from regulatory approval to patient access."
- "What factors influence formulary inclusion at an NHS trust?"
- "How would you approach pricing a drug in a competitive therapeutic area?"
- "What is an ICB (Integrated Care Board) and how has the NHS restructuring affected market access?"

Can's angle: Amgen internship is the primary proof point — specifically the 10-year coverage scenario framework (3 strategic pathways) and Medicare Part D analysis. Frame as "the US payer system has analogous tensions to NICE — access vs. cost, clinical vs. economic evidence."

---

## Section F — Salary Negotiation Script

Calibrate to company type. Read comp targets from `modes/_profile.md` — never hardcode.

### Script by company type

**Consulting (Big4, boutique HEOR):**
> "I'm targeting £35,000–45,000 for analyst-level roles, which is in line with what I'm seeing for health economics and consulting positions at this level in London. I'm open to discussing the full package including development budget and progression path."

*If pushed below target:*
> "I'm genuinely interested in this role — the work closely matches where I'm heading. The offer is slightly below my target range. Is there flexibility to reach [specific number], or are there other package elements we could explore?"

**Pharma / Market Access:**
> "Based on my research, market access and HEOR analyst roles at pharma companies typically range £38,000–50,000 at entry level. I'm in that range. Is the band set for this role?"

*Note on timing:* Don't name a number until the company does. If pressed in a first screen: "I'm calibrating to market for this level — can you share the band for this role?"

**Think tank / Policy / NGO (mission-driven):**
> "I understand the compensation structure here differs from consulting or pharma, and I'm applying because I'm committed to the work. I'd be grateful if you could share the band — let's find something that works."

*Don't negotiate hard here* — mission organisations have fixed bands and will lose respect for a candidate who negotiates aggressively. Accept or decline cleanly.

**International organisation (WHO, World Bank, etc.):**
> "I understand international organisations use established grade structures. Could you tell me the grade for this position? I'd like to understand the full package including allowances."

### When they ask "Do you have other offers?"
> "I'm in process at a couple of other organisations in this space, but I'm not at offer stage yet. I'm being selective — this role is at the top of my list."

*(Only say this if true. Never fabricate competing offers.)*

---

## Section G — 5 Smart Questions to Ask

Generate these based on Section A research (company-specific) and Section D/E domain knowledge. These should demonstrate you've done real homework — not generic questions a candidate finds on interview tip lists.

**Rules:**
- Reference something specific from Section A (a publication, a client type, a recent initiative, a methodology)
- Avoid questions answered on the careers page ("How many offices do you have?")
- One question should signal domain expertise (for HEOR: ask about modelling methodology; for consulting: ask about case structure or client type)
- One question should be about the team's work rather than the company's strategy
- One question should be about progression / development (signals ambition without being mercenary)

**Template for drafting:**

```markdown
1. [Intellectual / domain question]: "I noticed {specific company publication or methodology or client type} — how does that inform how your team approaches {relevant aspect of the role}?"

2. [Team / project question]: "What does the first six months look like for someone in this role — are there specific projects or deliverables I'd own from day one?"

3. [Company direction question]: "You're expanding [in a specific area from Section A] — how does that change the types of problems this team is working on?"

4. [Culture / development question]: "What does progression from analyst to senior analyst typically look like here — is it time-based, milestone-based, or manager-assessed?"

5. [Closing / process question]: "What are the next steps and what's the timeline? I want to make sure I'm responsive."
```

Populate all five with company-specific content from Section A. Do not leave placeholder brackets in the output.

---

## Output format

Save to `interview-prep/{company-slug}-{role-slug}-prep.md`:

```markdown
# Interview Prep Pack: {Company} — {Role}

**Prepared:** {YYYY-MM-DD}
**Interview date:** {date if known, otherwise "TBC — update when confirmed"}
**Evaluation report:** [#{num}](../reports/{slug}.md) — Score: {X.X}/5
**Role type:** {Consulting | HEOR | Market Access | Policy | Default}
**Sections generated:** A, B, C, {D if consulting}, {E if HEOR/market access}, F, G

---

{Section A}
{Section B}
{Section C}
{Section D — if applicable}
{Section E — if applicable}
{Section F}
{Section G}

---
*Generated by /career-ops interview. Read cv.md before the interview to refresh exact metrics.*
```

After saving, print:
```
✅ Interview prep pack saved → interview-prep/{company-slug}-{role-slug}-prep.md
```

---

## Tracker update

After generating the prep pack, update `data/applications.md`:

1. Find the row matching company + role (case-insensitive partial match)
2. Update status to `Interview` if not already set
3. Append ` | Prep: interview-prep/{company-slug}-{role-slug}-prep.md` to the Notes cell

**Do NOT create a new row.** Update only.

---

## Reminder setup

After delivering the report, ask:
> "Do you have an interview date? If you give me the date and time, I'll remind you to review this pack 24 hours before."

If the user provides a date:
- Use `CronCreate` (if available in this session) to schedule a wakeup at `{interview_date} - 24h`
- Wakeup prompt: `/career-ops interview {company} {role}` — this will re-surface the saved prep pack
- Confirm: "✅ Reminder set for {date at time}. I'll resurface your prep pack then."
- If `CronCreate` is not available: "I can't set an automated reminder, but add this to your calendar: review `interview-prep/{company-slug}-{role-slug}-prep.md` on {date} at {time}."

---

## Rules

- **NEVER fabricate interview questions** and attribute them to candidates. Questions inferred from the JD must be tagged `[inferred from JD]`.
- **NEVER hardcode metrics.** All Can's proof point numbers come from `cv.md` at generation time.
- **NEVER generate a generic prep pack.** Every section must reference the specific company, role, and JD.
- **DO skip Sections D and E** if they do not apply to the role type. Do not include placeholder sections.
- **DO read the evaluation report** if it exists. Block B gaps must appear in Section C gap mitigation.
- Deliver the full prep pack in one response. Do not ask for confirmation before generating — the user wants to see output.
