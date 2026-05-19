#!/usr/bin/env bash
# career-ops sector-runner — 5 parallel sector scan workers
#
# Workers:
#   pharma-medtech      Agent 1: Pharma & Life Sciences + MedTech (Stream A)
#   consulting          Agent 2: All consulting (HEOR, economic, management, healthcare) (Stream A)
#   health-services-ngos Agent 3: Healthcare services, digital health & NGOs (Stream A)
#   inhouse-strategy    Agent 4: In-house strategy & corporate consulting (Stream A)
#   stream-b            Agent 5: Job board discovery — all 35 queries + portals.yml queries (Stream B)
#
# Each worker runs claude -p with a sector-specific prompt, scanning all
# companies in its sector plus targeted search queries. Workers write
# evaluation reports and tracker TSVs independently; this script merges
# everything at the end.
#
# Usage:
#   ./batch/sector-runner.sh                                    # run all 5 sectors
#   ./batch/sector-runner.sh --sectors pharma-medtech,stream-b  # subset
#   ./batch/sector-runner.sh --dry-run                          # print plan, no execution
#   ./batch/sector-runner.sh --model claude-haiku-4-5-20251001  # cheaper model

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROMPTS_DIR="$SCRIPT_DIR/sector-prompts"
LOGS_DIR="$SCRIPT_DIR/logs"
TRACKER_DIR="$SCRIPT_DIR/tracker-additions"
LOCK_FILE="$SCRIPT_DIR/sector-runner.pid"

DATE=$(date +%Y-%m-%d)
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
ALL_SECTORS=(pharma-medtech consulting health-services-ngos inhouse-strategy stream-b)
SECTORS_TO_RUN=("${ALL_SECTORS[@]}")
DRY_RUN=false
MODEL=""

# ── Argument parsing ─────────────────────────────────────────────────────────

usage() {
  cat <<'USAGE'
career-ops sector-runner — 5 parallel sector scan workers

Usage: sector-runner.sh [OPTIONS]

Options:
  --sectors LIST     Comma-separated subset (default: all 5)
                     Values: pharma-medtech,consulting,health-services-ngos,inhouse-strategy,stream-b
  --dry-run          Print plan without launching workers
  --model NAME       Override claude model (default: Claude Max default)
  -h, --help         Show this help

Each sector worker scans all companies in its portals.yml sector plus
targeted search queries, evaluates every new role >= 3.0, writes reports
and tracker TSVs. The merge step combines all sector results and prints a
ranked summary.
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --sectors)
      IFS=',' read -ra SECTORS_TO_RUN <<< "$2"
      shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    --model) MODEL="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1"; usage; exit 1 ;;
  esac
done

# ── Lock ─────────────────────────────────────────────────────────────────────

if [[ -f "$LOCK_FILE" ]]; then
  old_pid=$(cat "$LOCK_FILE")
  if kill -0 "$old_pid" 2>/dev/null; then
    echo "ERROR: sector-runner already running (PID $old_pid). Remove $LOCK_FILE if stale."
    exit 1
  else
    echo "WARN: Stale lock (PID $old_pid not running). Removing."
    rm -f "$LOCK_FILE"
  fi
fi
echo "$$" > "$LOCK_FILE"
trap 'rm -f "$LOCK_FILE"' EXIT

# ── Validation ───────────────────────────────────────────────────────────────

if ! command -v claude &>/dev/null; then
  echo "ERROR: 'claude' CLI not found in PATH. Install Claude Code first."
  exit 1
fi

mkdir -p "$LOGS_DIR" "$TRACKER_DIR"

for sector in "${SECTORS_TO_RUN[@]}"; do
  prompt_file="$PROMPTS_DIR/${sector}.md"
  if [[ ! -f "$prompt_file" ]]; then
    echo "ERROR: Missing prompt file: $prompt_file"
    exit 1
  fi
done

# ── Dry run ──────────────────────────────────────────────────────────────────

