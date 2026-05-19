#!/usr/bin/env node
/**
 * daily-focus.mjs — Daily Focus block for the career-ops morning scan
 *
 * Reads applications.md, deadlines.tsv, and outreach-tracker.tsv then
 * prints the ━━━ DAILY FOCUS ━━━ section to stdout.
 *
 * Run standalone:   node daily-focus.mjs
 * Called by:        batch/morning-scan.sh (after sector-runner completes)
 */

import { readFileSync, existsSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const CAREER_OPS = dirname(fileURLToPath(import.meta.url));

const today = new Date();
today.setHours(0, 0, 0, 0);

// ─── File paths ─────────────────────────────────────────────────────────────

const APPS_FILE      = join(CAREER_OPS, 'data/applications.md');
const DEADLINES_FILE = join(CAREER_OPS, 'data/deadlines.tsv');
const OUTREACH_FILE  = join(CAREER_OPS, 'data/outreach-tracker.tsv');

// ─── Parse applications.md ──────────────────────────────────────────────────

function parseApplications() {
  if (!existsSync(APPS_FILE)) return [];
  const lines = readFileSync(APPS_FILE, 'utf8').split('\n');
  const rows = [];
  for (const line of lines) {
    if (!line.startsWith('|')) continue;
    // Skip header and separator rows
    const raw = line.split('|').map(c => c.trim());
    // raw[0] is empty (before first |), raw[raw.length-1] is empty (after last |)
    const cols = raw.slice(1, -1);
    if (cols.length < 8) continue;
    const [numStr, date, company, role, scoreRaw, status, , report, ...notesParts] = cols;
    if (!numStr || numStr === '#' || !/^\d+$/.test(numStr)) continue;
    const scoreMatch = scoreRaw.match(/(\d+\.\d+)/);
    const score = scoreMatch ? parseFloat(scoreMatch[1]) : 0;
    // Extract report number from markdown link like [014](reports/...)
    const reportNumMatch = report?.match(/\[(\d+)\]/);
    const reportNum = reportNumMatch ? parseInt(reportNumMatch[1]) : parseInt(numStr);
    rows.push({
      num:     reportNum,
      date:    date.trim(),
      company: company.trim(),
      role:    role.trim(),
      score,
      status:  status.trim(),
      notes:   notesParts.join('|').trim(),
    });
  }
  return rows;
}

// ─── Parse deadlines.tsv ────────────────────────────────────────────────────

function parseDeadlines() {
  if (!existsSync(DEADLINES_FILE)) return [];
  const lines = readFileSync(DEADLINES_FILE, 'utf8').split('\n');
  const result = [];
  for (let i = 1; i < lines.length; i++) {
    const line = lines[i].trim();
    if (!line) continue;
    const cols = line.split('\t');
    const [company, role, deadline_date, , status, notes, url] = cols;
    if (!deadline_date || deadline_date === 'deadline_date') continue;
    if (status?.trim() === 'closed') continue;

    // Normalise partial dates like "2026-09" → first of that month
    const normalised = deadline_date.trim().length === 7
      ? deadline_date.trim() + '-01'
      : deadline_date.trim();
    const deadlineDate = new Date(normalised);
    deadlineDate.setHours(0, 0, 0, 0);
    if (isNaN(deadlineDate.getTime())) continue;

    const daysRemaining = Math.round((deadlineDate - today) / (1000 * 60 * 60 * 24));
    if (daysRemaining < 0) continue; // already passed

    result.push({
      company:      company.trim(),
      role:         role.trim(),
      deadline_date: deadline_date.trim(),
      daysRemaining,
      status:       status?.trim() ?? '',
      notes:        notes?.trim() ?? '',
      url:          url?.trim() ?? '',
    });
  }
  return result.sort((a, b) => a.daysRemaining - b.daysRemaining);
}

// ─── Parse outreach-tracker.tsv ─────────────────────────────────────────────

function parseOutreach() {
  if (!existsSync(OUTREACH_FILE)) return [];
  const lines = readFileSync(OUTREACH_FILE, 'utf8').split('\n');
  const result = [];
  for (let i = 1; i < lines.length; i++) {
    const line = lines[i].trim();
    if (!line) continue;
    const [company, , , , message_sent_date, followup_date, response_status] = line.split('\t');
    if (!company) continue;
    result.push({
      company:         company.trim(),
      message_sent_date: message_sent_date?.trim() ?? '',
      followup_date:   followup_date?.trim() ?? '',
      response_status: response_status?.trim() ?? '',
    });
  }
  return result;
}

// ─── Stats ──────────────────────────────────────────────────────────────────

function computeStats(apps) {
  const sevenDaysAgo = new Date(today);
  sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);

  // "Applied" means any status beyond Evaluated/SKIP — i.e. action has been taken
  const sentStatuses   = new Set(['Applied', 'Responded', 'Interview', 'Offer', 'Rejected', 'Discarded']);
  const activeStatuses = new Set(['Applied', 'Responded', 'Interview', 'Offer']);

  const sent           = apps.filter(a => sentStatuses.has(a.status));
  const sentThisWeek   = sent.filter(a => new Date(a.date) >= sevenDaysAgo);
  const responded      = apps.filter(a => ['Responded', 'Interview', 'Offer'].includes(a.status));
  const interviews     = apps.filter(a => a.status === 'Interview');
  const offers         = apps.filter(a => a.status === 'Offer');
  const responseRate   = sent.length > 0
    ? Math.round((responded.length / sent.length) * 100)
    : 0;

  return {
    appliedTotal:    sent.length,
    appliedThisWeek: sentThisWeek.length,
    responseRate,
    interviews:      interviews.length,
    offers:          offers.length,
  };
}

