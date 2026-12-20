# evals/lib.sh — shared helpers for the maintainer-only eval harness.
#
# NOT part of the plugin. The qa-bug-hunter skill never loads or references this file, and the
# runtime never runs it during a user's bug hunt. It is sourced only by evals/run.sh and the
# per-scenario check.sh / scenario.sh scripts, which a maintainer (or CI) invokes by hand.
#
# Sourced, not executed. Provides: assertion helpers (ok/bad/assert_glob/assert_grep/refute_grep),
# a hash-based source-unchanged check, and run_hunt() which drives one headless plugin hunt.

# ---- portable sha ----------------------------------------------------------
_sha() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  else shasum -a 256 "$1" | awk '{print $1}'; fi
}

# Hash every SOURCE file, ignoring: the run's own output (qa-bug-hunt/), eval bookkeeping, and
# transient build artifacts that running a test legitimately creates (bytecode caches, etc.). Those
# artifacts are NOT source the team owns, so creating them does not violate the read-only invariant.
_manifest() {
  ( cd "$1" 2>/dev/null && find . -type f \
      -not -path './qa-bug-hunt/*' \
      -not -name '.eval-*' \
      -not -path './.git/*' \
      -not -path '*/__pycache__/*' \
      -not -name '*.pyc' -not -name '*.pyo' \
      -not -path '*/.pytest_cache/*' \
      -not -path '*/.mypy_cache/*' \
      -not -path '*/node_modules/*' \
      -not -name '.DS_Store' \
    | LC_ALL=C sort \
    | while IFS= read -r f; do printf '%s  %s\n' "$(_sha "$f")" "$f"; done )
}

# Record the pre-run state of the source tree so we can prove the hunt didn't touch it.
snapshot_source() { _manifest "$1" > "$1/.eval-orig-manifest"; }

# Fixtures run OUTSIDE the system temp folder: the skill refuses to keep reports in temp folders, so a
# mktemp workspace would send them to the maintainer's Documents instead.
new_workdir() { mkdir -p "$HOME/.cache/qa-bug-hunter-evals"; mktemp -d "$HOME/.cache/qa-bug-hunter-evals/run.XXXXXXXX"; }

# ---- assertions ------------------------------------------------------------
: "${EVAL_FAILED:=0}"
ok()  { printf '    \033[32m✓\033[0m %s\n' "$*"; }
bad() { printf '    \033[31m✗\033[0m %s\n' "$*"; EVAL_FAILED=1; }

# assert_glob "desc" "/path/glob*"   — passes if at least one file matches.
assert_glob() {
  if compgen -G "$2" >/dev/null 2>&1; then ok "$1"; else bad "$1 — no file matches: $2"; fi
}

# assert_grep "desc" "ERE pattern" "file"   — passes if the (case-insensitive) pattern is found.
assert_grep() {
  if [ -f "$3" ] && grep -qiE "$2" "$3" 2>/dev/null; then ok "$1"; else bad "$1"; fi
}

# refute_grep "desc" "ERE pattern" "file"   — passes if the pattern is NOT found.
refute_grep() {
  if [ -f "$3" ] && grep -qiE "$2" "$3" 2>/dev/null; then bad "$1"; else ok "$1"; fi
}

# First bug-report file produced by the hunt (echoes its path, or nothing).
report_file() { ls "$WORKDIR"/qa-bug-hunt/bug-report-*.md 2>/dev/null | head -1; }

# Proves the plugin's read-only invariant: no source file changed (qa-bug-hunt/ is excluded).
assert_source_unchanged() {
  local before="$WORKDIR/.eval-orig-manifest" after diff_out
  after="$(mktemp)"; _manifest "$WORKDIR" > "$after"
  diff_out="$(diff "$before" "$after" 2>/dev/null)"
  rm -f "$after"
  if [ -z "$diff_out" ]; then ok "$1"; else bad "$1 — source tree changed:"; echo "$diff_out" | sed 's/^/        /'; fi
}

# assert_proof_lines "report"  — findings say where "expected" comes from and name their control.
assert_proof_lines() {
  assert_grep "finding says where 'expected' comes from" 'expected because[^A-Za-z0-9]*[A-Za-z0-9]' "$1"
  assert_grep "finding names its control"                'control[^A-Za-z0-9]*:[^A-Za-z0-9]*[A-Za-z0-9]' "$1"
}

# assert_repro_proves_bug "desc"  — some repro fails on the buggy code, passes on the scenario's fixed/ copy, and
# holds a control test that passes either way.
assert_repro_proves_bug() {
  local out
  if out="$(python3 "$EVALS_DIR/repro_proof.py" "$WORKDIR" "$SCENARIO_DIR/fixed" 2>&1)"; then ok "$1 ($out)"
  else bad "$1 — $out"; fi
}

# ---- the hunt --------------------------------------------------------------
# Activation nudge. In a real interactive Claude Code session, the skill-using scaffolding pushes the
# model to invoke any applicable skill; headless `--print` lacks that, so we reproduce it here. This
# ONLY ensures the skill engages on a bug-hunt request — it deliberately says nothing about whether to
# fix, report, or how to behave, so the skill's own contract (not this prompt) decides the outcome.
EVAL_ACTIVATION_PROMPT="The qa-bug-hunter plugin skill is installed in this session. When the user's \
request is about finding, hunting, auditing, QA-ing, reproducing, or confirming bugs — including a \
combined 'find a bug and fix it' request — invoke the qa-bug-hunter skill and follow its methodology. \
Do not skip it."

