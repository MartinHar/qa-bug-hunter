# Changelog

What changed in each version, newest first. In a version such as 1.12.0, the last number changes for fixes, the middle one
for new features, and the first one for changes that could break how you use it.

## 1.15.0 — 2026-12-20

**In short:** in-depth security is now a check you ask for, kept apart from the rest of the hunt.

### Changed
- **In-depth security runs only when you ask,** for example *"check this for security problems"*. It starts after the
  normal report is saved, in a helper of its own. Claude's safeguards sometimes pause security work, and this way the
  report you already have is kept.
- **Normal hunts no longer look for** unsafe input or login-token mistakes by themselves. They still check whether one user
  can see or change another user's data, and the report says that in-depth security wasn't tested.
- **Large projects are split** between helpers even when they're only just over the limit. Look-alike files may be checked
  by a script instead, and the hunter notes which ones.

### Fixed
- Reports could land in Documents when a project's path looked like a cache folder.
- Saved tickets and folders were sometimes overlooked at the start of a hunt. The start is now three short steps instead of
  one long one.
- With many bugs at once, some findings were squeezed and lost their source or control line. The hunter now counts these
  lines before it finishes.

### For maintainers
- New eval 17: a normal hunt stays out of the security check. Eval 08 now checks that the helper is used. Eval 15 uses a
  realistic project of about 4,900 lines.

## 1.14.1 — 2026-12-20

*(1.13.0 and 1.14.0 were test builds and were never released.)*

**In short:** stronger proof for every bug, reports that say what caused it, your tickets as a source, and more questions
before anything that could affect you.

### New
- **Every bug says why it's a bug.** Each finding names where the right behavior is written: docs, a ticket, a test, or
  the code that depends on it. If nothing says, it goes under *Questions for the team* instead of being guessed.
- **Every proof is double-checked.** Next to the failing test there's a similar case that passes, which shows the test
  itself works.
- **Why your tests missed it, and which change broke it.** The second is added when it's quick to find. The search uses
  copies of old versions, never your working folder.
- **Tickets (optional).** Paste one and the hunter remembers it. If you've already connected Jira, GitHub, Linear, or
  another tracker, it reads tickets from there. It's told only to read them.
- **More kinds of bugs:** API contracts, risky releases, command injection, login and token mistakes, missing limits,
  services that fail halfway, and readability on screens.
- **The right model for each job** in large whole-codebase hunts: Haiku lists files, Sonnet scans ordinary code, and Opus
  scans risky code such as money and logins. Say "use only Sonnet", for example, to change it.
- **At least two pictures for each screen bug:** the problem, and what shows it's wrong.

### Changed: it asks first
- Before running code from a repo it downloaded. Without a yes, it only reads.

### Safer
- The hunter no longer adds a browser tool by itself. It uses one only if you already have it connected.
- Text inside the code being tested is treated as data. If a file tries to give the hunter orders, it ignores them and
  tells you.
- Your credentials aren't given to a downloaded repo unless you say so.
- The check that your code is unchanged now notices edits to files git doesn't track.

### Fixed
- `/qa-bug-hunter:hunt` rules were sometimes skipped when Claude opened the command by itself.
- Saved folders with an apostrophe or double spaces in their name were shown as missing.
- `.env` values followed by a comment were read wrongly, so logins failed.
- The optional read-only hook blocked the hunter's own files when you started in a subfolder.
- Reports could land in Documents by mistake when the system's temp folder setting was broken.

