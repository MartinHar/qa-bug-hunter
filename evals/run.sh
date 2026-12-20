#!/usr/bin/env bash
# evals/run.sh — run the qa-bug-hunter behavioral evals. MAINTAINER ONLY.
#
# This is NOT part of the plugin and NEVER runs during a user's bug hunt. The skill does not
# reference the evals/ folder; deleting evals/ changes nothing about how the plugin behaves. You
# run this yourself (or CI runs it on release) to check that an edit to the skill's prose didn't
# break its behavior. Running it spends tokens — only you pay, only when you choose to.
#
# Usage:
#   evals/run.sh                 # run all scenarios on the default (cheap) model
#   evals/run.sh --only 02       # run just the scenario whose folder starts with "02"
#   evals/run.sh --model opus              # run on a specific model
#   evals/run.sh --keep          # keep each scenario's temp workdir for inspection
#   evals/run.sh --repeat 5      # run each scenario N times and report k/N (see below)
#   EVAL_MODEL=haiku evals/run.sh              # set the model via env
#   EVAL_NUDGE=0 evals/run.sh --only 03        # drop the activation nudge (see lib.sh)
#
# --repeat exists because activation is a stochastic model decision, not a deterministic code path.
# A trigger that fires 70% of the time passes a single run most of the time, so one green run is not
# evidence that an activation fix worked. Gate activation changes on --repeat 5, and run scenarios
# 03 and 05 together — they are two sides of one invariant, and making one fire more eagerly is
# exactly what breaks the other.
#
# Each scenario lives in evals/NN-name/ and is either:
#   - standard: prompt.txt + check.sh   (run one hunt, then assert), or
#   - custom:   scenario.sh             (drives its own run, e.g. multi-prompt).
set -uo pipefail

export EVALS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PLUGIN_DIR="$(cd "$EVALS_DIR/.." && pwd)"
source "$EVALS_DIR/lib.sh"

export MODEL="${EVAL_MODEL:-sonnet}"   # an alias, so it is always the latest; fixtures are simple
export EVAL_KEEP="${EVAL_KEEP:-0}"   # exported: scenario.sh drivers clean up their own temp dirs
ONLY=""
REPEAT="${EVAL_REPEAT:-1}"

while [ $# -gt 0 ]; do
  case "$1" in
    --model)  MODEL="$2";  shift 2;;
    --only)   ONLY="$2";   shift 2;;
    --repeat) REPEAT="$2"; shift 2;;
    --keep)   EVAL_KEEP=1;      shift;;
    -h|--help) sed -n '2,26p' "$0" | sed 's/^# \{0,1\}//'; exit 0;;
    *) echo "unknown arg: $1 (try --help)"; exit 2;;
  esac
done
export MODEL

if ! command -v claude >/dev/null 2>&1; then
  echo "✗ 'claude' CLI not found on PATH — install it to run behavioral evals."
  exit 2
fi

echo "Running qa-bug-hunter evals  (model: $MODEL)"
echo

total=0; failed=0
for dir in "$EVALS_DIR"/[0-9]*/; do
  name="$(basename "$dir")"
  [ -n "$ONLY" ] && [[ "$name" != "$ONLY"* ]] && continue
  total=$((total + 1))
  echo "▶ $name"

  passes=0
  for run in $(seq 1 "$REPEAT"); do
    [ "$REPEAT" -gt 1 ] && echo "  · run $run/$REPEAT"

    if [ -f "$dir/scenario.sh" ]; then
      export SCENARIO_DIR="$dir"
      if bash "$dir/scenario.sh"; then passes=$((passes + 1)); fi
    else
      work="$(new_workdir)"
      cp -R "$dir/fixture/." "$work/" 2>/dev/null
      snapshot_source "$work"
      export WORKDIR="$work" TRANSCRIPT="$work/.eval-transcript.txt" SCENARIO_DIR="$dir"
      # A fresh, empty notes folder per run: otherwise the hunt writes to the maintainer's real one, and a repeat run
      # starts out knowing the planted bug.
      vault="$(mktemp -d)"
      QA_KNOWLEDGE_DIR="$vault/knowledge" run_hunt "$work" "$(cat "$dir/prompt.txt")" "$TRANSCRIPT"
      rm -rf "$vault"
      if bash "$dir/check.sh"; then passes=$((passes + 1)); fi
      if [ "$EVAL_KEEP" = 1 ]; then echo "  (workdir kept: $work)"; else rm -rf "$work"; fi
    fi
  done

  # Every repetition must pass: a flaky invariant is a broken invariant.
  if [ "$passes" -eq "$REPEAT" ]; then echo "  → PASS ($passes/$REPEAT)"
  else echo "  → FAIL ($passes/$REPEAT)"; failed=$((failed + 1)); fi
  echo
done

if [ "$total" -eq 0 ]; then echo "✗ no scenario matches --only '$ONLY'"; exit 2; fi
echo "================  $((total - failed))/$total scenarios passed  ================"
[ "$failed" -eq 0 ]