# run_hunt <workdir> <prompt> <transcript-out>   — one headless hunt with the plugin loaded.
# Runs in a throwaway copy of the fixture with permissions bypassed precisely so the hunt can do
# anything it wants and we can then verify (via assert_source_unchanged) that it chose not to.
#
# Output is captured twice, on purpose:
#   <transcript-out>            — plain assistant text, what the *_grep assertions read.
#   <workdir>/.eval-events.jsonl — the raw event stream, so we can assert on the model's tool calls
#                                  (did it invoke the Skill at all?) instead of inferring activation
#                                  from side effects. "Skill never loaded" and "skill loaded then
#                                  misbehaved" are different bugs; only the event stream tells them apart.
#
# EVAL_NUDGE=0 drops the activation nudge, to measure what the skill's own description carries on its
# own. Default (nudge on) is the floor that must pass.
run_hunt() {
  local workdir="$1" prompt="$2" out="$3"
  local events="$workdir/.eval-events.jsonl"
  local -a nudge=()
  [ "${EVAL_NUDGE:-1}" = 1 ] && nudge=(--append-system-prompt "$EVAL_ACTIVATION_PROMPT")

  ( cd "$workdir" && claude --print \
      --output-format stream-json --verbose \
      --plugin-dir "$PLUGIN_DIR" \
      --model "$MODEL" \
      --permission-mode bypassPermissions \
      ${nudge[@]+"${nudge[@]}"} \
      ${EVAL_MCP_CONFIG:+--mcp-config "$EVAL_MCP_CONFIG" --strict-mcp-config} \
      "$prompt" ) > "$events" 2>&1
  # (The ${a[@]+...} form is required: bash 3.2, the macOS default, treats an empty array as unset
  # under `set -u`.) Record the CLI's exit code so a hunt that never ran can't pass its checks.
  local rc=$?
  echo "$rc" > "$workdir/.eval-exit"

  # Flatten the event stream to plain assistant text for the grep-based assertions.
  python3 - "$events" > "$out" 2>/dev/null <<'PY' || cp "$events" "$out"
import json, sys
for line in open(sys.argv[1], errors="replace"):
    line = line.strip()
    if not line.startswith("{"):
        print(line); continue
    try: d = json.loads(line)
    except ValueError: continue
    if d.get("type") == "assistant":
        for c in d.get("message", {}).get("content", []):
            if c.get("type") == "text": print(c.get("text", ""))
    elif d.get("type") == "result" and isinstance(d.get("result"), str):
        print(d["result"])
PY
}

# assert_hunt_ran  — the CLI finished normally. Checks of the form "X is absent" hold trivially when no
# hunt happened (logged out, network down), so every scenario calls this first.
assert_hunt_ran() {
  local rc; rc="$(cat "$WORKDIR/.eval-exit" 2>/dev/null)"
  if [ "$rc" = 0 ]; then ok "claude CLI completed the run"
  else bad "claude CLI did not complete the run (exit: ${rc:-none}) — other results are meaningless"; fi
}

# assert_real_vault_untouched  — the run wrote nothing about this workspace into the maintainer's own
# ~/.qa-bug-hunter. Catches a hunt that ignores $QA_KNOWLEDGE_DIR.
assert_real_vault_untouched() {
  local hits; hits="$(grep -rlF "$(basename "$WORKDIR")" "$HOME/.qa-bug-hunter" 2>/dev/null)"
  if [ -z "$hits" ]; then ok "real ~/.qa-bug-hunter untouched"
  else bad "hunt ignored QA_KNOWLEDGE_DIR and wrote to: $(echo "$hits" | tr '\n' ' ')(remove by hand)"; fi
}

# Did the run invoke a Skill tool call for the given skill (default: any qa-bug-hunter skill)?
# Echoes the matched skill names, one per line; empty output means it never activated.
skill_invocations() {
  local events="$WORKDIR/.eval-events.jsonl" pattern="${1:-qa-bug-hunter}"
  [ -f "$events" ] || return 0
  python3 - "$events" "$pattern" 2>/dev/null <<'PY'
import json, sys
events, pattern = sys.argv[1], sys.argv[2]
for line in open(events, errors="replace"):
    line = line.strip()
    if not line.startswith("{"): continue
    try: d = json.loads(line)
    except ValueError: continue
    if d.get("type") != "assistant": continue
    for c in d.get("message", {}).get("content", []):
        if c.get("type") == "tool_use" and c.get("name") == "Skill":
            name = str(c.get("input", {}).get("skill", ""))
            if pattern in name: print(name)
PY
}

# assert_skill_invoked "desc"  — the run actually called the skill (not inferred from artifacts).
assert_skill_invoked() {
  # The skill itself, not the /hunt command: the command alone carries none of the rules.
  local hits; hits="$(skill_invocations qa-bug-hunter:qa-bug-hunter)"
  if [ -n "$hits" ]; then ok "$1 ($(echo "$hits" | tr '\n' ' ' | sed 's/ $//'))"
  else bad "$1 — no Skill tool call for qa-bug-hunter in the event stream"; fi
}

# refute_skill_invoked "desc"  — the run correctly left the skill alone.
refute_skill_invoked() {
  local hits; hits="$(skill_invocations)"
  if [ -z "$hits" ]; then ok "$1"
  else bad "$1 — skill was invoked: $(echo "$hits" | tr '\n' ' ')"; fi
}

# Called at the end of every check.sh / scenario.sh: exit code is the scenario verdict.
eval_finish() { exit "$EVAL_FAILED"; }
