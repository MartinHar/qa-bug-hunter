# Bug report format

## Where the report goes

Write the report to a **uniquely-named markdown file inside `qa-bug-hunt/`** (the folder SKILL.md → *The working folder*
sets up; never a temp folder):

- Filename: `bug-report-<UTC-timestamp>-<slug>.md`, where the timestamp is `YYYYMMDD-HHMMSS`
  (`date -u +%Y%m%d-%H%M%S`) and `<slug>` is a short kebab-case tag for the target (e.g.
  `auth-login`, `csv-parser`). The timestamp guarantees a unique name per run.
- One file per run; it contains all findings from that run.
- Reference evidence by relative path — `./repros/<test>` for the failing test and
  `./evidence/<file>` for screenshots/traces — so the report and its evidence stay together.
- After writing it, summarize in chat and give the user the **full** file path.

## First, try to disprove each finding

A failing test shows what the code does. It can't show that you read the rule correctly. So before you write a finding
down, try to prove it wrong. This takes a moment and needs no new hunt:

1. **Does the source really say it?** Find the exact words. If you had to add a step ("so it should also..."), you
   inferred it.
2. **Does anything rely on the current behavior?** Look at the callers, the tests, and the examples.
3. **Could it be on purpose?** Look for the function's name and topic in comments, docs, and decision notes
   (one `grep` over the project).

| What you found | What to do |
|---|---|
| The rule is written clearly, or it's a crash on valid input, lost data, or a security hole | Keep it. No more checks |
| Something shows the behavior is right | Drop it |
| You inferred the rule | Make it a *question for the team*, however serious it looks |

Never drop a finding because it's awkward to explain, and don't describe this step in the report.

## Structure

Report each finding with this structure. Lead with the most severe finding, group related ones, and
label every finding Confirmed or Suspected — never blur the two.

## Tested / not tested

Every report **opens** with this, even when no bugs were found. Keep it very short: at most five items per
line, a few words each, readable by someone who doesn't code.

```
## Tested / not tested
- Tested: login form (browser), order totals (unit tests), GET /orders with a token (live API)
- Not tested: refunds (no test account), admin pages (no admin login), performance (out of scope)
- Tickets: SHOP-142 (read with getJiraIssue), SHOP-150 (not read, no tracker connected)
```

Be honest here. Something you only read, and didn't run, is *read, not run*, which is not "Tested". Give the
reason for everything not tested, and name any credential that was missing. Repeat these lines in the chat
summary.

## In short

Every finding **opens** with an `In short:` line — the first row under the title, before Status. It
says in one or two plain sentences what goes wrong, written so a junior developer or a non-technical
reader understands it without opening the code: describe the behavior a user sees, not the mechanism.
No file paths, function names, or jargon here — those belong in Location and Root-cause hypothesis.

> In short: the FAQ answers "Yes, 14 days…" to everyone, even though the page's buttons correctly stop
> offering a trial once it has been used.

For a Suspected finding, keep the hedge in plain words too ("looks like…", "probably…") — the short
line must not sound more certain than the Status.

## Status

- **Confirmed** — reproduced. A failing test, a captured screenshot, or observed wrong state exists.
  The only exception is the short by-inspection list in `security-bug-patterns.md` (e.g. a committed
  secret), where the exact location is the evidence.
- **Suspected** — looks wrong on reading but not yet reproduced. State *why* it isn't confirmed (no
  repro path, needs a real service). A suspected finding is a lead, not a verdict.

## Severity (give a one-line rationale, don't just pick a label)

The rationale should reflect both **impact** (what breaks, how badly) and **reach** (who hits it,
how often). Challenge mismatches in both directions: an edge case nobody can reach is rarely
Critical, and a cosmetic glitch every user sees on login is rarely Low.

- **Critical** — data loss/corruption, security breach, incorrect financial/monetary result, or
  system down. Anything that loses money, leaks data, or takes the system offline.
- **High** — a core feature is broken with no reasonable workaround, or produces wrong results that a
  user would act on.
- **Medium** — a feature is impaired but a workaround exists, or the impact is limited to an edge case.
- **Low** — cosmetic, minor, or very-rare-edge issues with little user impact.

## Manual reproduction

Separate from — and **in addition to** — the automated repro in **Steps to reproduce**, every finding
states how a **human reproduces it by hand**, through a user-facing surface only: UI clicks/inputs, an
HTTP request (curl/Postman), or a CLI command — with exact inputs and preconditions, ending at the
observable wrong result. No test framework, no code. It always takes one of three forms, and you must
say which:

- **`(walked by hand)`** — you actually executed this path this run (drove the browser in phase 4, or
  sent the request) and saw it fail. The numbered steps are what you did.
- **`(derived from code path, not hand-executed)`** — the steps are inferred from how the bug is
  reachable through a user-facing surface, but the bug was confirmed by a unit test, so no human
  independently walked them this run. Be honest that the manual path is reasoned, not observed.
- **`Not manually reproducible — <reason>`** — no user-facing surface exposes it by hand: e.g. an
  internal helper not reachable from any UI/API/CLI, a race that needs precisely-timed concurrent
  requests, or state that must be injected programmatically. The reason is itself useful — give it.