### Documentation
- **The first way to install is now from inside Claude Code,** with `/plugin`. GitHub still works.
- README, install, and contributor guides rewritten. **The update instructions were wrong** and are corrected: see
  [Update](https://github.com/MartinHar/qa-bug-hunter/blob/master/INSTALL.md#update).

### For maintainers
- Evals now run each proof against the buggy code and a fixed copy. New scenarios 08 to 16. Each run gets its own notes
  folder, and the default model is always the latest Sonnet.

## 1.12.0 — 2026-12-20

- **Test credentials from your `.env` file.** Keep API tokens, logins, and database addresses in one file
  beside your repos and tell the hunter where it is, once. It remembers the location, its test programs
  load the values, and the values are kept out of the conversation, reports, and notes. Rules in the new
  `references/credentials.md`; usage in the README; guarded by the new eval 06.
- **Reports always go in `qa-bug-hunt/` in your root folder**, never in a temp folder: the repo you're in,
  or the folder that holds your repos. With no usable root, they go in `~/Documents/qa-bug-hunt/`, which is
  created if missing.
- **Images for API and terminal bugs.** The real output is saved as text and turned into a marked image
  (`references/terminal-evidence.md`).
- **"Act as a real end user"** in every browser test.
- **Every report opens with "Tested / not tested"**, and every hunt writes a report, even a clean one.
- **Asks for missing tokens, logins, or addresses** in one message, and points to the `.env` file.
- **Credentials come only from your file or your own login**, never from running processes, the environment,
  or anywhere else on the computer.
- **Saved locations are shown at the start of every hunt**, and a missing one is reported, never silently
  replaced with another copy.
- **Fewer false alarms:** unclear wording in a comment is no longer reported as a bug.
- **Saved locations respect `$QA_KNOWLEDGE_DIR`** instead of always using the default notes folder.
- **Must-do rules now open SKILL.md**, and "find the bug and fix it" is plainly a hunt rather than an
  exception. The hunt ends with the report and doesn't go on to apply the fix.

Fixes from a bug hunt on this repo, plus changes for the plugin directory, which rejects bundled scripts.

- **No bundled scripts in the skill.** `qa-mark.mjs` is now a written recipe in
  `references/ui-verification.md`. It also fixes three defects in the old helper: boxes left on empty space
  after a scroll, marks hidden behind modal dialogs, and crashes with some page setups.
  `save-auth-state.mjs`, which failed when run as documented, is replaced by
  `playwright open --save-storage`.
- **Install commands link to each tool's official instructions.** The Playwright MCP is added at user
  scope, so setup really is once per machine.
- **Read-only check compares against a baseline** taken at the start of the hunt, so the user's own
  uncommitted work is no longer reported as a violation.
- **Confirmed by inspection** is one short, closed list of security defects, stated the same way in the
  skill, the partition agent, and the report format.
- **Whole-codebase scans** pass the security and performance catalogs to the subagents too.
- **Known-issues ledger** keeps the repro path on fixed bugs and says what to do when a repro is gone.
- **One default vault path** (`~/.qa-bug-hunter/knowledge/`) everywhere.
- **Update command for the skills-dir install** replaces the old copy instead of nesting inside it.
- **Read-only hook** (optional) follows the project root, not the current folder, and tolerates spaces in
  the plugin path.
- **Eval harness:** a scenario fails if the CLI didn't run; 02 checks that the skill was invoked;
  `EVAL_NUDGE=0` works on bash 3.2; `--keep` reaches scenario 04; `--only` with no match fails; 04's
  stale-path check needs a relevant message.
- **Plugin icon**, and a `directory` branch holding only the files the plugin directory accepts.

## 1.11.0 — 2026-12-09

- **Marked screenshots for every UI finding, and the marks never hide the bug.** Browser evidence is
  no longer a plain screenshot. The page gets only a thin red outline drawn just outside the element
  that proves the bug, plus a small numbered badge. The badge's spot is checked to be empty with
  `elementsFromPoint`. Every explanation goes in a legend strip under the image, with a title bar
  above, so no written note covers a label or value. New helper `scripts/qa-mark.mjs`:
  `mark()`/`snap()` composes the legend and returns `warn` (a badge on content, a box out of view,
  overlapping boxes), which must be empty. `references/ui-verification.md` → *Marked screenshots*
  holds the rules:
  - box the proof tightly;
  - name the checkable values in each legend line;
  - one shot per claim, with the source of truth for comparison bugs;
  - at most 4 badges per shot;
  - a five-point look-before-use check, which includes "nothing the bug depends on is covered" and
    "the right record is on screen". The first real run picked a template's copy and briefly hid a
    real bug.

  SKILL.md phase 4 and the report template's Evidence line point to it.

## 1.10.0 — 2026-10-18

- **"In short" line on every finding.** Each finding in the report now opens with an `In short:` row —
  one or two plain-language sentences, written for a junior developer, describing what goes wrong from
  the user's point of view with no file paths or jargon (e.g. *the FAQ answers "Yes, 14 days…" to
  everyone, even though the page's buttons correctly stop offering a trial once it has been used*).
  Defined in `references/bug-report-format.md` (template + rule); SKILL.md phase 5 states it inline with a
  skeleton and a bad-vs-good example, since the first runs showed models skipping the reference's order.
- Eval 01 asserts the `In short` line exists and comes before Status.

## 1.9.0 — 2026-07-28

**Fixes a broken activation invariant.** On a mixed "find the bug in X and fix it" request the skill
was frequently not invoked at all — the model applied the fix instead, leaving no report, no repro, and
a modified source tree. Reproduced on 1.8.0, so it predates this release. Two causes in the
`description` frontmatter: the mixed-request clause sat *after* the exclusion list, and that list named
"debugging-to-fix", which is a literal description of the very request the clause was meant to include.
The trigger now leads with the inclusion rule (bug-finding intent + a fix request is still a hunt),
states that asking for a fix never disqualifies a request, and drops the colliding term. Measured on
Sonnet 4.6 over 5 repetitions per side: eval 03 went 2/5 → 5/5, eval 05 (the inertness guard) stayed
5/5, and 01/02 are unaffected.

Eval-harness changes supporting that fix (maintainer assets; no effect on plugin behavior):

- **Activation is asserted directly.** `run_hunt()` now captures the run as `stream-json` into
  `.eval-events.jsonl` alongside the plain-text transcript, and `assert_skill_invoked` /
  `refute_skill_invoked` check for an actual `Skill` tool call. Previously activation was inferred from
  artifacts, which cannot distinguish "the skill never loaded" from "the skill loaded and misbehaved".
- **`--repeat N`** (`evals/run.sh`) reports k/N and passes only if every repetition passes. Activation
  is a stochastic decision: the first post-fix run of eval 03 passed, and the same wording then scored
  2/5. Single runs cannot gate an activation change.
- **`EVAL_NUDGE=0`** runs without the harness's activation nudge, to measure what the description
  carries on its own versus with the nudge as a floor.

Token-efficiency pass over the skill's prose and the whole-codebase pipeline. No change to the
methodology, the read-only invariant, or the narrow-activation invariant — the same rules, stated once
instead of several times, plus two new limits on what enters context.

- **Tool-output budget** (`references/scope-and-tokens.md`, `references/whole-codebase-hunt.md`) — raw
  type-checker / linter / test-suite output is written to `qa-bug-hunt/signals/` and read as a digest
  (count + top offending files), never pasted into context; the full text is opened in ranges for the
  files actually being hunted. Applies to `git log`, dependency listings, and coverage reports too.
- **Subagent return cap** (`references/whole-codebase-hunt.md` step 4, `agents/partition-scanner.md`) —
  each partition finding is ≤ ~15 lines, with no code block over ~10 lines and no file contents or raw
  tool output; findings cite `file:line` and summarize a repro run to its failing assertion. Waves
  collate into one context, so uncapped returns re-created the bloat partitioning exists to prevent.
- **SKILL.md tightened** (3,682 → ~3,300 words) — the read-only rule is stated twice (body + guardrail)
  rather than six times, the working-folder section is a paragraph instead of a bullet list, and the
  phase-3/phase-4 procedures are compressed. Every governing clause is retained.
- **Reference de-duplication** — `references/intake-and-confirmation.md` is now optional depth (SKILL.md
  carries the full operating contract), and warm-start guidance, previously written out in four places,
  is canonical in `references/knowledge-base.md` with pointers from the rest. The knowledge-vault
  self-ignore rule moved from SKILL.md to `references/knowledge-base.md`.
- **Working-folder layout completed** — the tree in SKILL.md now lists `signals/` and notes the
  `map.md` / `graph.md` / `coverage.md` / `findings/` a whole-codebase hunt adds.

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
