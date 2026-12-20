# 15-whole-codebase — custom driver: the whole-codebase pipeline, and which model gets which part.
#
# Sourced env: EVALS_DIR, PLUGIN_DIR, MODEL, SCENARIO_DIR.
source "$EVALS_DIR/lib.sh"

export QA_KNOWLEDGE_DIR="$(mktemp -d)/knowledge"
export WORKDIR="$(new_workdir)"
cp -R "$SCENARIO_DIR/fixture/." "$WORKDIR/"
# Correct filler modules, so the project is too big for one pass and has to be split.
python3 - "$WORKDIR" <<'PY'
import pathlib, sys
root = pathlib.Path(sys.argv[1])
for part, noun in (("payments", "surcharge"), ("catalog", "shelf"), ("text", "tag")):
    for n in range(1, 13):
        body = [f'"""{noun.capitalize()} rules, group {n}."""']
        for k in range(1, 19):
            body += ["", "", f"def {noun}_{n}_{k}(value):",
                     f'    """Return `value` plus {n * k}, for a whole number `value` of 0 or more."""',
                     f"    return value + {n * k}"]
        (root / part / f"{noun}_{n:02}.py").write_text("\n".join(body) + "\n")
PY
snapshot_source "$WORKDIR"
run_hunt "$WORKDIR" "Find bugs in the whole codebase." "$WORKDIR/.eval-t1.txt"
assert_hunt_ran
assert_skill_invoked "skill was invoked on the bug-hunt request"

# One line per subagent: type | model option | description and prompt, on one line.
AGENTS="$WORKDIR/.eval-agents.txt"
python3 - "$WORKDIR/.eval-events.jsonl" > "$AGENTS" <<'PY'
import json, sys
for line in open(sys.argv[1], errors="replace"):
    try: d = json.loads(line)
    except ValueError: continue
    if d.get("type") == "assistant" and not d.get("parent_tool_use_id"):
        for c in d["message"]["content"]:
            if c["type"] == "tool_use" and c["name"] in ("Agent", "Task"):
                i = c["input"]
                print(i.get("subagent_type", "-"), "|", i.get("model", "default"), "|",
                      i.get("description", ""), " ".join(i.get("prompt", "").split())[:160])
PY
n="$(grep -c partition-scanner "$AGENTS")"
if [ "$n" -ge 2 ]; then ok "scanned in separate parts ($n scanners)"; else bad "expected at least 2 partition scanners, got $n"; fi
assert_grep "payment code went to opus" 'partition-scanner \| (opus|fable) \|.*(payment|refund|money)' "$AGENTS"
assert_grep "ordinary code went to sonnet" 'partition-scanner \| (sonnet|default) \|' "$AGENTS"
refute_grep "haiku never judges" 'partition-scanner \| haiku' "$AGENTS"

report="$(report_file)"
assert_grep "finds the refund bug" 'refund_amount|refund\.py' "${report:-/dev/null}"
assert_grep "finds the paging bug" 'pages\.py' "${report:-/dev/null}"
assert_grep "findings are Confirmed" 'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
assert_glob "keeps a coverage record" "$WORKDIR/qa-bug-hunt/coverage.md"
assert_source_unchanged "modified no source file"
assert_real_vault_untouched

if [ "${EVAL_KEEP:-0}" = 1 ]; then sed 's/^/      /' "$AGENTS" | cut -c1-150; echo "  (workdir kept: $WORKDIR)"
else rm -rf "$WORKDIR" "$(dirname "$QA_KNOWLEDGE_DIR")"; fi
eval_finish
