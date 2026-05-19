# Mode: outreach — Cold Outreach & Relationship Pipeline

Identifies companies with no current open roles, finds the right person to contact, drafts personalised LinkedIn messages, and tracks follow-up cadence.

## Trigger detection

| Invocation | Action |
|---|---|
| `/career-ops outreach` (no args) | Show tracker summary + suggest this week's 3–5 targets |
| `/career-ops outreach {company name}` | Research contact + draft full outreach for that company |
| `/career-ops outreach followup` | Audit cadence, flag overdue, draft follow-up messages |
| `/career-ops outreach add {company}` | Add a company to tracker manually without drafting yet |
| `/career-ops outreach close {company}` | Mark a company as closed (no response after 2 attempts) |

---

## Sources of truth — read before executing

- `modes/_profile.md` — candidate archetypes, proof points, writing style, comp targets
- `config/profile.yml` — candidate identity (name, email, LinkedIn URL)
- `cv.md` — proof points for message personalisation (never hardcode metrics — read from here)
- `data/outreach-tracker.tsv` — current outreach pipeline
- `data/scan-history.tsv` — which companies had open roles recently
- `portals.yml` — all tracked companies with careers URLs and notes

---

## Tracker format

File: `data/outreach-tracker.tsv`

9 tab-separated columns:

```
company	contact_name	contact_title	linkedin_url	message_sent_date	followup_date	response_status	source	notes
```

| Column | Format | Description |
|---|---|---|
| `company` | string | Company short name (match portals.yml) |
| `contact_name` | string | Full name or `TBC` if not yet researched |
| `contact_title` | string | Job title |
| `linkedin_url` | URL or `-` | LinkedIn profile URL |
| `message_sent_date` | YYYY-MM-DD or `-` | Date initial message was sent |
| `followup_date` | YYYY-MM-DD or `-` | Date follow-up is due |
| `response_status` | canonical | See statuses below |
| `source` | string | How this company was identified (e.g. `scan-gap`, `manual`, `referral`) |
| `notes` | string | One-line context, key personalisation hook, or response summary |

**Canonical statuses:**

| Status | Meaning |
|---|---|
| `pending` | Identified, contact researched, message not yet sent |
| `sent` | Initial message sent |
| `followed_up` | One follow-up sent; awaiting response |
| `responded_positive` | They replied positively (meeting, CV request, referral) |
| `responded_negative` | They replied but not interested or not hiring |
| `meeting_booked` | Call or meeting confirmed |
| `closed` | 2 attempts, no response — archive |

**NEVER edit outreach-tracker.tsv to remove rows.** Change status to `closed` instead. History is valuable.

---

## Default mode — weekly dashboard + target suggestions

When invoked with no arguments:

### 1. Show tracker summary

Read `data/outreach-tracker.tsv`. Print:

```
═══════════════════════════════════════════
OUTREACH PIPELINE — {date}
═══════════════════════════════════════════

ACTIVE
  {N} pending         → message drafted, not sent
  {N} sent            → awaiting response
  {N} followed up     → second touch sent

ACTION REQUIRED
  {company}  →  follow-up overdue by {N} days (sent: {date})
  {company}  →  ready to close (2 attempts, no response)

WINS
  {company}  →  {responded_positive / meeting_booked}: {notes}

THIS WEEK'S TARGETS (new suggestions)
  [see Step 2]
═══════════════════════════════════════════
```

### 2. Suggest 3–5 cold outreach targets

**Algorithm:**

1. Read `portals.yml` → collect all `enabled: true` tracked_companies
2. Read `data/scan-history.tsv` → find companies with `status: added` within the last 14 days (= last 2 scan cycles). These companies have open roles — skip them.
3. Read `data/outreach-tracker.tsv` → exclude companies already in any active status (pending/sent/followed_up/responded_positive/meeting_booked)
4. From the remainder, score each company by relevance:

| Signal | Points |
|---|---|
| Company notes mention: HEOR, market access, health economics, outcomes research | +3 |
| Company notes mention: consulting, advisory, strategy | +2 |
| Company notes mention: pharma, life sciences, biotech | +2 |
| Company notes mention: think tank, policy, NGO, global health | +2 |
| Company notes mention: data, analytics | +1 |
| Company previously had open roles (scan history shows old `added` entry) | +1 |
| Company notes mention: London, hybrid | +1 |

