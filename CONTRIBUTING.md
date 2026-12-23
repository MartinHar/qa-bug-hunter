# How it works inside, and how to change it

For people who want to understand or edit the plugin. If you only want to use it, the [README](README.md) is enough.

## How a hunt runs

1. **Set up:** find the run folder, load saved locations and tickets, record the project's starting state.
2. **Learn what's intended:** docs, types, tests, callers, and tickets.
3. **Rank the risk,** and read the likeliest places first.
4. **Write a precise guess:** this input, this expected result, this actual result.
5. **Prove it** with the smallest failing test, plus a control test that passes. A browser is used only when a test can't
   show the bug.
6. **Find the cause:** why the tests missed it and, when that's quick, which commit broke it.
7. **Try to disprove each finding** with three questions.
8. **Report.** If the user asked for a security check, it runs now, in its own helper, and its findings are added.
9. **Remember:** save what was learned for next time.

A **whole-codebase** hunt of a project over about 3,000 lines is split into parts, and each part goes to its own helper, so
attention doesn't fade. The setup step counts the lines and prints `LARGE`. Haiku may list files, Sonnet scans ordinary code, and Opus scans risky code. The main session then
checks the places where parts meet, groups findings by cause, and writes the report.

## What counts as a bug

- **Confirmed** needs a test that fails through a real assertion, a nearby valid case that passes, and a source for what
  was expected: docs, a ticket, a test, or a caller.
- **Suspected** means it looks wrong, but couldn't be proven.
- **A question for the team** means nothing says what's right.

A false alarm is treated as worse than a missed bug.

## Where to change things

- **`skills/qa-bug-hunter/SKILL.md`:** the method and the rules. Changes apply right away. Keep it under 500 lines.
- **`skills/qa-bug-hunter/references/`:** details, loaded only when needed. Add your own rules here, for example how your
  company rounds money. Changes need `/reload-plugins`.
- **`agents/partition-scanner.md`:** the helper for whole-codebase hunts. Repeat any rule change from SKILL.md here. Its
  `model:` is the default; which model does what is decided in `references/whole-codebase-hunt.md`. Use short names such
  as `sonnet`, which always mean the latest version.
- **`agents/security-scanner.md`:** the helper for security checks. Never add wording meant to get around Claude's
  safeguards.
- **`references/windows.md`:** the PowerShell version of every shell command in SKILL.md. When you change a command there,
  change it here too.
- **`hooks/`:** an optional hard block on file edits. It's off by default because it would block all edits in the
  session. See [hooks/README.md](hooks/README.md).

Two rules must survive every change: it runs **only when asked to find bugs**, and it **never edits the user's code**.

## Testing a change

```bash
bash evals/check-structure.sh      # free, a few seconds
evals/run.sh --only 01             # one real hunt; uses tokens
```

See [evals/README.md](evals/README.md) for the scenarios.

## Layout

```
qa-bug-hunter/
├── .claude-plugin/                # manifests + icon.png
├── assets/                        # images for the README
├── commands/hunt.md               # /qa-bug-hunter:hunt — deterministic entry point
├── agents/partition-scanner.md    # subagent type for whole-codebase deep scans
├── agents/security-scanner.md     # subagent type for security checks, only on request
├── hooks/                         # OPTIONAL read-only guard — OFF by default
│   ├── hooks.json.disabled        # rename to hooks.json to enable (see hooks/README.md)
│   ├── guard-readonly.py          # denies writes outside qa-bug-hunt/ (only when enabled)
│   └── README.md                  # when/how to enable, and the warning
├── skills/qa-bug-hunter/
│   ├── SKILL.md                   # the methodology (the brain)
│   ├── references/                # loaded on demand
│   │   ├── intake-and-confirmation.md
│   │   ├── scope-and-tokens.md
│   │   ├── api-contract.md
│   │   ├── regression-origin.md
│   │   ├── release-risks.md
│   │   ├── unfamiliar-code.md
│   │   ├── test-design.md
│   │   ├── tickets.md
│   │   ├── whole-codebase-hunt.md
│   │   ├── windows.md
│   │   ├── cross-service.md
│   │   ├── knowledge-base.md
│   │   ├── resource-memory.md
│   │   ├── backend-bug-patterns.md
│   │   ├── frontend-bug-patterns.md
│   │   ├── security-bug-patterns.md
│   │   ├── performance-bug-patterns.md
│   │   ├── concurrency-confirmation.md
│   │   ├── repro-execution.md
│   │   ├── auth-and-sessions.md
│   │   ├── credentials.md
│   │   ├── ui-verification.md
│   │   ├── terminal-evidence.md
│   │   └── bug-report-format.md
│   └── templates/service-card.md  # per-service knowledge card
├── evals/                         # scenarios + rubrics to test the skill
├── scripts/bump-version.sh        # maintainer: bump the version everywhere, in sync
├── CHANGELOG.md
├── CONTRIBUTING.md               # this file
├── INSTALL.md
├── .gitignore
└── README.md
```
