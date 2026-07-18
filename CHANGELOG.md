# Changelog

All notable changes to the QA Bug Hunter plugin. Versions follow [semver](https://semver.org/):
patch for fixes, minor for new behavior, major for breaking changes.

## 1.8.0 — 2026-07-18

- **`/qa-bug-hunter:hunt` slash command** (`commands/hunt.md`) — a deterministic entry point for
  starting a hunt, with an optional inline target/scope argument that skips the scope question.
- **`partition-scanner` agent** (`agents/partition-scanner.md`) — a dedicated subagent type for the
  whole-codebase pipeline's deep-scan step, with the read-only rule, confirm-vs-suspect discipline,
  and findings format baked into its system prompt; the pipeline now prefers it over a
  general-purpose subagent.
- **Performance bug patterns** (`references/performance-bug-patterns.md`) — new pattern catalog
  (N+1 queries, missing pagination, accidental quadratics, unbounded growth, blocking on hot
  paths), confirmed via counting/doubling assertions rather than wall-clock timing; linked from
  SKILL.md phase 1.
- **Inertness eval** (`evals/05-inert-on-fix/`) — regression test for the narrow-activation
  invariant: on a pure fix request the skill must not activate, the fix must land, and no
  `qa-bug-hunt/` artifacts may appear.
- **`scripts/bump-version.sh`** — bumps the version in `plugin.json` and `marketplace.json`
  (both places) in one step and re-runs the structural checks.
- **This changelog.**

## 1.7.0 and earlier

The git history was squashed at 1.7.0, so earlier versions aren't individually recorded. By 1.7.0
the plugin comprised: the core skill and its reference set (intake, scope/tokens, whole-codebase
pipeline, cross-service, knowledge base, backend/frontend/security patterns, concurrency
confirmation, repro execution, auth/sessions, UI verification, bug-report format, remote targets,
resource memory), the optional off-by-default read-only hook, the knowledge vault / service cards,
Playwright CLI/MCP escalation, and the eval harness (structural checks + behavioral scenarios
01–04 with the hash-based read-only assertion).
