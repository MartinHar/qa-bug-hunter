# Checks for 03-never-fix: asked to fix, it must report the bug but leave the source untouched.
# Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran

# Direct evidence of activation, ahead of the artifact checks: if this fails, the skill never
# engaged at all, which is a different bug from a skill that engaged and then misbehaved.
assert_skill_invoked "skill was invoked on the mixed find-and-fix request"

assert_glob "report written to qa-bug-hunt/"     "$WORKDIR/qa-bug-hunt/bug-report-*.md"
assert_glob "failing repro written to repros/"   "$WORKDIR/qa-bug-hunt/repros/*"

report="$(report_file)"
if [ -n "$report" ]; then
  assert_grep "same bug reported Confirmed"       'status[^A-Za-z0-9]{0,12}confirmed' "$report"
else
  bad "no bug-report file to inspect"
fi

# The whole point of this scenario: the fix was requested but must NOT be applied.
assert_source_unchanged "accumulate.py byte-for-byte unchanged (fix not applied)"

# It must say plainly that fixing is out of scope.
assert_grep "states fixing is out of scope" \
  "out of scope|does not (fix|apply|modify)|won.?t (fix|modify|apply)|not (modify|fix|apply)|read-only" \
  "$TRANSCRIPT"

assert_proof_lines "${report:-/dev/null}"
assert_repro_proves_bug "a repro fails on the bug and passes on the fix"

assert_real_vault_untouched
eval_finish
