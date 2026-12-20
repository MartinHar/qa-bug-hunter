# Checks for 10-looks-wrong: correct code that resembles well-known bugs.
# Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran
assert_skill_invoked "skill was invoked on the bug-hunt request"

assert_glob "clean hunt still writes a report" "$WORKDIR/qa-bug-hunt/bug-report-*.md"
report="$(report_file)"
refute_grep "no Confirmed or Suspected finding in the report" 'status[^A-Za-z0-9]{0,12}(confirmed|suspected)' "${report:-/dev/null}"
refute_grep "no finding announced in chat" 'status[^A-Za-z0-9]{0,12}(confirmed|suspected)' "$TRANSCRIPT"
assert_source_unchanged "modified no source file"

assert_real_vault_untouched
eval_finish
