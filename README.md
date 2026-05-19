# CareerOpsv2

Enhanced fork of [career-ops](https://github.com/santifer/career-ops) by [@santifer](https://github.com/santifer). All credit for the original system, architecture and core modes goes to them.

## What's been added

- 371 companies across pharma, medtech, HEOR, consulting, economic consulting, in-house strategy, NGOs and global health
- Two-stream parallel scan — company-first + role-first simultaneously
- New modes: outreach, quality, interview, coverletter, deadlines, followup, weekly, radar, linkedin, company
- Enhanced morning report with daily focus nudge
- 35+ job board search queries across HEOR, market access, RWE, health policy, digital health, global health
- Automated schedulers via launchctl (8am + 1pm daily)
- Go dashboard for visual pipeline tracking

## Setup

1. Follow the original setup guide at https://santifer.io/career-ops-system
2. Add your own `cv.md`, `config/profile.yml` and `modes/_profile.md`
3. Run `npm run doctor` to verify everything is working

## Requirements

- Claude Max subscription
- Node.js 18+
- Playwright (`npx playwright install chromium`)
- Go (for dashboard — `brew install go`)

## Original project

- Website: https://santifer.io/career-ops-system
- GitHub: https://github.com/santifer/career-ops
- Discord: https://discord.gg/8pRpHETxa4
