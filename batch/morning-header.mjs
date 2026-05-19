#!/usr/bin/env node
/**
 * batch/morning-header.mjs — Morning report header
 *
 * Reads existing data files and prints the === Career-Ops Morning Report ===
 * header block before the scan results. Called by morning-scan.sh.
 */

import { readFileSync, existsSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const CAREER_OPS = join(dirname(fileURLToPath(import.meta.url)), '..');

const today = new Date();
today.setHours(0, 0, 0, 0);

const APPS_FILE      = join(CAREER_OPS, 'data/applications.md');
const DEADLINES_FILE = join(CAREER_OPS, 'data/deadlines.tsv');
const OUTREACH_FILE  = join(CAREER_OPS, 'data/outreach-tracker.tsv');

// ─── Parsers (mirrors daily-focus.mjs) ──────────────────────────────────────

function parseApplications() {
  if (!existsSync(APPS_FILE)) return [];
  const lines = readFileSync(APPS_FILE, 'utf8').split('\n');
  const rows = [];
  for (const line of lines) {
    if (!line.startsWith('|')) continue;
    const raw = line.split('|').map(c => c.trim());
    const cols = raw.slice(1, -1);
    if (cols.length < 8) continue;
    const [numStr, date, company, role, scoreRaw, status, , report, ...notesParts] = cols;
    if (!numStr || numStr === '#' || !/^\d+$/.test(numStr)) continue;
    const scoreMatch = scoreRaw.match(/(\d+\.\d+)/);
    const score = scoreMatch ? parseFloat(scoreMatch[1]) : 0;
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

function parseDeadlines() {
  if (!existsSync(DEADLINES_FILE)) return [];
  const lines = readFileSync(DEADLINES_FILE, 'utf8').split('\n');
  const result = [];
  for (let i = 1; i < lines.length; i++) {
    const line = lines[i].trim();
    if (!line) continue;
    const cols = line.split('\t');
    const [company, role, deadline_date, , status] = cols;
    if (!deadline_date || deadline_date === 'deadline_date') continue;
    if (status?.trim() === 'closed') continue;
    const normalised = deadline_date.trim().length === 7
      ? deadline_date.trim() + '-01'
      : deadline_date.trim();
    const deadlineDate = new Date(normalised);
    deadlineDate.setHours(0, 0, 0, 0);
    if (isNaN(deadlineDate.getTime())) continue;
    const daysRemaining = Math.round((deadlineDate - today) / (1000 * 60 * 60 * 24));
    if (daysRemaining < 0) continue;
    result.push({ company: company.trim(), role: role.trim(), deadline_date: deadline_date.trim(), daysRemaining });
  }
  return result.sort((a, b) => a.daysRemaining - b.daysRemaining);
}

function parseOutreach() {
  if (!existsSync(OUTREACH_FILE)) return [];
  const lines = readFileSync(OUTREACH_FILE, 'utf8').split('\n');
  const result = [];
  for (let i = 1; i < lines.length; i++) {
    const line = lines[i].trim();
    if (!line) continue;
    const [company, , , , , followup_date, response_status] = line.split('\t');
    if (!company) continue;
    result.push({
      company:         company.trim(),
      followup_date:   followup_date?.trim() ?? '',
      response_status: response_status?.trim() ?? '',
    });
  }
  return result;
}

// ─── Header data ─────────────────────────────────────────────────────────────

function getFollowUpsDueToday(apps, outreach) {
  const sevenDaysAgo = new Date(today);
  sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);

  const appNames = apps
    .filter(a => a.status === 'Applied' && new Date(a.date) <= sevenDaysAgo)
    .map(a => a.company);

  const outreachNames = outreach
    .filter(o => {
      if (!o.followup_date || o.followup_date === '-') return false;
      if (['responded_positive', 'meeting_booked', 'closed'].includes(o.response_status)) return false;
      return new Date(o.followup_date) <= today;
    })
    .map(o => o.company);

  return [...new Set([...appNames, ...outreachNames])];
}

function getUrgentDeadlines(deadlines) {
  return deadlines.filter(d => d.daysRemaining <= 14);
}

function countCLFlagged(apps) {
  return apps.filter(a => a.notes && a.notes.includes('CL NEEDS WORK')).length;
}

function getTodaysFocus(apps, deadlines, outreach) {
  const fmtNum = n => String(n).padStart(3, '0');

  const urgent = deadlines.filter(d => d.daysRemaining <= 7);
  if (urgent.length > 0) {
    const d = urgent[0];
    const matchingApp = apps.find(a =>
      a.company.toLowerCase().includes(d.company.toLowerCase()) && a.status === 'Evaluated'
    );
    const suffix = matchingApp ? ` — Report #${fmtNum(matchingApp.num)} (${matchingApp.score}/5)` : '';
    const days = d.daysRemaining === 0 ? 'today' : `in ${d.daysRemaining} day${d.daysRemaining === 1 ? '' : 's'}`;
    return `🚨 Apply to ${d.company} — ${d.role} — closes ${days}${suffix}`;
  }

  const priority4plus = apps
    .filter(a => a.status === 'Evaluated' && a.score >= 4.0)
    .sort((a, b) => b.score - a.score);
  if (priority4plus.length > 0) {
    const r = priority4plus[0];
    return `📋 Apply to ${r.company} — ${r.role} — Report #${fmtNum(r.num)} (${r.score}/5)`;
  }

  const sevenDaysAgo = new Date(today);
  sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);
  const overdueApp = apps
    .filter(a => a.status === 'Applied' && new Date(a.date) <= sevenDaysAgo)
    .sort((a, b) => new Date(a.date) - new Date(b.date))[0];
  if (overdueApp) {
    const daysSince = Math.round((today - new Date(overdueApp.date)) / (1000 * 60 * 60 * 24));
    return `📧 Follow up with ${overdueApp.company} — ${daysSince} days since application`;
  }

  const overdueOutreach = outreach.find(o => {
    if (!o.followup_date || o.followup_date === '-') return false;
    if (['responded_positive', 'meeting_booked', 'closed'].includes(o.response_status)) return false;
    return new Date(o.followup_date) <= today;
  });
  if (overdueOutreach) {
    return `📧 Follow up with ${overdueOutreach.company} — outreach overdue`;
  }

  const interview = apps.find(a => a.status === 'Interview');
  if (interview) {
    return `🎯 Prep for ${interview.company} interview — ${interview.role}`;
  }

  if (deadlines.length > 0) {
    const next = deadlines[0];
    const MBB = ['McKinsey', 'BCG', 'Bain', 'Oliver Wyman'];
    const isMBB = MBB.some(f => next.company.toLowerCase().includes(f.toLowerCase()));
    if (isMBB) return `📚 ${next.company} opens in ${next.daysRemaining} days — do one case practice today`;
    return `📅 Review requirements for ${next.company} — ${next.role} — opens in ${next.daysRemaining} days`;
  }

  const topEval = apps.filter(a => a.status === 'Evaluated' && a.score >= 3.5)
    .sort((a, b) => b.score - a.score)[0];
  if (topEval) {
    return `📋 Apply to ${topEval.company} — ${topEval.role} — Report #${fmtNum(topEval.num)} (${topEval.score}/5)`;
  }
  return `📋 Run /career-ops scan to surface new opportunities`;
}

// ─── Render ──────────────────────────────────────────────────────────────────

const apps      = parseApplications();
const deadlines = parseDeadlines();
const outreach  = parseOutreach();

const followUps      = getFollowUpsDueToday(apps, outreach);
const urgentDeadlines = getUrgentDeadlines(deadlines);
const clFlagged      = countCLFlagged(apps);
const focus          = getTodaysFocus(apps, deadlines, outreach);

const dateStr    = today.toISOString().slice(0, 10);
const DIVIDER    = '─────────────────────────────────';

const followUpsStr   = followUps.length > 0
  ? followUps.join(', ')
  : 'none';

const urgentStr = urgentDeadlines.length > 0
  ? urgentDeadlines.map(d => `${d.company} (${d.daysRemaining}d)`).join(', ')
  : 'none';

process.stdout.write(
`=== Career-Ops Morning Report ${dateStr} ===
⚠️  Follow-ups due today: ${followUpsStr}
🚨 URGENT deadlines: ${urgentStr}
📋 Cover letters flagged for revision: ${clFlagged}
📅 TODAY'S FOCUS: ${focus}
${DIVIDER}
`);
