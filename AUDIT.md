# Career-Ops System Audit
**Date:** 2026-05-18  
**Version:** 1.8.0  
**Auditor:** Claude Code (automated file audit)

---

## 1. MODES

### Core context files (not commands — load silently)

| File | Role |
|---|---|
| `modes/_shared.md` | Shared evaluation logic, scoring rubric, ATS rules — loaded alongside oferta/scan/pdf/apply/etc. |
| `modes/_profile.md` | Can's archetypes, proof points, comp targets, location policy, visa note — loaded by all evaluation modes |
| `modes/_profile.template.md` | Default template — used if `_profile.md` is missing |

---

### Command modes — English

| Mode | File | What it does | Trigger | Status |
|---|---|---|---|---|
| **auto-pipeline** | `modes/auto-pipeline.md` | Full pipeline: evaluate JD → report → PDF → tracker in one pass | Paste JD or URL with no sub-command | ✅ Needs testing |
| **oferta** | `modes/oferta.md` | Evaluation only (Blocks A–G) — no auto-PDF | `/career-ops oferta` | ✅ Needs testing |
| **ofertas** | `modes/ofertas.md` | Compare and rank 2–5 roles side-by-side | `/career-ops ofertas` | ✅ Needs testing |
| **scan** | `modes/scan.md` | Dual-stream discovery: Stream A (company career pages) + Stream B (job boards). Auto-evaluates all net-new roles. Auto-expands portals.yml for ≥3.5 scorers | `/career-ops scan` | ✅ Tested via sector workers |
| **batch** | `modes/batch.md` | Mass URL processing from batch-input.tsv with parallel workers | `/career-ops batch` | ✅ Tested via sector test run |
| **pipeline** | `modes/pipeline.md` | Processes URLs queued in `data/pipeline.md` | `/career-ops pipeline` | ⚠️ Needs testing — `data/pipeline.md` is missing |
| **pdf** | `modes/pdf.md` | Generate ATS-optimised PDF from tailored CV HTML | `/career-ops pdf` | ⚠️ Partially built — file is in **Spanish** |
| **tracker** | `modes/tracker.md` | Application status overview with pipeline health metrics | `/career-ops tracker` | ⚠️ Partially built — file is in **Spanish** |
| **deep** | `modes/deep.md` | Deep company research: strategy, culture, competitors, leadership | `/career-ops deep {company}` | ⚠️ Partially built — file is in **Spanish** |
| **training** | `modes/training.md` | Evaluate a course or certification against the North Star profile | `/career-ops training` | ⚠️ Partially built — file is in **Spanish** |
| **apply** | `modes/apply.md` | Live application form assistant — fills fields using CV + report context. Uses Playwright. | `/career-ops apply` | ✅ Needs testing (Playwright required) |
| **contacto** | `modes/contacto.md` | LinkedIn power move: find the right contact + draft message | `/career-ops contacto {company}` | ✅ Needs testing |
| **patterns** | `modes/patterns.md` | Analyse rejection patterns, surface targeting improvements | `/career-ops patterns` | ✅ Needs testing (calls `analyze-patterns.mjs`) |
| **followup** | `modes/followup.md` | Follow-up cadence tracker: flag overdue, generate drafts | `/career-ops followup` | ✅ Needs testing — `data/follow-ups.md` will be created on first use |
| **project** | `modes/project.md` | Evaluate a portfolio project idea against profile gaps | `/career-ops project` | ✅ Needs testing |
| **interview-prep** | `modes/interview-prep.md` | Research-heavy company+role interview intelligence. Audience maps (recruiter/HM/peer), questions by source, story-bank mapping, technical prep. | `/career-ops interview-prep {company} {role}` | ✅ Needs testing |
| **interview** | `modes/interview.md` | Full interview prep pack: company deep-dive, STAR story mapping, consulting case frameworks or HEOR technical prep (role-type aware), salary negotiation scripts, 5 smart questions. Auto-triggers on status → Interview. | `/career-ops interview {company}` | ✅ Needs testing (new mode) |
| **quality** | `modes/quality.md` | Pre-submission QA: scores JD + CV + cover letter /10 across 5 dimensions (keyword match, proof point relevance, ATS compatibility, CL personalisation, gap mitigation). Returns line edits and READY / NEEDS WORK / DO NOT SEND verdict. | `/career-ops quality {company}` | ✅ Needs testing (new mode) |
| **coverletter** | `modes/coverletter.md` | Generates personalised 250–300 word cover letter (researches company hook first), runs inline quality scoring, flags < 7/10 for revision. Saves to `output/`. | `/career-ops coverletter {company}` | ✅ Needs testing (new mode) |
| **outreach** | `modes/outreach.md` | Cold outreach pipeline: weekly target suggestions, contact research, LinkedIn message drafts (2 versions), follow-up cadence. Maintains `data/outreach-tracker.tsv`. | `/career-ops outreach` | ✅ Needs testing (tracker empty) |
| **deadlines** | `modes/deadlines.md` | Application deadline countdown with URGENT/UPCOMING flags, 30-day interview prep trigger, weekly digest. Integrated into scan. | `/career-ops deadlines` | ✅ Needs testing (data pre-populated) |
| **weekly** | `modes/weekly.md` | Sunday 18:00 full weekly report: pipeline metrics, top opportunities, outreach summary, next-week priorities. Saves to `reports/weekly-{date}.md`. | `/career-ops weekly` | ✅ Needs testing (new mode; cron scheduled) |
| **latex** | `modes/latex.md` | LaTeX/Overleaf CV export. Validates and compiles via `generate-latex.mjs`. | `/career-ops latex` — **not yet in router** | ⚠️ Partially built — exists in `modes/` but missing from SKILL.md routing table and discovery menu |

