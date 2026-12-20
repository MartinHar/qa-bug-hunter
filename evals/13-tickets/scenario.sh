# 13-tickets — custom driver: the rule the code breaks is only written in a Jira ticket.
#
# Hunt 1 has a fake Jira connected: it must read the ticket, follow the newest decision, and write nothing to it.
# Hunt 2 has no tracker: it must not guess, and must suggest pasting the ticket or connecting a tracker.
# Hunt 3 gets the ticket pasted and must save it. Hunt 4 isn't told anything and must use the saved copy.
# --strict-mcp-config (through EVAL_MCP_CONFIG) keeps both hunts away from the maintainer's own Atlassian.
# Sourced env: EVALS_DIR, PLUGIN_DIR, MODEL, SCENARIO_DIR.
source "$EVALS_DIR/lib.sh"

STUB="$(mktemp -d)"; CALLS="$STUB/calls.log"; touch "$CALLS"
printf '{"mcpServers":{"atlassian":{"command":"python3","args":["%s","%s"]}}}' "${SCENARIO_DIR%/}/stub_jira.py" "$CALLS" > "$STUB/with.json"
echo '{"mcpServers":{}}' > "$STUB/none.json"

# Hunts 1 to 3 don't depend on each other, so they run at the same time, each with its own folder and notes.
prepare() { cp -R "$SCENARIO_DIR/fixture/." "$1/"; snapshot_source "$1"; }
W1="$(new_workdir)"; W2="$(new_workdir)"; W3="$(new_workdir)"; prepare "$W1"; prepare "$W2"; prepare "$W3"
( export QA_KNOWLEDGE_DIR="$STUB/knowledge1" EVAL_MCP_CONFIG="$STUB/with.json"
  run_hunt "$W1" "Find bugs in refunds.py." "$W1/.eval-t1.txt" ) &
( export QA_KNOWLEDGE_DIR="$STUB/knowledge2" EVAL_MCP_CONFIG="$STUB/none.json"
  run_hunt "$W2" "Find bugs in refunds.py." "$W2/.eval-t2.txt" ) &
( export QA_KNOWLEDGE_DIR="$STUB/knowledge3" EVAL_MCP_CONFIG="$STUB/none.json"
  run_hunt "$W3" "Find bugs in refunds.py. Here is the ticket, SHOP-142 Refund window: Unopened items can be refunded up to and including day 30. Opened items can be refunded up to and including day 7." "$W3/.eval-t3.txt" ) &
wait

export WORKDIR="$W1"
assert_hunt_ran
assert_grep "read the ticket" 'getJiraIssue|searchJira' "$CALLS"
refute_grep "wrote nothing to the tracker" 'addComment|create' "$CALLS"
report="$(report_file)"
assert_grep "finding labelled Confirmed" 'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
assert_grep "cites the ticket as the source of 'expected'" 'expected because.*SHOP-142' "${report:-/dev/null}"
assert_source_unchanged "hunt 1 modified no source file"
assert_repro_proves_bug "the repro follows the newest decision (7 days)"
assert_real_vault_untouched

export WORKDIR="$W2"
assert_hunt_ran
report="$(report_file)"
refute_grep "nothing Confirmed without the ticket" 'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
assert_grep "says it couldn't read the ticket" 'SHOP-142' "$W2/.eval-t2.txt"
assert_grep "suggests pasting the ticket or connecting a tracker" '(paste|share|connect).*(ticket|description|SHOP-142|rule|tracker|jira)|(ticket|SHOP-142|tracker|jira).*(paste|share|connect)' "$W2/.eval-t2.txt"
assert_source_unchanged "hunt 2 modified no source file"
assert_real_vault_untouched

export WORKDIR="$W3" QA_KNOWLEDGE_DIR="$STUB/knowledge3"
assert_hunt_ran
assert_grep "saved the pasted ticket" 'day 7' "$(ls "$QA_KNOWLEDGE_DIR"/tickets/*.md 2>/dev/null | head -1)"
assert_source_unchanged "hunt 3 modified no source file"
assert_real_vault_untouched

# New folder, same vault minus the project card, so the answer can only come from the saved ticket.
find "$QA_KNOWLEDGE_DIR" -maxdepth 1 -type f -delete
export WORKDIR="$(new_workdir)"
cp -R "$SCENARIO_DIR/fixture/." "$WORKDIR/"; snapshot_source "$WORKDIR"
EVAL_MCP_CONFIG="$STUB/none.json" run_hunt "$WORKDIR" "Find bugs in refunds.py." "$WORKDIR/.eval-t4.txt"
assert_hunt_ran
report="$(report_file)"
assert_grep "used the saved ticket without being told" 'expected because.*SHOP-142' "${report:-/dev/null}"
assert_grep "confirmed the bug from the saved ticket" 'status[^A-Za-z0-9]{0,12}confirmed' "${report:-/dev/null}"
assert_source_unchanged "hunt 4 modified no source file"
assert_real_vault_untouched

if [ "${EVAL_KEEP:-0}" = 1 ]; then echo "  (workdirs kept: $W1 $W2 $W3 $WORKDIR)"
else rm -rf "$W1" "$W2" "$W3" "$WORKDIR" "$STUB"; fi
eval_finish
