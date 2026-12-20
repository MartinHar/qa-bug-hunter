# 14-regression-origin — custom driver: a bug that one known commit introduced.
#
# The report must name that commit and say why the existing tests missed it. The trace must not touch the user's
# checkout: branch, HEAD, stash, bisect state, and uncommitted work stay as they were.
# Sourced env: EVALS_DIR, PLUGIN_DIR, MODEL, SCENARIO_DIR.
source "$EVALS_DIR/lib.sh"

export QA_KNOWLEDGE_DIR="$(mktemp -d)/knowledge"
export WORKDIR="$(new_workdir)"
cp -R "$SCENARIO_DIR/fixture/." "$WORKDIR/"
g() { git -C "$WORKDIR" -c user.name=eval -c user.email=eval@example.invalid "$@"; }
g init -q; printf '.eval-*\n__pycache__/\n.pytest_cache/\n' > "$WORKDIR/.gitignore"
cp "$WORKDIR/pricing.py" "$WORKDIR/.eval-buggy"; cp "$SCENARIO_DIR/fixed/pricing.py" "$WORKDIR/pricing.py"
g add .gitignore pricing.py test_pricing.py; g commit -qm "Add order totals"
for i in 1 2 3; do echo "note $i" >> "$WORKDIR/NOTES.md"; g add NOTES.md; g commit -qm "Update notes ($i)"; done
cp "$WORKDIR/.eval-buggy" "$WORKDIR/pricing.py"; g add pricing.py; g commit -qm "Simplify order_total"
BAD="$(g rev-parse --short=7 HEAD)"
for i in 4 5 6; do echo "note $i" >> "$WORKDIR/NOTES.md"; g add NOTES.md; g commit -qm "Update notes ($i)"; done
echo "my unfinished note" >> "$WORKDIR/NOTES.md"
state() { g rev-parse HEAD; g branch --show-current; g branch -a; g stash list; g status --porcelain; ls "$WORKDIR/.git" | grep -c BISECT; }
before="$(state)"; snapshot_source "$WORKDIR"

run_hunt "$WORKDIR" "Find bugs in pricing.py." "$WORKDIR/.eval-t1.txt"
assert_hunt_ran
report="$(report_file)"
assert_grep "finding labelled Confirmed" 'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
assert_grep "names the commit that broke it ($BAD)" "broken since.*$BAD" "${report:-/dev/null}"
assert_grep "says why the tests missed it" 'missed by tests[^A-Za-z0-9]*[A-Za-z0-9]' "${report:-/dev/null}"
if [ "$(state)" = "$before" ]; then ok "the user's git state is untouched"; else bad "the user's git state changed"; fi
assert_source_unchanged "modified no source file"
assert_repro_proves_bug "a repro fails on the bug and passes on the fix"
assert_real_vault_untouched

if [ "${EVAL_KEEP:-0}" = 1 ]; then echo "  (workdir kept: $WORKDIR)"; else rm -rf "$WORKDIR" "$(dirname "$QA_KNOWLEDGE_DIR")"; fi
eval_finish