Never label inferred steps as walked. Apply the same secret-scrubbing here as everywhere — any token,
cookie, or `Authorization` header in a curl/HTTP step becomes `***`.

## Template

```
### [Title — concise, specific: what breaks and where]
- In short:    <1–2 plain-language sentences a junior can follow: what the user sees go wrong, no code terms>
- Status:      Confirmed | Suspected (if suspected, why not confirmed)
- Expected because: <the source of "expected": spec, docs, ticket (key and date), existing test, or caller, quoted or linked; or "crash on valid input" / "data loss" / "security">
- Control:     <nearby valid case that passes in the same repro file, or why there can't be one>
- Missed by tests: <one line: no test for it, a mock hides it, the test asserts the wrong value, the test is skipped...>
- Broken since: <short commit · date · subject; or "always" / "uncommitted changes" / why it wasn't traced. Never the author's name>
- Severity:    Critical | High | Medium | Low — <one-line rationale>
- Location:    path/to/file.ext:line  (function / component)
- Fingerprint:  <file path · symbol · root-cause one-liner> (stable id for cross-run dedup)
- Environment: local | staging; relevant versions/flags; identity used (for authz bugs)
- Preconditions: what must be true to hit it (data, state, role)
- Steps to reproduce (REQUIRED — exact, numbered, runnable by a third party with no extra context):
    1. <exact command or click, e.g. `playwright test ./repros/login.spec.ts`>
    2. ...
- Manual reproduction (REQUIRED — how a human reproduces it by hand, or why they can't). Mark which:
    `(walked by hand)` actually executed this run · `(derived from code path, not hand-executed)` inferred from a reachable surface, bug confirmed by unit test · `Not manually reproducible — <reason>`
    1. <user-facing step: UI click/input, curl/HTTP request, or CLI command — exact inputs>
    2. ...
- Expected:    what should happen
- Actual:      what happens instead
- Confirmed via: unit test | standalone program | Playwright CLI | browser tool | inspection (security exception only) — what proved it
- Evidence:    repro test (`./repros/<test>`) + verbatim output / marked screenshots for UI findings, at least two, shown inline with `![what it shows](path)` (`./evidence/<bug-id>-<n>-<what>.png`: outline + numbered badge on the proof, notes in a legend under the image, nothing covering the bug — see ui-verification.md) / for API and terminal findings, the saved output (`./evidence/<bug-id>-<n>-<what>.txt`) and its marked image (`.png`, see terminal-evidence.md) / console + network errors / logs
- Root-cause hypothesis: best current explanation of why
- Suggested fix: a recommendation for the team — this skill does not apply it
- Notes / assumptions: anything that affects interpretation
```

## Questions for the team

When nothing says what the code should do, it's a question, not a finding. List these after the findings, at most
five, with no status or severity: what the code does now, the two possible readings, and what depends on the answer.
Leave the section out when there are none. Wording and style still belong under *Notes*, or nowhere.

> - `export()` skips archived orders. Intended, or should finance see them? The monthly total depends on it.

**Suspected** is for something you believe is a bug but couldn't prove, not for unclear intent.

## Regression check (warm hunts)

When the knowledge base has prior findings for this target (see `knowledge-base.md`), the report
has a short regression table right after *Tested / not tested*, before any new findings:

| Prior finding (fingerprint) | Severity | Repro | Result |
|---|---|---|---|
| `<file · symbol · root cause>` | High | `./repros/<file>` | fixed / partly fixed / still open / **regressed** / new problem |

- **regressed** (previously fixed, failing again) indicates a broken fix — order it above
  same-severity open bugs and call it out in the chat summary.
- New findings are deduped against these fingerprints: a match updates the table row, it does not
  appear again as a new finding.

## Reporting discipline

- **Don't inflate.** Stating one confirmed Critical plus three honest Suspecteds is more useful than
  ten findings dressed up as certainties.
- **No false positives.** A comment whose wording could be clearer is not a bug when the code matches its
  examples and callers. If a repro unexpectedly passes, report that the code appears correct rather
  than straining to call it a bug.
- **This skill reports; it never applies fixes.** A suggested-fix line is a recommendation for the
  team, not an action the skill takes — fixing is out of scope for a QA hunt.
- **Make every Confirmed reproducible by someone else** from the steps and evidence alone.
- **Exact reproduction steps are mandatory for every finding.** A finding without precise, numbered,
  runnable steps is incomplete and must not be labeled Confirmed. For Confirmed bugs the steps include
  the exact repro invocation (the test command or the click-by-click sequence) plus any precondition or
  environment setup; for Suspected, give the exact steps you attempted and what blocked confirmation.
- **Every finding starts with an `In short:` line** in plain language (see *In short* above). If you
  can't explain the bug simply, you probably don't understand it well enough to report it yet.
- **Manual reproduction is required on every finding too** — by-hand steps through a UI/API/CLI surface,
  or an honest `Not manually reproducible — <reason>` note, marked walked-by-hand vs derived (see the
  *Manual reproduction* section above). This is additional to, never a replacement for, *Steps to
  reproduce*.
- **Never write a secret into the report.** Scrub tokens, `Authorization` headers, cookies, and
  passwords (replace with `***`). A token the user pasted into chat must not appear in the report file.