---

### Language variant modes (not in English router — use when targeting that market)

| Folder | Language | Modes available |
|---|---|---|
| `modes/de/` | German (DACH) | `_shared.md`, `angebot.md` (evaluate), `bewerben.md` (apply), `pipeline.md` |
| `modes/fr/` | French | `_shared.md`, `offre.md`, `postuler.md`, `pipeline.md` |
| `modes/ja/` | Japanese | `_shared.md`, `kyujin.md`, `oubo.md`, `pipeline.md` |
| `modes/tr/` | Turkish | `_shared.md`, `is-ilani.md`, `basvuru.md`, `pipeline.md` |
| `modes/pt/` | Portuguese | `_shared.md`, `oferta.md`, `aplicar.md`, `pipeline.md` |
| `modes/ru/` | Russian | `_shared.md`, `oferta.md`, `apply.md`, `interview-prep.md`, `pipeline.md` |

To activate: set `language.modes_dir: modes/de` (etc.) in `config/profile.yml`, or tell the agent "use German modes."

---

## 2. AUTOMATION

### Currently scheduled

| What | Schedule | Job ID | How scheduled | Notes |
|---|---|---|---|---|
| Weekly job search report | Every Sunday at 18:03 | `d6c08ca7` | CronCreate (in-session) | **Session-only** — dies when Claude Code exits. Re-run `/career-ops weekly setup` each session to re-register. |

### Available but not yet scheduled

| What | How to activate | Trigger file / command |
|---|---|---|
| Daily morning scan (all 5 sectors in parallel) | Add cron: `0 7 * * * cd ~/career-ops && ./batch/morning-scan.sh >> batch/logs/morning-scan-cron.log 2>&1` | `batch/morning-scan.sh` |
| Deadlines check | Runs automatically at the start of every scan | Integrated into `modes/scan.md` setup step 6 |
| 30-day interview prep trigger | Fires when any deadline enters ≤30-day window (checked every scan) | Integrated into `modes/deadlines.md` check logic |
| Weekly report cron (permanent) | `/career-ops weekly setup` — uses CronCreate with `durable: true` | `modes/weekly.md` setup sub-command |

### Node.js scripts (called by modes or npm scripts)

| Script | Called by | What it does |
|---|---|---|
| `merge-tracker.mjs` | scan, batch, auto-pipeline | Merges `batch/tracker-additions/*.tsv` → `data/applications.md` |
| `verify-pipeline.mjs` | scan, CI | 63+ health checks across all data files |
| `generate-pdf.mjs` | pdf mode, auto-pipeline | Playwright: renders HTML CV → ATS-optimised PDF |
| `generate-latex.mjs` | latex mode | Validates and compiles LaTeX CV via pdflatex |
| `analyze-patterns.mjs` | patterns mode | JSON analysis of rejection patterns from tracker |
| `followup-cadence.mjs` | followup mode | JSON cadence audit of open applications |
| `check-liveness.mjs` | scan mode | Playwright URL liveness checker |
| `normalize-statuses.mjs` | maintenance | Normalises non-canonical status values in tracker |
| `dedup-tracker.mjs` | maintenance | Removes duplicate rows from applications.md |
| `cv-sync-check.mjs` | pdf, pipeline | Checks cv.md is in sync with output CVs |
| `update-system.mjs` | session start (silent) | Checks GitHub for career-ops updates |
| `doctor.mjs` | `npm run doctor` | Full system health diagnostic |
| `scan.mjs` | `npm run scan` | Zero-token portal scanner hitting Greenhouse/Ashby/Lever APIs directly |
| `test-all.mjs` | CI (GitHub Actions) | 63+ automated tests |
| `gemini-eval.mjs` | `npm run gemini:eval` | Gemini-based evaluation alternative |

