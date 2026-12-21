---
description: Start a QA bug hunt — find, reproduce, and confirm bugs (read-only, never fixes)
argument-hint: "[target and/or scope — e.g. src/auth, a branch, a commit, 'recent changes', 'whole codebase', or 'verify fixes']"
disable-model-invocation: true
---

The user has explicitly started a QA bug hunt. **Your first action is to invoke the `qa-bug-hunter` skill**; this
page doesn't contain its rules, so don't start without it. Follow its methodology exactly — this command is a deterministic entry point to that skill, nothing more.

Target/scope given as arguments: `$ARGUMENTS`

- If the arguments name a target (file, folder, module, branch, commit, "recent changes",
  or "whole codebase"), take that as the answer to the skill's scope question and skip
  asking it.
- If the arguments are "verify fixes" (or ask whether earlier bugs are fixed now), that is the scope: follow *Verify fixes
  only* in the skill's `references/knowledge-base.md`. Don't hunt for anything else.
- If no arguments were given, begin with the skill's standard scope question.

**Before you write the report, try to disprove each finding.** A failing test shows what the code does, not that you read
the rule correctly. For each one: (1) find the exact words that make it wrong; (2) `grep` the whole project, not only the
target, for the function's name and its topic, in callers, tests, comments, and docs; (3) ask whether it could be on
purpose. Written clearly, or a crash, lost data, or a security hole: keep it. Shown to be right: drop it. You inferred the
rule: make it a *question for the team*, however serious it looks. Don't describe this step in the report.

**No Bash tool in this session** (Windows without Git for Windows)? After invoking the skill, read its
`references/windows.md` before you run any of its commands. It has the PowerShell version of each one.

All of the skill's rules apply unchanged: read-only on the codebase, unit-test-first confirmation,
everything written under `qa-bug-hunt/` in the root folder (never a temp folder), Confirmed vs Suspected honesty.