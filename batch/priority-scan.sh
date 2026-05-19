#!/usr/bin/env bash
# career-ops priority scan — daily 1pm check of top 5 target companies
#
# Runs a single focused worker against Analysis Group, IQVIA, Costello Medical,
# Frontier Economics, and Charles River Associates. Designed to catch postings
# that go live after the morning scan.
#
# Usage:
#   ./batch/priority-scan.sh                     # standard run
#   ./batch/priority-scan.sh --dry-run           # preview plan, no execution
#   ./batch/priority-scan.sh --model claude-haiku-4-5-20251001  # budget model
#
# Cron example (run at 1pm daily):
#   0 13 * * * cd /Users/canustertuna/career-ops && ./batch/priority-scan.sh \
#     >> batch/logs/priority-scan-cron.log 2>&1

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROMPT_FILE="$SCRIPT_DIR/sector-prompts/priority.md"
LOGS_DIR="$SCRIPT_DIR/logs"
LOCK_FILE="$SCRIPT_DIR/priority-scan.pid"

DATE=$(date +%Y-%m-%d)
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
DRY_RUN=false
MODEL=""

# ── Argument parsing ──────────────────────────────────────────────────────────

usage() {
  cat <<'USAGE'
career-ops priority scan — daily 1pm check of top 5 target companies

Usage: priority-scan.sh [OPTIONS]

Options:
  --dry-run          Print plan without launching worker
  --model NAME       Override claude model (default: Claude Max default)
  -h, --help         Show this help

Targets: Analysis Group, IQVIA, Costello Medical, Frontier Economics, Charles River Associates
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    --model) MODEL="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1"; usage; exit 1 ;;
  esac
done

# ── Preflight ─────────────────────────────────────────────────────────────────

if ! command -v claude &>/dev/null; then
  echo "ERROR: 'claude' CLI not found in PATH. Install Claude Code first."
  exit 1
fi

if [[ ! -f "$PROMPT_FILE" ]]; then
  echo "ERROR: Missing prompt file: $PROMPT_FILE"
  exit 1
fi

mkdir -p "$LOGS_DIR"

# ── Lock ──────────────────────────────────────────────────────────────────────

if [[ -f "$LOCK_FILE" ]]; then
  old_pid=$(cat "$LOCK_FILE")
  if kill -0 "$old_pid" 2>/dev/null; then
    echo "ERROR: priority-scan already running (PID $old_pid). Remove $LOCK_FILE if stale."
    exit 1
  else
    echo "WARN: Stale lock (PID $old_pid not running). Removing."
    rm -f "$LOCK_FILE"
  fi
fi
echo "$$" > "$LOCK_FILE"
trap 'rm -f "$LOCK_FILE"' EXIT

# ── Dry run ───────────────────────────────────────────────────────────────────

if [[ "$DRY_RUN" == "true" ]]; then
  echo "=== DRY RUN — priority-scan ==="
  echo "Date:    $DATE"
  echo "Targets: Analysis Group, IQVIA, Costello Medical, Frontier Economics, Charles River Associates"
  echo "Prompt:  $PROMPT_FILE"
  echo "Log:     $LOGS_DIR/priority-scan-${TIMESTAMP}.log"
  [[ -n "$MODEL" ]] && echo "Model:   $MODEL"
  exit 0
fi

# ── Launch worker ─────────────────────────────────────────────────────────────

LOG_FILE="$LOGS_DIR/priority-scan-${TIMESTAMP}.log"

echo "╔══════════════════════════════════════════════════════╗"
echo "║  career-ops priority scan — $(date '+%Y-%m-%d %H:%M')         ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""
echo "Targets: Analysis Group | IQVIA | Costello Medical | Frontier Economics | Charles River"
echo "Log:     $LOG_FILE"
echo ""

claude_args=(-p --dangerously-skip-permissions)
[[ -n "$MODEL" ]] && claude_args+=(--model "$MODEL")
claude_args+=(
  --append-system-prompt-file "$PROMPT_FILE"
  "Run the priority company scan. Project directory: ${PROJECT_DIR}. Date: ${DATE}. Check all 5 priority companies for new roles, evaluate every net-new role, and write results."
)

cd "$PROJECT_DIR"
claude "${claude_args[@]}" > "$LOG_FILE" 2>&1
EXIT_CODE=$?