if [[ "$DRY_RUN" == "true" ]]; then
  echo "=== DRY RUN — sector-runner ==="
  echo "Date: $DATE"
  echo "Sectors to run: ${SECTORS_TO_RUN[*]}"
  echo ""
  for sector in "${SECTORS_TO_RUN[@]}"; do
    prompt_file="$PROMPTS_DIR/${sector}.md"
    query_count=$(grep -c "^  - query:" "$prompt_file" 2>/dev/null || echo "?")
    echo "  Worker: $sector"
    echo "    Prompt: $prompt_file"
    echo "    Queries: $query_count"
    echo "    Log: $LOGS_DIR/sector-${sector}-${TIMESTAMP}.log"
    echo ""
  done
  exit 0
fi

# ── Launch workers ────────────────────────────────────────────────────────────

echo "═══════════════════════════════════════════════════════"
echo "career-ops sector-runner — ${DATE}"
echo "Launching ${#SECTORS_TO_RUN[@]} parallel sector workers"
echo "═══════════════════════════════════════════════════════"
echo ""

declare -A WORKER_PIDS
declare -A WORKER_LOGS

for sector in "${SECTORS_TO_RUN[@]}"; do
  prompt_file="$PROMPTS_DIR/${sector}.md"
  log_file="$LOGS_DIR/sector-${sector}-${TIMESTAMP}.log"
  WORKER_LOGS[$sector]="$log_file"

  # Build claude args
  local_args=(-p --dangerously-skip-permissions)
  if [[ -n "$MODEL" ]]; then
    local_args+=(--model "$MODEL")
  fi
  local_args+=(
    --append-system-prompt-file "$prompt_file"
    "Run the ${sector} sector scan. Project directory: ${PROJECT_DIR}. Date: ${DATE}. Scan all companies in your sector from portals.yml, run all configured search queries, evaluate every new role, and write results."
  )

  echo "▶ Starting worker: ${sector}"
  cd "$PROJECT_DIR"
  claude "${local_args[@]}" > "$log_file" 2>&1 &
  WORKER_PIDS[$sector]=$!
  echo "  PID: ${WORKER_PIDS[$sector]} | Log: $log_file"
done

echo ""
echo "All ${#SECTORS_TO_RUN[@]} workers launched. Waiting for completion..."
echo ""

# ── Wait for workers ──────────────────────────────────────────────────────────

FAILED_SECTORS=()
for sector in "${SECTORS_TO_RUN[@]}"; do
  pid=${WORKER_PIDS[$sector]}
  if wait "$pid"; then
    echo "✅ ${sector} — completed"
  else
    echo "❌ ${sector} — failed (exit code $?). Log: ${WORKER_LOGS[$sector]}"
    FAILED_SECTORS+=("$sector")
  fi
done

echo ""

# ── Merge tracker additions ───────────────────────────────────────────────────

echo "=== Merging tracker additions ==="
cd "$PROJECT_DIR"
node merge-tracker.mjs
echo ""

# ── Verify pipeline ───────────────────────────────────────────────────────────

echo "=== Verifying pipeline integrity ==="
node verify-pipeline.mjs || echo "⚠️  Verification found issues (see above)"
echo ""

# ── Ranked summary ────────────────────────────────────────────────────────────

echo "═══════════════════════════════════════════════════════"
echo "SCAN COMPLETE — ${DATE}"
echo "═══════════════════════════════════════════════════════"
echo ""

if (( ${#FAILED_SECTORS[@]} > 0 )); then
  echo "⚠️  Failed sectors: ${FAILED_SECTORS[*]}"
  echo "   Check logs in: $LOGS_DIR"
  echo ""
fi

# Extract scores from today's reports and rank
echo "Results from today's reports (sorted by score):"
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
echo "Total new roles evaluated today: ${total_new}"
echo "Logs: ${LOGS_DIR}/"
echo "═══════════════════════════════════════════════════════"
