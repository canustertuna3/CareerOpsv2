#!/usr/bin/env bash
# career-ops morning scan — daily automation entry point
#
# Runs all 5 sector workers in parallel, merges results, and prints a ranked
# summary. Schedule this with cron or launchd for daily runs.
#
# Usage:
#   ./batch/morning-scan.sh                     # full run, all sectors
#   ./batch/morning-scan.sh --sectors pharma    # one sector only
#   ./batch/morning-scan.sh --dry-run           # preview plan
#   ./batch/morning-scan.sh --model claude-haiku-4-5-20251001  # budget model
#
# Cron example (run at 7am daily):
#   0 7 * * * cd /Users/canustertuna/career-ops && ./batch/morning-scan.sh \
#     >> batch/logs/morning-scan-cron.log 2>&1

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Print dynamic morning report header (follow-ups, deadlines, CL flags, focus)
cd "$PROJECT_DIR"
node batch/morning-header.mjs || true
echo ""

# Run all sector workers
"$SCRIPT_DIR/sector-runner.sh" "$@"
SCAN_EXIT=$?

node daily-focus.mjs || true

exit $SCAN_EXIT