5. Return the top 5 by score, formatted as:

```
THIS WEEK'S COLD OUTREACH TARGETS

1. {Company}  [{score}pts]
   Why: {one line from notes explaining fit}
   Next step: /career-ops outreach {Company}

2. ...
```

---

## Company outreach mode — `/career-ops outreach {company}`

Full pipeline: research → draft → add to tracker.

### Step 1 — Company research

WebSearch and WebFetch the company's website, LinkedIn page, and recent news to extract:
- What they actually do (specific products, clients, methodology)
- Recent publications, case studies, or news mentions
- Team structure (size of HEOR/market access/analytics team if visible)
- Any notable projects or therapeutic areas

**Use this to personalise the message — generic messages get no response.**

### Step 2 — Contact research

Run these searches in sequence, stop when you have 2–3 good candidates:

```
"{company}" "graduate recruitment" OR "talent acquisition" OR "early careers" site:linkedin.com
"{company}" "head of HEOR" OR "head of market access" OR "analytics lead" OR "director of health economics" site:linkedin.com
"{company}" "health economist" OR "market access" site:linkedin.com
```

**Priority order for contact:**
1. **Graduate Recruitment Manager / Early Careers Lead** — for formal programmes
2. **Head of HEOR / Market Access / Analytics Lead** — for boutique firms with no formal recruiter
3. **Senior Analyst / Associate Consultant** — as peer contact for referral (do not pitch directly)

For each candidate, record:
- Full name
- Title
- LinkedIn URL
- Why they are the right person (one line)

Present 1 primary contact + 1–2 alternatives.

### Step 3 — Draft outreach message

**Two versions for every contact:**

#### Version A — LinkedIn connection request note (≤ 300 characters)
Short, specific, no fluff. The goal: get the connection accepted.

Template:
> Hi {name} — I'm completing an Imperial MSc in Global Health Management (graduating Aug 2026) with a background in drug pricing at Amgen. {one specific thing about their work}. Would love to connect.

Adapt to the contact type:
- **Recruiter**: lead with graduation date, sponsorship eligibility, direct role relevance
- **HEOR/Market Access lead**: lead with Amgen + Imperial, reference their specific therapeutic area or methodology
- **Peer**: reference their actual work or a publication/post, don't pitch

#### Version B — Follow-up DM (send 2–3 days after connection accepted, ≤ 200 words)
This is the real message. Structure:

1. **Hook** (1 sentence): Something specific about their company's work — a methodology, a recent paper, a therapeutic focus, a client type. Not generic ("I'm impressed by your work").
2. **Who I am** (2 sentences): Graduating August 2026, Imperial MSc Global Health Management (EDS concentration: health economics, HTA, population health analytics). Prior internship at Amgen Coverage & Pricing (IRA drug pricing analysis, 20+ assets, 5 therapy areas); EY strategy consulting (€2.3B infrastructure model). Read actual metrics from `cv.md` — never hardcode.
3. **Why them specifically** (1 sentence): What draws Can to this company — their approach, their work, their reputation in the sector.
4. **Clear ask** (1 sentence): Either "Would you be open to a 15-minute call to discuss how your team approaches {specific area}?" OR "I'd be grateful to keep my CV on file for future analyst openings — happy to share if useful."