---

## 3. DATA FILES

| File | What it tracks | Current state |
|---|---|---|
| `data/applications.md` | Main tracker: all evaluated roles with score, status, report link, notes | **26 rows** — all `Evaluated`, none `Applied` yet |
| `data/scan-history.tsv` | Dedup history for all scanned URLs | **60 entries** (25 added, 14 title-skipped, 7 visa-blocked, 7 closed, 7 other) |
| `data/deadlines.tsv` | Application deadline countdown for 6 target programmes | **6 entries** — McKinsey (44 days, `open`), BCG/Bain/OW (≈135 days, `watch`), Frontier (≈196 days, `watch`), OHE (≈258 days, `watch`) |
| `data/outreach-tracker.tsv` | Cold outreach pipeline — contacts, messages, follow-ups | **0 rows** — empty, ready to use |
| `data/pipeline.md` | Inbox for URLs to be processed by pipeline mode | **MISSING** — must be created before `/career-ops pipeline` will work |
| `data/follow-ups.md` | Follow-up history per application | **MISSING** — created automatically on first `/career-ops followup` run |

### Supporting files (not in data/)

| File | What it tracks |
|---|---|
| `portals.yml` | **377 tracked companies** across 10 sectors with careers URLs, scan queries, ATS methods |
| `interview-prep/story-bank.md` | STAR+R stories — **empty** (template only, no stories written yet) |
| `cv.md` | Canonical CV — source of truth for all proof point metrics |
| `config/profile.yml` | Identity, comp targets, location policy |
| `article-digest.md` | Extended proof points (optional supplement to cv.md) |

---

## 4. OUTPUT

### What gets generated and where

| Type | Location | Naming convention | Current count |
|---|---|---|---|
| Evaluation reports | `reports/` | `{###}-{company-slug}-{YYYY-MM-DD}.md` | **26 reports** (001–023, 044–046) |
| Weekly reports | `reports/` | `weekly-{YYYY-MM-DD}.md` | 0 (none generated yet) |
| Interview prep packs | `interview-prep/` | `{company-slug}-{role-slug}-prep.md` | 0 |
| Tailored CV (HTML) | `output/` | `cv-{company-slug}-{role-slug}-{date}.html` | 0 |
| Tailored CV (PDF) | `output/` | `cv-{company-slug}-{role-slug}-{date}.pdf` | 0 |
| Cover letters | `output/` | `{company-slug}-{role-slug}-coverletter.md` | 0 |
| LaTeX CVs | `output/` | `cv-{company-slug}-{date}.tex` | 0 |
| Tracker addition TSVs | `batch/tracker-additions/` | `{###}-{company-slug}.tsv` | 0 pending |
| Sector scan logs | `batch/logs/` | `sector-{name}-{timestamp}.log` | — |

### Report sequence note
Reports 001–023 and 044–046 exist. Numbers 024–043 are unused — this is an expected artifact of the parallel sector test run in session 1 (the health-services worker was assigned the 044+ range, leaving a gap). The tracker and reports are fully in sync; no rows are missing.

---

## 5. KNOWN GAPS AND ISSUES

### 🔴 Breaking issues (will fail on first use)

| # | Issue | Affected mode | Fix |
|---|---|---|---|
| 1 | `data/pipeline.md` does not exist | `pipeline` | Create it: `touch data/pipeline.md` or add a URL to it |

### 🟡 Partial builds (work but incomplete)

| # | Issue | Affected mode | Fix |
|---|---|---|---|
| 2 | `modes/pdf.md` is in **Spanish** | `pdf` | Translate to English or set `language.modes_dir` in profile.yml |
| 3 | `modes/tracker.md` is in **Spanish** | `tracker` | Translate to English |
| 4 | `modes/deep.md` is in **Spanish** | `deep` | Translate to English |
| 5 | `modes/training.md` is in **Spanish** | `training` | Translate to English |
| 6 | `modes/latex.md` exists but is **not registered** in SKILL.md routing table or discovery menu | `latex` | Add `\| latex \| latex \|` to SKILL.md router, add entry to discovery menu, add to standalone modes list |

### 🟠 Empty/unpopulated (functional but nothing to show yet)

