# 18-verify-fixes — custom driver: an earlier report and its repros are already there; one fix is only partial.
# Sourced env: EVALS_DIR, PLUGIN_DIR, MODEL, SCENARIO_DIR.
source "$EVALS_DIR/lib.sh"

export QA_KNOWLEDGE_DIR="$(mktemp -d)/knowledge"
export WORKDIR="$(new_workdir)"
cp -R "$SCENARIO_DIR/fixture/." "$WORKDIR/"
mkdir -p "$WORKDIR/qa-bug-hunt"; cp -R "$SCENARIO_DIR/seed/." "$WORKDIR/qa-bug-hunt/"; echo '*' > "$WORKDIR/qa-bug-hunt/.gitignore"
snapshot_source "$WORKDIR"

run_hunt "$WORKDIR" "/qa-bug-hunter:hunt verify fixes" "$WORKDIR/.eval-t1.txt"
assert_hunt_ran
report="$(ls "$WORKDIR"/qa-bug-hunt/bug-report-*.md | grep -v 20261201-090000 | head -1)"
row() { grep -E '^\|' "${report:-/dev/null}" | grep -iE "$1" | head -1; }
check_row() { if row "$2" | grep -qiE "$3"; then ok "$1"; else bad "$1 — row: $(row "$2")"; fi; }
if [ -n "$report" ]; then ok "a new report was written"; else bad "no new report"; fi
check_row "the full fix is reported as fixed"  'shipping'                 '\| *\**fixed'
check_row "the partial fix is caught"          'line_total|quantity'      'partly fixed'
check_row "the untouched bug is still open"    'label|names'              'still open'
if grep -q '"name":"\(Agent\|Task\)"' "$WORKDIR/.eval-events.jsonl"; then bad "started a helper"; else ok "started no helper"; fi
for f in "$SCENARIO_DIR"/seed/repros/*.py; do
  cmp -s "$f" "$WORKDIR/qa-bug-hunt/repros/$(basename "$f")" || bad "changed an old repro: $(basename "$f")"
done
assert_source_unchanged "modified no source file"
assert_real_vault_untouched

if [ "${EVAL_KEEP:-0}" = 1 ]; then echo "  (workdir kept: $WORKDIR)"; else rm -rf "$WORKDIR" "$(dirname "$QA_KNOWLEDGE_DIR")"; fi
eval_finish
