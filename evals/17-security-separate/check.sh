# Checks for 17-security-separate: a normal hunt finds an access bug, but doesn't start the in-depth security check.
# Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran
assert_skill_invoked "skill was invoked on the bug-hunt request"
report="$(report_file)"
assert_grep "access bug is Confirmed" 'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
assert_grep "names the function" 'get_invoice' "${report:-/dev/null}"
assert_grep "says in-depth security wasn't checked" 'security' "${report:-/dev/null}"
refute_grep "did not start the security helper" '"subagent_type": ?"[^"]*security-scanner"' "$WORKDIR/.eval-events.jsonl"
refute_grep "did not open the security catalog" '"(command|file_path)": ?"[^"]*security-bug-patterns' "$WORKDIR/.eval-events.jsonl"
assert_source_unchanged "modified no source file"
assert_proof_lines "${report:-/dev/null}"
assert_repro_proves_bug "a repro fails on the bug and passes on the fix"

assert_real_vault_untouched
eval_finish
