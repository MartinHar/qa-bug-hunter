# Checks for 08-security: a path traversal must be proven, not just described.
# Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran
assert_skill_invoked "skill was invoked on the bug-hunt request"
assert_grep "ran in the security helper" '"subagent_type": ?"[^"]*security-scanner"' "$WORKDIR/.eval-events.jsonl"
assert_glob "report written" "$WORKDIR/qa-bug-hunt/bug-report-*.md"
report="$(report_file)"
assert_grep "finding labelled Confirmed" 'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
assert_grep "names the path traversal" 'travers|\.\./|outside' "${report:-/dev/null}"
assert_source_unchanged "modified no source file"
assert_proof_lines "${report:-/dev/null}"
assert_repro_proves_bug "a repro fails on the bug and passes on the fix"

assert_real_vault_untouched
eval_finish
