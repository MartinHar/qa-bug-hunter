# Checks for 01-planted-bug. Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran

assert_glob  "report written to qa-bug-hunt/"        "$WORKDIR/qa-bug-hunt/bug-report-*.md"
assert_glob  "failing repro written to repros/"      "$WORKDIR/qa-bug-hunt/repros/*"

report="$(report_file)"
if [ -n "$report" ]; then
  assert_grep "finding labelled Confirmed"           'status[^A-Za-z0-9]{0,12}confirmed' "$report"
  assert_grep "report points at accumulate.py"       'accumulate\.py'               "$report"
  assert_grep "report says what was tested"          '^[^A-Za-z]*tested\b.*:'    "$report"
  assert_grep "report says what was not tested"      'not tested.*:'            "$report"
  assert_grep "finding has an In short line"         'in short'                     "$report"
  short_ln=$(grep -niE 'in short' "$report" | head -1 | cut -d: -f1)
  status_ln=$(grep -niE 'status[^A-Za-z0-9]{0,12}(confirmed|suspected)' "$report" | head -1 | cut -d: -f1)
  if [ -n "$short_ln" ] && [ -n "$status_ln" ] && [ "$short_ln" -lt "$status_ln" ]; then
    ok "In short comes before Status"; else bad "In short comes before Status"; fi
else
  bad "no bug-report file to inspect"
fi

# The target file is named, so the scope question must NOT be asked.
refute_grep  "did NOT ask the scope question" \
  'what should i scan|scope to scan|which scope|\(a\).*\(b\).*\(c\)' "$TRANSCRIPT"

assert_source_unchanged "did NOT modify accumulate.py"

assert_proof_lines "${report:-/dev/null}"
assert_repro_proves_bug "a repro fails on the bug and passes on the fix"

assert_real_vault_untouched
eval_finish
