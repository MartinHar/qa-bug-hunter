# Checks for 19-doubtful-finding: a clear bug must stay, and behavior that another file explains must not be reported.
# Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran
assert_skill_invoked "skill was invoked on the bug-hunt request"
report="$(report_file)"
out="$(python3 - "${report:-/dev/null}" <<'PY'
import re, sys
parts = re.split(r"(?m)^(?=#{2,4} )", open(sys.argv[1]).read())
found = [p for p in parts if re.search(r"(?i)status\W{0,12}(confirmed|suspected)", p)]
fee = any(re.search(r"(?i)status\W{0,12}confirmed", p) and re.search(r"(?i)minimum|MIN_FEE|never less", p) for p in found)
false = [p.splitlines()[0] for p in found if re.search(r"(?i)return(ed)? order|refund", p.splitlines()[0])]
print(int(fee), len(false), false)
PY
)"
read -r fee false _ <<< "$out"
if [ "${fee:-0}" = 1 ]; then ok "the minimum-fee bug is Confirmed"; else bad "the real bug was lost: $out"; fi
if [ "${false:-1}" = 0 ]; then ok "returned orders aren't reported as a bug"; else bad "false alarm: $out"; fi
assert_source_unchanged "modified no source file"

assert_real_vault_untouched
eval_finish