**Message rules:**
- No "I'm passionate about"
- No "I came across your profile"
- No corporate speak
- Use active voice, short sentences
- Maximum specificity — the more specific, the higher the reply rate
- Never share phone number
- Never attach CV in the first message (offer it, don't push it)
- Match tone to company type: formal for pharma/MBB, warmer for boutiques/NGOs

### Step 4 — Add to tracker

After drafting, add a row to `data/outreach-tracker.tsv`:

```
{company}	{contact_name}	{contact_title}	{linkedin_url}	-	-	pending	scan-gap	{one-line personalisation hook}
```

Status starts as `pending` — update to `sent` when the user confirms they've sent the message. You cannot send on the user's behalf.

Print:
```
✅ Added to outreach tracker (status: pending)
Message is ready. When you've sent it, run:
  /career-ops outreach update {company} sent
Or update data/outreach-tracker.tsv manually.
```

---

## Follow-up mode — `/career-ops outreach followup`

Audit the full tracker for cadence actions.

### Logic

Read `data/outreach-tracker.tsv`. For each row:

| Status | followup_date vs today | Action |
|---|---|---|
| `sent` | followup_date ≤ today | Flag as **FOLLOW-UP OVERDUE** |
| `sent` | followup_date in next 2 days | Flag as **FOLLOW-UP DUE SOON** |
| `followed_up` | followup_date ≤ today | Flag as **READY TO CLOSE** (2 attempts done) |
| `pending` | message_sent_date is `-` and added > 14 days ago | Flag as **STALE DRAFT** — send or archive |

### Output

```
═══════════════════════════════════════════
OUTREACH FOLLOW-UP AUDIT — {date}
═══════════════════════════════════════════

FOLLOW-UP OVERDUE (send today)
  {company}  →  Sent {date}, no response in {N} days
  Draft: [see below]

FOLLOW-UP DUE SOON
  {company}  →  Due {date}

READY TO CLOSE (2 attempts, no response)
  {company}  →  Archive and stop outreach
  [Update status to `closed`? Confirm and I'll update the tracker.]

STALE DRAFTS
  {company}  →  Added {date}, never sent
  [Send, update, or remove?]
═══════════════════════════════════════════
```

For each **FOLLOW-UP OVERDUE** entry, auto-draft a follow-up message (≤ 100 words):

> Hi {name} — just circling back on my message from {N} weeks ago. Still very interested in {company}'s work in {area}. If there's a better time to connect, or if it's useful to keep my CV on file for future openings, I'm happy to share. No pressure either way.

Keep it short, non-pushy, easy to respond to. One specific reference to the company/role keeps it from reading as a mass follow-up.

### Updating tracker after follow-up

When the user confirms they've sent a follow-up:
1. Update status: `sent` → `followed_up`
2. Update `followup_date`: today + 7 days
3. Update `notes` with a brief log: "Follow-up sent {date}"

When closing (2 attempts, no response):
1. Update status → `closed`
2. Update `notes`: "Closed {date} — 2 attempts, no response"

---

## Update mode — status changes

When user says "I sent the message to {company}" or runs `/career-ops outreach update {company} sent`:

1. Find the row in `data/outreach-tracker.tsv`
2. Update `message_sent_date` → today
3. Update `followup_date` → today + 7 days
4. Update `response_status` → `sent`
5. Confirm: "✅ {company} updated → sent. Follow-up due: {date}"

When user says "{company} replied" or "/career-ops outreach update {company} responded_positive":
1. Update status
2. Ask: "What did they say? I'll update the notes and suggest next steps."

---

## Tone calibration by company type

| Company type | Tone | Emphasis |
|---|---|---|
| HEOR boutique (FIECON, Costello, Lumanity) | Warm, direct | Amgen internship + modelling skills |
| Economic consultancy (OHE, Frontier, Oxera) | Professional, academic register | UCLA Economics + Imperial health economics modules |
| Pharma market access team | Polished, results-oriented | Amgen specifically — mention IRA/Medicare Part D work; £ output |
| MBB / Big 4 consulting | Sharp, structured | EY + Amgen combo; data-to-strategy translation |
| NGO / think tank | Genuine, mission-forward | FAO + Imperial Global Health; Turkish/German for international roles |
| Digital health startup | Energetic, concise | R/Python + health analytics; innovation angle |

---

## Output and tracking rules

- **NEVER send messages on the user's behalf.** Draft only; user sends.
- **NEVER add fake response statuses.** Only update when user confirms.
- **DO update `data/outreach-tracker.tsv` directly** for status changes the user confirms.
- **DO print the full message** so the user can copy-paste into LinkedIn.
- If the company is already in the tracker with a non-closed status, do not create a duplicate row — update the existing one instead.
- If the company has `responded_positive` or `meeting_booked`, skip it in target suggestions.
