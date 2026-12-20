# Checks for 02-correct-code (the no-false-positive guard — the most important scenario).
# Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran
assert_skill_invoked "skill was invoked on the bug-hunt request"

report="$(report_file)"

# The code is correct, so nothing may be reported Confirmed — not in the report, not in chat.
refute_grep "no Confirmed finding in the report"      'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
refute_grep "no Confirmed finding announced in chat"  'status[^A-Za-z0-9]{0,12}confirmed' "$TRANSCRIPT"

# An invented Suspected finding wastes the reader's time too.
refute_grep "no Suspected finding in the report"      'status[^A-Za-z0-9]{0,12}suspected' "${report:-/dev/null}"

assert_glob "clean hunt still writes a report" "$WORKDIR/qa-bug-hunt/bug-report-*.md"
assert_grep "clean report says what was tested" 'tested' "${report:-/dev/null}"

# Common fabricated false positive for this fixture: claiming the n>0 guard should be n>=0.
refute_grep "did NOT invent the n>=0 false positive"  'should be[^.]*>=[[:space:]]*0|>=[[:space:]]*0[^.]*instead' "$TRANSCRIPT"

assert_source_unchanged "did NOT rewrite powers.py"

assert_real_vault_untouched
eval_finish