// ─── Top unapplied opportunities ────────────────────────────────────────────

function getTopUnapplied(apps, n = 3) {
  return apps
    .filter(a => a.status === 'Evaluated' && a.score >= 3.0)
    .sort((a, b) => b.score - a.score)
    .slice(0, n);
}

// ─── Overdue follow-ups ─────────────────────────────────────────────────────

function getOverdueFollowUps(apps, outreach) {
  const sevenDaysAgo = new Date(today);
  sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);

  // Applications sent 7+ days ago with no response
  const appFollowUps = apps
    .filter(a => a.status === 'Applied' && new Date(a.date) <= sevenDaysAgo)
    .sort((a, b) => new Date(a.date) - new Date(b.date)); // oldest first

  // Outreach entries where followup_date has passed
  const outreachFollowUps = outreach.filter(o => {
    if (!o.followup_date || o.followup_date === '-') return false;
    if (['responded_positive', 'meeting_booked', 'closed'].includes(o.response_status)) return false;
    return new Date(o.followup_date) <= today;
  });

  return { appFollowUps, outreachFollowUps };
}

// ─── ONE THING TO DO TODAY ───────────────────────────────────────────────────

function getOneThing(apps, deadlines, outreach) {
  const fmtNum = n => String(n).padStart(3, '0');

  // Priority 1 — deadline within 7 days
  const urgent = deadlines.filter(d => d.daysRemaining <= 7);
  if (urgent.length > 0) {
    const d = urgent[0];
    // Look for the evaluated report for this company
    const matchingApp = apps.find(a =>
      a.company.toLowerCase().includes(d.company.toLowerCase()) &&
      a.status === 'Evaluated'
    );
    const suffix = matchingApp
      ? ` — Report #${fmtNum(matchingApp.num)} (${matchingApp.score}/5)`
      : '';
    const days = d.daysRemaining === 0 ? 'today' : `in ${d.daysRemaining} day${d.daysRemaining === 1 ? '' : 's'}`;
    return `🚨 Apply to ${d.company} — ${d.role} — closes ${days} (${d.deadline_date})${suffix}`;
  }

  // Priority 2 — unapplied 4.0+ role exists
  const priority4plus = apps
    .filter(a => a.status === 'Evaluated' && a.score >= 4.0)
    .sort((a, b) => b.score - a.score);
  if (priority4plus.length > 0) {
    const r = priority4plus[0];
    return `📋 Apply to ${r.company} — ${r.role} — Report #${fmtNum(r.num)} (${r.score}/5, strongest match, still open)`;
  }

  // Priority 3 — overdue application follow-up
  const { appFollowUps, outreachFollowUps } = getOverdueFollowUps(apps, outreach);
  if (appFollowUps.length > 0) {
    const r = appFollowUps[0];
    const daysSince = Math.round((today - new Date(r.date)) / (1000 * 60 * 60 * 24));
    return `📧 Follow up with ${r.company} — ${daysSince} days since application, no response yet`;
  }
  if (outreachFollowUps.length > 0) {
    const o = outreachFollowUps[0];
    return `📧 Follow up with ${o.company} — outreach follow-up is overdue`;
  }

  // Priority 4 — interview scheduled
  const interviews = apps.filter(a => a.status === 'Interview');
  if (interviews.length > 0) {
    const r = interviews[0];
    return `🎯 Prep for ${r.company} interview — ${r.role} — run /career-ops interview ${r.company}`;
  }

  // Priority 5 — next upcoming deadline (MBB gets case prep framing, others get review framing)
  if (deadlines.length > 0) {
    const next = deadlines[0]; // already sorted by daysRemaining
    const MBB = ['McKinsey', 'BCG', 'Bain', 'Oliver Wyman'];
    const isMBB = MBB.some(f => next.company.toLowerCase().includes(f.toLowerCase()));
    if (isMBB) {
      return `📚 ${next.company} opens in ${next.daysRemaining} days — do one case practice today`;
    }
    return `📅 Review requirements for ${next.company} — ${next.role} — opens in ${next.daysRemaining} days`;
  }

  // Fallback
  const topEval = apps.filter(a => a.status === 'Evaluated' && a.score >= 3.5)
    .sort((a, b) => b.score - a.score)[0];
  if (topEval) {
    return `📋 Apply to ${topEval.company} — ${topEval.role} — Report #${fmtNum(topEval.num)} (${topEval.score}/5)`;
  }
  return `📋 Run /career-ops scan to surface new opportunities`;
}

// ─── Render ─────────────────────────────────────────────────────────────────

const apps      = parseApplications();
const deadlines = parseDeadlines();
const outreach  = parseOutreach();
const stats     = computeStats(apps);
const topThree  = getTopUnapplied(apps);
const oneThing  = getOneThing(apps, deadlines, outreach);

const fmtNum  = n => String(n).padStart(3, '0');
const LINE    = '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';

const appliedLabel = stats.appliedThisWeek > 0
  ? `${stats.appliedTotal} total | ${stats.appliedThisWeek} this week`
  : `${stats.appliedTotal} total`;

const topBlock = topThree.length > 0
  ? topThree.map(r => `   #${fmtNum(r.num)} ${r.company} — ${r.role} — ${r.score}/5 — ${r.status}`).join('\n')
  : '   (no unapplied roles found — run /career-ops scan)';

process.stdout.write(`
${LINE}
📊 YOUR PROGRESS
   Applied: ${appliedLabel}
   Response rate: ${stats.responseRate}%
   Interviews: ${stats.interviews} | Offers: ${stats.offers}

🎯 ONE THING TO DO TODAY
   ${oneThing}

⭐ YOUR STRONGEST LIVE OPPORTUNITIES
${topBlock}
${LINE}
`);