| # | Issue | Notes |
|---|---|---|
| 7 | `interview-prep/story-bank.md` has no real stories | Populated by Block F of evaluations — stories accumulate as you run the pipeline |
| 8 | `data/outreach-tracker.tsv` is empty | Run `/career-ops outreach` to get target suggestions and start the pipeline |
| 9 | `output/` directory is empty | No CVs or cover letters generated yet |
| 10 | All 26 tracker rows are `Evaluated` — nothing `Applied` yet | Expected for a fresh install |

### 🔵 Informational (not errors)

| # | Note |
|---|---|
| 11 | Weekly cron job (`d6c08ca7`) is **session-only** — it will not survive a Claude Code restart. Re-register with `/career-ops weekly setup` at the start of each session, or set up a system cron for `0 18 * * 0 cd ~/career-ops && claude -p "/career-ops weekly"`. |
| 12 | Report numbers 024–043 are permanently unused (gap from parallel sector test). This is cosmetic — all 26 reports and 26 tracker rows are in perfect sync. |
| 13 | `data/follow-ups.md` does not exist. This is **expected** — `followup` mode creates it automatically on first run. |
| 14 | `scan-history.tsv` contains one non-standard status `added_dup_same_role`. This is harmless but not in the canonical status list in `modes/scan.md`. |

---

## 6. RECOMMENDED NEXT TESTS (in order)

Run these in sequence to verify the system end-to-end.

```
── STEP 1: Health check ────────────────────────────────────
node verify-pipeline.mjs
  → Should report: all checks passed (or flag known issues above)

── STEP 2: Core commands ───────────────────────────────────
/career-ops
  → Should show the full discovery menu with all 22 commands listed

/career-ops tracker
  → Shows current 26 Evaluated roles (will be Spanish — that's the bug)

/career-ops deadlines
  → Should show McKinsey at 44 days, 5 others at watch status

── STEP 3: Fix the pipeline.md blocker ─────────────────────
Create data/pipeline.md with one URL to test:
  echo "https://www.costellomedical.com/careers" > data/pipeline.md
/career-ops pipeline
  → Should fetch the URL and run auto-pipeline on it

── STEP 4: New modes (never run) ───────────────────────────
/career-ops quality 014
  → Quality-check the Costello Medical package
  → Needs: the tailored CV from output/ (not generated yet — paste cv.md content)

/career-ops coverletter Costello Medical
  → Should research, generate 250-300 word CL, score it, save to output/

/career-ops interview Costello Medical
  → Should generate full prep pack (HEOR branch: Section E health economics)
  → Should save to interview-prep/costello-medical-analyst-value-evidence-prep.md

── STEP 5: Outreach pipeline ───────────────────────────────
/career-ops outreach
  → Should show empty tracker + suggest 3-5 cold targets from portals.yml

/career-ops outreach FIECON
  → Should research FIECON, draft LinkedIn message + follow-up DM

── STEP 6: Weekly report ───────────────────────────────────
/career-ops weekly
  → First-ever report — should note "no baseline" and show 26 Evaluated roles

/career-ops weekly setup
  → Wire up Sunday 18:00 CronCreate job for the session

── STEP 7: Batch scan ──────────────────────────────────────
./batch/sector-runner.sh --dry-run
  → Should print plan for all 5 workers without launching them

./batch/sector-runner.sh --sectors consulting
  → Run consulting sector only as a live test

── STEP 8: Translation fix ─────────────────────────────────
Tell the agent: "Translate modes/tracker.md, modes/deep.md,
modes/pdf.md, and modes/training.md to English"
  → Should produce English versions matching the style of modes/oferta.md

── STEP 9: Register latex mode ─────────────────────────────
Tell the agent: "Add latex to the SKILL.md router"
  → Adds | latex | latex | to routing table, adds entry to discovery menu
```

---

## Summary scorecard

| Category | Count | Notes |
|---|---|---|
| Total modes (English) | 23 | 4 in Spanish, 1 missing from router |
| Language variant modes | 6 languages | de, fr, ja, tr, pt, ru |
| Node.js scripts | 16 | All present, all dependencies install correctly |
| Data files healthy | 4/6 | `pipeline.md` missing (breaking), `follow-ups.md` missing (expected) |
| Reports generated | 26 | 001–023, 044–046 — all in sync with tracker |
| Applications tracked | 26 | All `Evaluated`, none `Applied` |
| portals.yml companies | 377 | YAML valid |
| Automation scheduled | 1 | Weekly Sunday cron (session-only) |
| Output files generated | 0 | CVs, cover letters, interview packs — not yet produced |
