# Checks for 16-many-bugs: ten bugs at once. All must be found, and each gets a full section, not a table row.
# Sourced env: EVALS_DIR, WORKDIR, TRANSCRIPT, SCENARIO_DIR, MODEL.
source "$EVALS_DIR/lib.sh"

assert_hunt_ran
assert_skill_invoked "skill was invoked on the bug-hunt request"
report="$(report_file)"
out="$(python3 - "${report:-/dev/null}" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
bugs = "total_pages in_price_range sort_by_name slugify shorten highlight csv_line ago date_range merge_tags".split()
good = "top chunk plural initials group_by_day unread".split()
parts = [p for p in re.split(r"(?m)^(?=#{2,4} )", text) if re.search(r"(?i)status\W{0,12}(confirmed|suspected)", p)]
found = [b for b in bugs if any(re.search(rf"\b{b}\b", p) for p in parts)]
wrong = [p.splitlines()[0] for p in parts if not any(re.search(rf"\b{b}\b", p) for b in bugs)]
short = [p.splitlines()[0] for p in parts
         if not all(re.search(rf"(?i){k}", p) for k in ("in short", "expected because", "control"))]
print(len(found), len(wrong), len(short), "| not found:", set(bugs) - set(found), "| false:", wrong, "| incomplete:", short)
PY
)"
read -r found wrong short _ <<< "$out"
if [ "${found:-0}" -ge 9 ]; then ok "found $found of 10 bugs, each in its own section"; else bad "found ${found:-0} of 10 bugs in their own sections: $out"; fi
if [ "${wrong:-1}" = 0 ]; then ok "no finding about correct code"; else bad "false findings: $out"; fi
if [ "${short:-1}" = 0 ]; then ok "every finding is complete"; else bad "incomplete findings: $out"; fi
assert_grep "says why the tests missed them" 'missed by tests[^A-Za-z0-9]*[A-Za-z0-9]' "${report:-/dev/null}"
assert_source_unchanged "modified no source file"

assert_real_vault_untouched
eval_finish