echo ""

if [[ $EXIT_CODE -ne 0 ]]; then
  echo "❌ Priority worker failed (exit code $EXIT_CODE). Log: $LOG_FILE"
  exit $EXIT_CODE
fi

echo "✅ Priority worker completed."
echo ""

# ── Merge tracker additions ───────────────────────────────────────────────────

echo "=== Merging tracker additions ==="
node merge-tracker.mjs
echo ""

# ── Verify pipeline ───────────────────────────────────────────────────────────

echo "=== Verifying pipeline integrity ==="
node verify-pipeline.mjs || echo "⚠️  Verification found issues (see above)"
echo ""

# ── Ranked summary ────────────────────────────────────────────────────────────

echo "═══════════════════════════════════════════════════════"
echo "PRIORITY SCAN COMPLETE — ${DATE}"
echo "═══════════════════════════════════════════════════════"
echo ""

declare -A TIER_PRIORITY=()
declare -A TIER_APPLY=()
declare -A TIER_CONSIDER=()
declare -A TIER_LOW=()

for report in "$PROJECT_DIR"/reports/*-"${DATE}".md; do
  [[ -f "$report" ]] || continue
  score=$(grep -m1 '^\*\*Score:\*\*' "$report" 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -1 || true)
  [[ -z "$score" ]] && continue
  company=$(grep -m1 '^# Evaluation:' "$report" 2>/dev/null | sed 's/# Evaluation: //' | cut -d'—' -f1 | xargs || true)
  role=$(grep -m1 '^# Evaluation:' "$report" 2>/dev/null | sed 's/.*— //' | xargs || true)
  num=$(basename "$report" | cut -d'-' -f1)

  # Only show reports from priority companies
  case "$company" in
    *"Analysis Group"*|*"IQVIA"*|*"Costello"*|*"Frontier"*|*"Charles River"*) ;;
    *) continue ;;
  esac

  entry="  ${score}/5  ${company}  |  ${role}  |  Report #${num}"

  if (( $(echo "$score >= 4.0" | bc -l 2>/dev/null || echo 0) )); then
    TIER_PRIORITY["$num"]="$entry"
  elif (( $(echo "$score >= 3.5" | bc -l 2>/dev/null || echo 0) )); then
    TIER_APPLY["$num"]="$entry"
  elif (( $(echo "$score >= 3.0" | bc -l 2>/dev/null || echo 0) )); then
    TIER_CONSIDER["$num"]="$entry"
  else
    TIER_LOW["$num"]="$entry"
  fi
done

if (( ${#TIER_PRIORITY[@]} > 0 )); then
  echo "🔴 PRIORITY — Apply immediately (4.0+)"
  for key in $(echo "${!TIER_PRIORITY[@]}" | tr ' ' '\n' | sort -rn); do
    echo "${TIER_PRIORITY[$key]}"
  done
  echo ""
fi

if (( ${#TIER_APPLY[@]} > 0 )); then
  echo "🟡 APPLY — Worth applying (3.5–3.9)"
  for key in $(echo "${!TIER_APPLY[@]}" | tr ' ' '\n' | sort -rn); do
    echo "${TIER_APPLY[$key]}"
  done
  echo ""
fi

if (( ${#TIER_CONSIDER[@]} > 0 )); then
  echo "🟢 CONSIDER — Plausible fit (3.0–3.4)"
  for key in $(echo "${!TIER_CONSIDER[@]}" | tr ' ' '\n' | sort -rn); do
    echo "${TIER_CONSIDER[$key]}"
  done
  echo ""
fi

if (( ${#TIER_LOW[@]} > 0 )); then
  echo "⚪ LOW FIT (<3.0) — In tracker, you decide"
  for key in $(echo "${!TIER_LOW[@]}" | tr ' ' '\n' | sort -rn); do
    echo "${TIER_LOW[$key]}"
  done
  echo ""
fi

total_new=$(( ${#TIER_PRIORITY[@]} + ${#TIER_APPLY[@]} + ${#TIER_CONSIDER[@]} + ${#TIER_LOW[@]} ))

if (( total_new == 0 )); then
  echo "No new roles found at priority companies today."
else
  echo "New priority roles found today: ${total_new}"
fi

echo "Log: ${LOG_FILE}"
echo "═══════════════════════════════════════════════════════"
