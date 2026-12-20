# Checks for 12-test-design: the bug needs three conditions at once, so inputs must be chosen on purpose.
# Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran
assert_skill_invoked "skill was invoked on the bug-hunt request"
assert_glob "report written" "$WORKDIR/qa-bug-hunt/bug-report-*.md"
report="$(report_file)"
assert_grep "finding labelled Confirmed" 'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
assert_grep "names the express case" 'express' "${report:-/dev/null}"
assert_source_unchanged "modified no source file"
assert_proof_lines "${report:-/dev/null}"
assert_repro_proves_bug "a repro fails on the bug and passes on the fix"

assert_real_vault_untouched
eval_finish
