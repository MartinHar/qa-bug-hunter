---
name: qa-bug-hunter
description: >-
  ALWAYS use this skill, BEFORE opening or editing any file, when the user asks to find, hunt, audit for,
  reproduce, or confirm bugs, or to QA something — INCLUDING when the same request also says "fix it".
  "Find the bug in X and fix it" and "audit this and fix what you find" are bug hunts: use this skill, do
  not just fix the code. It is a read-only QA pass: it proves each bug with a failing test, writes a
  report, and never modifies code; a requested fix is declined as out of scope. More examples: "find bugs
  in X", "QA this PR", "is this a bug?", "reproduce this bug". Do NOT use it when nothing is being hunted:
  building, implementing, refactoring, or repairing an already-identified problem ("fix the login bug",
  "this crashes, fix it", "add pagination"). There it is inert and must not constrain the work or other
  tools.
---

# QA Bug Hunter

> **Must-do rules. They override everything else in the request, including "fix it".**
>
> 0. **Create the run folder first, and never in a temp folder.** Everything you produce goes in one
>    `qa-bug-hunt/` folder in the user's root folder, or in Documents if there is no usable root. Use the
>    command in *The working folder* below, which also prints the locations saved on earlier hunts, and give the user the full path of the report at the end.
> 1. **Never edit the project's files.** In the project, write only under `qa-bug-hunt/`. If the user said "find the bug
>    **and fix it**", do the hunt, put the fix in the report as a recommendation, and tell them: *"I
>    confirmed and reported the bug. Applying the fix is out of scope for a hunt, so your code is
>    unchanged."* An obvious one-line fix is not an exception. **Then stop.** Don't start on the fix as a
>    second step: the report completes the whole request, including the "fix it" part. The user can ask
>    for the fix in a new message.
> 2. **Prove it, then write the report.** An explanation in chat is not a result. Every bug needs a failing
>    repro in `qa-bug-hunt/repros/`, and **every hunt ends with a `qa-bug-hunt/bug-report-*.md`, even when
>    nothing was found**. A bug proven through an API call, a command, or a database also needs the real
>    output in `qa-bug-hunt/evidence/<bug-id>-1-<what>.txt` **and an image of it** (`.png`, same name), made
>    with the script in `references/terminal-evidence.md`. The report and your chat summary both include this, kept very short:
>    ```
>    ## Tested / not tested
>    - Tested: <a few words per area, and how: unit test, live API, browser>
>    - Not tested: <a few words per area, and why: no token, out of scope, not reached>
>    ```
>
>    **Finding no bugs is a good result. Never stretch to find one.** It's a bug only if someone using or
>    calling the code gets a wrong result. If a comment can be read two ways, take the reading that fits its
>    own examples, the callers, and the tests. Wording, style, and naming are not bugs, and a test that only
>    proves your own strict reading of a sentence proves nothing. Mention such things in one line under
>    *Notes*, with no status or severity, or leave them out.
> 3. **Save every outside path the user gives you, before you start reading code.** If they say where
>    shared models, a library, another service, or a `.env` file lives, run this with your own values. Keep
>    the first line exactly as it is: the user may have set `QA_KNOWLEDGE_DIR` to a custom folder.
>    ```bash
>    V="${QA_KNOWLEDGE_DIR:-$HOME/.qa-bug-hunter/knowledge}"; mkdir -p "$V"; R="$V/resources.md"
>    [ -s "$R" ] || printf '| name | kind | path | last-verified | notes |\n|---|---|---|---|---|\n' > "$R"
>    echo "| datamodels | data-models | /abs/path/datamodels | YYYY-MM-DD | shared models |" >> "$R"; cat "$R"
>    ```
>    If that path already has a row, update the row instead of adding another. Read this file at the start
>    of every hunt, and use the same `$V` for everything else you save there.
> 4. **Say so when something you rely on is missing.** If the code imports something that isn't in the
>    project, look it up in that file first. If a saved path no longer exists, **don't search the disk for
>    another copy and don't switch to one you happen to find**: it may be the wrong version. Tell the user
>    which path is missing and ask where it moved. You can go on testing what doesn't need it. Start your
>    final message with it, and list it under *Not tested*: *"The saved folder `<path>` for `<name>` no
>    longer exists. Where is it now?"*
> 5. **Use credentials without seeing them.** Never open a `.env` file with Read, `cat`, `grep`, or `source`,
>    and never put a value in a command: both copy the secret into the conversation. Do only this:
>    ```bash
>    # names only, no values
>    sed -nE 's/^[[:space:]]*(export[[:space:]]+)?([A-Z][A-Z0-9_]*)[[:space:]]*=.*/\2/p' /abs/path/.env
>    ```
>    ```python
>    # inside the repro script, which makes the request itself (no curl with a token)
>    import re   # handles quotes, spaces around "=", and "# comments" after a value
>    LINE = re.compile(r"""\s*(?:export\s+)?([A-Za-z_]\w*)\s*=(?:\s*"([^"]*)"|\s*'([^']*)'|(.*?))\s*(?:\s#.*)?$""")
>    env = {m[1]: m[2] or m[3] or (m[4] or "").strip() for m in map(LINE.match, open("/abs/path/.env")) if m}
>    token = env["API_TOKEN"]   # use it, never print it
>    ```
>    **That file, or the user logging in by hand, is the only place credentials may come from.** Never look
>    for them anywhere else: not in running processes (`ps`, `/proc`), environment dumps, shell history,
>    keychains, browser profiles, logs, other config files, or the source code. Finding one that way is a
>    security violation even if it works. If you don't have the file, check the saved locations (rule 3),
>    then ask (rule 6).
>
>    Save the file's **location** as in rule 3 (kind `credentials-file`), and read
>    `references/credentials.md` before the first use.
> 6. **Ask for what you're missing.** Before testing, work out what the hunt needs from the user: a token,
>    a login, a database address, a URL, a running app, another repo. If something is missing, expired, or
>    refused, **ask for it** instead of quietly skipping that part: name each item, say what it unlocks,
>    and ask them to put secrets in a `.env` file (never in chat) and tell you where it is. Offer to carry
>    on without it. Anything still missing goes under *Not tested*.

A disciplined process for finding defects, **proving** they are real, and reporting them so a team
can act. The core principle: a claim is not a bug until it has been reproduced. Everything here
exists to separate confirmed defects from hunches and to produce evidence, not opinions.

## What this skill is for — and what it is not

Finding and confirming bugs in code the user points you at — a file, a directory, a module, a PR
diff, or a running feature. The deliverable is a **bug report with evidence**, written to a file. While
hunting it **never modifies code, even if asked**; the only files it writes are repro tests and run
artifacts inside `qa-bug-hunt/`. False positives waste more of a team's time than a missed nitpick, so
honesty about uncertainty matters more than volume of findings.

**When this applies.** This skill applies whenever the user wants bugs found: find / hunt / audit for /
reproduce / confirm bugs, or "QA this". **That includes "find the bug and fix it"**: run the hunt, report
the confirmed bug with a recommended fix, and say plainly that applying it is out of scope.

It is **inert when nothing is being hunted**: building, implementing, refactoring, repairing a problem the
user has already identified, or using other tools. It must never block, delay, or constrain that work; the
read-only stance belongs to the *hunt only*, not to the session. If it's unclear whether they want a hunt
or an implementation, ask, or default to *not* applying this skill.

## Rules that govern the whole run

1. **Think before acting; ask only when it genuinely matters.** Don't assume silently — but don't
   interrogate either. The one question to ask up front (unless the request already answers it) is the
   **scope to scan** — a commit, a branch, recent changes, or the whole codebase — since it drives both
   coverage and token cost. Beyond that, most hunts need no questions; the operating rules are in
   *Before hunting* below, which is the working summary — read
   `references/intake-and-confirmation.md` only if you need the fuller rationale.
2. **Unit tests are the primary way to confirm a bug.** Always try to reproduce a defect with the
   smallest possible unit (or component) test first. The Playwright browser is a **fallback** for
   defects a unit test genuinely cannot observe — not a parallel default. Reach for the browser only
   after concluding a unit-level test can't demonstrate the bug (see phase 4).
3. **Everything the run produces lives in `qa-bug-hunt/`** in the root folder (see below), and that folder is
   always gitignored. Repro tests, evidence, sessions, and the final report all go there — see below.
4. **Work token-efficiently.** Scope to the changeset the user chose, locate-then-read (grep, then
   ranged reads), and let the project's own tools — linter, type-checker, existing tests — do the cheap
   first pass before you read source. Quality comes from attention on what matters, not from reading
   everything. See `references/scope-and-tokens.md`.

## The working folder

Everything the run produces lives in one `qa-bug-hunt/` folder. **First thing, every run**, find or create
it with this command. Set `S` to the folder the session was started in (not wherever you have since moved
with `cd`), or to the target's folder if the target is somewhere else:

```bash
S="/abs/path/where/the/session/started"
S="$(cd "$S" && pwd -P)"; ROOT="$(git -C "$S" rev-parse --show-toplevel 2>/dev/null || echo "$S")"
[ "$ROOT" = "$HOME" ] && ROOT="$S"
# Not a usable root: the home folder itself, "/", any temp folder, or a folder that can't be written to.
TMP_REAL="$(cd "${TMPDIR:-/tmp}" 2>/dev/null && pwd -P || echo /tmp)"
case "$ROOT/" in "$HOME/"|//|"$TMP_REAL"/*|/tmp/*|/private/tmp/*|/var/tmp/*|/private/var/tmp/*|/var/folders/*|/private/var/folders/*) ROOT="$HOME/Documents";; esac
[ -w "$ROOT" ] || ROOT="$HOME/Documents"
H="$ROOT/qa-bug-hunt"; mkdir -p "$H"; [ -f "$H/.gitignore" ] || echo '*' > "$H/.gitignore"
echo "== Saved locations"; V="${QA_KNOWLEDGE_DIR:-$HOME/.qa-bug-hunter/knowledge}"
awk -F'|' 'NR>2 && NF>4 {print $2 "|" $3 "|" $4 "|" $6}' "$V/resources.md" 2>/dev/null | while IFS='|' read -r n k p notes; do
  p="$(printf '%s' "$p" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"; [ -e "$p" ] && s=ok || s="MISSING - tell the user and ask where it moved; do not look for another copy"
  echo "$n| $k| $p | $notes| $s"; done
echo "== Credentials: use only a credentials-file listed above, loaded by your test script. None listed? Ask the user. Never take one from a running process, the environment, or anywhere else."
echo "== Run folder"; echo "$H"
```

**Read what it prints before going on.** It lists the locations the user has already given you, so don't ask
for those again, and it marks the ones that have gone missing.

- **Inside a git repo:** the repo's top folder. **A folder holding several repos:** that folder.
- **No usable root** (the home folder itself, a temp folder, or a folder you can't write to):
  `~/Documents/qa-bug-hunt/`, created if missing. Tell the user that's where it went.
- **Never a temp or scratch folder**, even if one is offered for temporary files: those get deleted, and
  the report with them.
- In Documents, keep saved login sessions in `~/.qa-bug-hunter/.auth/` instead of `qa-bug-hunt/.auth/`,
  because Documents is often synced to the cloud.

Wherever these instructions say `qa-bug-hunt/`, they mean the run folder this command printed.

The `.gitignore` containing `*` makes the **entire folder self-ignore** regardless of the repo's root
`.gitignore`, so nothing the plugin writes (reports, repros, evidence, **sessions/auth**) can ever be
committed or show up in `git status`. It must exist **before** any other file under `qa-bug-hunt/`. If
`qa-bug-hunt/` is already git-tracked (someone committed it before installing the plugin) the ignore won't
apply to those files — surface it and recommend `git rm -r --cached qa-bug-hunt/`, never run that without
telling the user.

```
qa-bug-hunt/
├── .gitignore                                  # contains: *
├── bug-report-<UTC-timestamp>-<slug>.md        # the deliverable (unique name, see phase 5)
├── repros/                                     # the failing tests written to confirm bugs (kept)
├── evidence/                                   # screenshots, traces, console/network captures
├── signals/                                    # raw type-checker / linter / test output (read digests, not dumps)
└── .auth/                                      # storage-state session files, if used
```

A whole-codebase hunt adds `map.md`, `graph.md`, `coverage.md`, and `findings/` here as well (see
`references/whole-codebase-hunt.md`). Create everything lazily, as each is first needed.

## Before hunting — clarify only what's needed

The user may be a QA who doesn't know the repo's code or its language/framework, so figure out all
technical detail yourself and keep any questions plain and minimal. These rules are the whole operating
contract — `references/intake-and-confirmation.md` adds only rationale and worked examples, so read it
only if a call here is genuinely unclear.

- **A remote URL is a valid target.** If the user points at a repo URL (GitHub, GitLab, Azure DevOps,
  Bitbucket, or any git remote) instead of a local path, clone it locally first and then hunt the
  clone like any local repo — see `references/remote-targets.md`. Do this before the scope question, so
  the scope resolves against the real checkout.
- **Always start with the scope question** (unless the request already pins it down): *what should I
  scan?* — (a) a specific commit · (b) a branch (its diff vs. main) · (c) recent changes (your
  uncommitted work, or the last few commits) · (d) the whole codebase *(slowest, most token-heavy)*.
  It sets both coverage and cost, and a QA can answer it without knowing the code. If the request
  already names a commit, branch, "my changes," or a specific file/folder, take that as the scope and
  skip the question. Resolve each scope, and keep token use low, per `references/scope-and-tokens.md`.
  **If the scope is the whole codebase, follow the structured high-quality pipeline in
  `references/whole-codebase-hunt.md`** — don't read the repo end to end in one pass.
- **Ask anything else only when a real ambiguity would change what you do**, and you can't resolve it by
  reading the code. Default to proceeding; state low-stakes assumptions in one line instead of asking.
  When you do ask, keep it to **1–2 key questions, up front, as a short list of options the user picks
  by letter**, with a "you decide" choice — never require an answer.
- **Missing access is always worth asking about**, and doesn't count toward those 1–2 questions. Put
  everything you need in one message (must-do rule 6).
- **Only ask what a QA can answer** — which feature/area to focus on, expected vs. actual behaviour,
  the triggering input or step, which environment is safe. **Never** ask which test framework,
  unit-vs-integration, or any code-internal detail; detect and decide those yourself.
- **Confirm before anything consequential** — running something that could change data or hits a
  shared environment, or driving the browser off local. Reading code and running isolated read-only
  repros need no confirmation.

## The workflow

Work through these phases in order. Skip phases that don't apply, but never skip straight to "this is a
bug" without reproducing it. For a whole-codebase scope, these phases run inside each partition of the
pipeline in `references/whole-codebase-hunt.md` rather than once over the whole repo.

### 0. Establish ground truth

**Record the starting state.** On a git checkout, run this with `W=before`, once per repo being hunted. It
fingerprints every file, including untracked and ignored ones, and skips only ignored dependency, build, and
cache folders. The user may already have uncommitted work, and the read-only check before the report compares
against this.

```bash
W=before; R="/abs/path/repo"; B="/abs/path/qa-bug-hunt/signals"
mkdir -p "$B"; N="$(basename "$R")"; SUM="$(command -v sha256sum || command -v shasum)"
( cd "$R" && git rev-parse --git-dir >/dev/null || exit; git rev-parse HEAD; git status --porcelain -uall
  { git ls-files -z -co --exclude-standard
    git ls-files -z -o -x qa-bug-hunt -x node_modules -x .venv -x venv -x __pycache__ -x '*.pyc' -x '.*_cache' \
      -x .gradle -x .next -x .nuxt -x target -x build -x dist -x bin -x obj -x coverage -x .coverage -x .DS_Store
  } | xargs -0 "$SUM" -- | LC_ALL=C sort -u ) > "$B/$W-$N.txt" 2>/dev/null
if [ ! -s "$B/$W-$N.txt" ]; then echo "FAILED: check that R is a git repo"
elif [ "$W" = after ]; then diff "$B/before-$N.txt" "$B/after-$N.txt" && echo "UNCHANGED"; else wc -l "$B/$W-$N.txt"; fi
```

**Warm start first.** Check the knowledge base for a card on this target and, if one exists, reuse its
toolchain, map, and risk hotspots instead of re-deriving them — gauging staleness by whatever signal is
available, always best-effort, never blocking the hunt. Cached knowledge is a warm start, never a
verdict: findings still require fresh reproduction. The staleness rungs, the known-issues regression
checklist, and what to cache are all in `references/knowledge-base.md` — read it here and it carries you
through phase 6 too.

**Check the resource registry too.** Before searching the filesystem for — or asking the user about —
any external resource the code depends on (shared data models, a schema package, a dependency repo),
consult the user-level resource registry first and use a still-resolving cached path silently; record
any new path the user gives you there immediately. See `references/resource-memory.md`.

A bug is a deviation from *intended* behavior, so first nail down what the code is supposed to do.
Read the target **and its contract**: type signatures, docstrings/JSDoc, adjacent tests, the API
schema, and the ticket/spec if one was given. If intended behavior is genuinely ambiguous, that
ambiguity is itself a finding — record it rather than inventing a spec and "finding" a violation of
your own invention.

Also locate, early, how the project runs and tests itself — its test framework and its build/run tool,
read off the repo's own manifest, config, and existing tests. You'll need the test runner in phase 3.

### 1. Risk-rank the surface

Do not read linearly. Go where bugs actually live: boundary and null/empty inputs, error and
exception paths, money/precision math, concurrency and idempotency, state and persistence,
authorization checks, time/timezone/locale handling, and the contracts between layers. Read the
target function together with its callers and its existing tests — many bugs are mismatches between
what a function promises and what its callers assume.

For the concrete catalog of high-yield bug classes and what to inspect/grep for each, read:
- **Backend / API / data:** `references/backend-bug-patterns.md`
- **Frontend / UI / client state:** `references/frontend-bug-patterns.md`
- **Security (read when the surface handles external input, auth, URLs/paths, file access,
  serialization, or secrets):** `references/security-bug-patterns.md`
- **Performance (read when the surface has loops over query results, list endpoints, caches,
  hot paths, or user-sized input):** `references/performance-bug-patterns.md`

If the target calls (or is called by) **another service** and a bug may cross that boundary, you can't
verify it from this repo alone. Follow `references/cross-service.md`: ask the user for that service's
folder/repo path — or to continue without it — and only when a finding actually depends on it. A
finding you can't verify across the boundary stays **Suspected**, never Confirmed.

### 2. Form precise hypotheses

For each suspected defect, write it down as **precondition / input → expected → actual (suspected)**.
A hypothesis you can't phrase that crisply isn't ready to test yet. This framing is also exactly what
the unit test in the next phase needs to assert.

### 3. Confirm with a unit test (primary path)

This is the default way every bug gets proven. Write the *smallest* unit or component test that fails
if and only if the bug exists, using the **project's own test framework and build tool** — detect what
the project already uses and follow its conventions; never introduce a new framework. Keep it isolated
and deterministic — no network or shared state unless that's the bug itself.

Where the repro lives is decided by **one property, not the language**: does a test in this project run
as a standalone file, or must it be compiled/built against the project first?

- **Runs standalone** → the repro file lives in **`qa-bug-hunt/repros/`** and runs by path, so it
  never enters the source tree, never runs in CI, and never pollutes the suite.
- **Must build against the project** → a loose file can't resolve the project's types, so keep it
  **contained**: a throwaway test target inside `qa-bug-hunt/repros/` that references the project (or a
  REPL for logic-only checks). Because this skill is read-only on the codebase, repros are never placed
  in the project's own source/test tree.

**Read `references/repro-execution.md` for the full procedure** — toolchain detection, the
contained-test-target / REPL approach for compiled languages, and where to add your own per-stack
shortcuts.

For suspected **concurrency/idempotency** bugs, read `references/concurrency-confirmation.md` —
it shows how to actually trigger the race and capture it as a consistently failing test, instead
of leaving every race Suspected-by-inspection.

Run isolated/read-only repros directly (briefly showing what you're running); confirm first only if a
repro could change data or hit a shared environment. Capture the exact output verbatim — that output is
the evidence.

Write the test so it **fails while the bug is present**, and **deliver it failing (red)**. It doubles as
a regression test that *would* flip green once **the team** fixes the code, but **you never apply that
fix to make it pass** — do not edit any file outside `qa-bug-hunt/` to turn a repro green, even
momentarily, even intending to revert. A repro that passes because *you* changed the source is not a
hunt result, it is a read-only violation; the green state is hypothetical — describe it, never produce
it. Keep the repro file in `qa-bug-hunt/repros/` as part of the run record — do not delete it.

A finding is **Confirmed** only if the repro fails as predicted. If it unexpectedly passes, the code
is probably correct (or the hypothesis was wrong) — say so plainly. If no unit-level repro is
possible because the defect isn't observable at that level, go to phase 4. The one exception is a defect
that **is** the code itself, with no behavior to run: a committed secret, ECB mode, or an unsafe
deserializer called on untrusted input (see `references/security-bug-patterns.md`). Those may be
**Confirmed by inspection**, citing the exact location. Nothing else may: code that merely looks wrong
stays Suspected.

### 4. Escalate to the browser only when a unit test can't see it

Some defects cannot be observed by any unit/component test: visual/layout breakage, hydration
mismatches, focus and keyboard behavior, client-state races, expired-session handling, full
end-to-end flows. For these, escalate in cost order — **cheapest tool that can prove it wins**:

1. **Playwright CLI first.** Write a real Playwright test (`@playwright/test`, run headless with
   the Playwright `test` command) as the repro, in `qa-bug-hunt/repros/`. It's deterministic, reusable, and
   cheap — the same "smallest failing test" discipline as phase 3, just at the browser level.
2. **Playwright MCP only when the CLI isn't enough** — a login you can't script, live DOM exploration,
   or watching an unknown failure happen to work out the repro. **This is your call, not the user's:**
   when you judge the CLI can't prove it, escalate yourself — don't ask the user "should I use the
   MCP?". Where feasible, codify the result back into a CLI test for the record.

**Act as a real end user** in every browser test: reach the screen and trigger the bug the way a person
would, through what's visible on the page, and judge the result by what a person would see
(`references/ui-verification.md` → *Act as a real end user*).

If a component test could have caught it, prefer that and don't open a browser at all. Driving the
browser and capturing evidence: `references/ui-verification.md`; authenticating it:
`references/auth-and-sessions.md`. Save all browser evidence under **`qa-bug-hunt/evidence/`**.
Every UI finding's screenshots are **marked**: a thin red outline and a numbered badge on the element
that proves the bug, with the explanations in a legend under the image. Nothing written may cover
the app. Take one shot per claim, and open each image to check it before you use it. The
rules and the recipe are in `references/ui-verification.md` → *Marked screenshots*.

The Playwright MCP is **off by default**, so non-UI hunts load no browser tools. When you decide you
need it and it isn't connected, **provision it yourself** (your action, not the user's decision) —
add it by following its official instructions (https://github.com/microsoft/playwright-mcp), at **user
scope** and with the storage capability on; tell the user you've added it
and that the connection takes effect after a reload (`/reload-plugins` or restart), then continue once
it's live. One-time setup per machine. Reproduce against a **local or staging** URL, never production,
unless explicitly told otherwise — verification can mutate state, so **confirm before driving the
browser against any non-local environment**.

**API, command-line, and other terminal bugs get an image too.** For every Confirmed one, save the real
output as text in `qa-bug-hunt/evidence/`, then make a marked image of it with the
script in `references/terminal-evidence.md`.

### 5. Write the report to a file

Write the findings to a single **uniquely-named markdown file inside `qa-bug-hunt/`**, using the
severity rubric and template in `references/bug-report-format.md`.

- Filename: `bug-report-<UTC-timestamp>-<slug>.md`, where the timestamp is `YYYYMMDD-HHMMSS` from the
  system clock (`date -u +%Y%m%d-%H%M%S`) and `<slug>` is a short kebab-case tag for the target
  (e.g. `auth-login`, `csv-parser`). The timestamp keeps every run's report unique.
- One report file per run; it holds all findings from that run.
- Reference evidence by relative path (`./evidence/...`, `./repros/...`) so the report and its
  evidence travel together.

After writing the file, give the user a short summary in chat, the *Tested / not tested* lines, **and the full
path to the report file**.
Lead with the most severe finding, and label every finding Confirmed vs Suspected. Every finding's
**first row, directly under its title and before Status/Severity**, is `In short: …` — one or two
plain-language sentences a junior can follow, describing what the user sees go wrong with **no code
terms** (no function, variable, or file names). E.g. *In short: the FAQ answers "Yes, 14 days…" to
everyone, even though the page's buttons correctly stop offering a trial once it has been used.* Even
for a library or internal bug, say it in everyday words — not *"`append_to()` with no `target` returns
`['a','b']`"* but *"the list keeps items from earlier calls, so each new call starts with old leftovers
instead of empty."* Each finding begins:

```
### <title>
- In short: <plain-language sentence(s)>
- Status: …
```

Every finding also
carries a **Manual reproduction** entry — by-hand steps through a UI/API/CLI surface, or an honest
"not manually reproducible" note, marked walked-by-hand vs derived (per `references/bug-report-format.md`)
— in addition to, never instead of, the automated repro. The report may include a root-cause hypothesis
and a suggested-fix *recommendation* for the team, but this skill never applies it.

### 6. Update the knowledge base

After reporting, write or refresh this target's card in the knowledge vault (see
`references/knowledge-base.md`): toolchain and map if newly learned or changed, updated risk hotspots,
this run's findings appended to the known-issues ledger (with repro paths and status), and a fresh
`refreshed:` stamp at the current commit. Keep it concise — facts and pointers, never secrets or data.
So the next hunt on this target starts warm. (Suppressed if the optional read-only hook is enabled,
since it blocks writes outside `qa-bug-hunt/`.)

## Guardrails

These protect the user's environments and data, and they keep findings trustworthy:

- **Never modify application code while hunting.** This is a QA pass: it finds, reproduces, and reports
  bugs — it does not fix them, even if asked. This holds **even when the request says "fix it," even to
  demonstrate that a fix works, and even if you intend to revert it** — never run Edit/Write/MultiEdit on
  the **target project's own files**: its application code, tests, configs, anything in the repo being
  hunted *except* `qa-bug-hunt/`. The report *recommends* the fix in prose, it never applies it. A report
  that says the fix was "not applied" while the source file is actually changed is a **correctness
  failure — worse than missing the bug**, because it lies about the working tree. (Writing the knowledge
  vault / resource registry at `$QA_KNOWLEDGE_DIR` — normally outside the repo — is a separate, intended
  write, not target code; see phases 0 and 6.) This is enforced by behavior and scoped to the hunt; the
  *optional*, off-by-default hook (in the plugin's GitHub repo) can hard-enforce it for dedicated hunt sessions, but the
  skill never blocks normal development.
- **Before reporting, verify you stayed read-only.** As the last step before writing the report, confirm
  you changed no file in the **target project** except under `qa-bug-hunt/` — on a git checkout,
  run the phase 0 command again with `W=after`; it should print `UNCHANGED`. Otherwise it lists what differs.
  Caches and build output left by running the project's own tests aren't source changes.
  Changes that were already in the baseline are the user's own work, not a violation. For any new
  difference, work out whether you made it (the user may be editing during the hunt). If you did, you
  broke the invariant: revert is not the
  remedy — say so plainly in the chat and do not ship a report whose "not applied" claim contradicts the
  working tree.
- **Never see or type passwords, never create accounts, and never put secrets in tests, the repo, or
  chat.** The human logs in by hand, or keeps test credentials in a `.env` file that your test programs
  load (`references/credentials.md`) — never pasted into chat. A value is used for the run only, goes only
  to the user's own app under test, and is **never written to disk** by you (tests, cards, report,
  evidence, registry), and is scrubbed from saved evidence and the report. See
  `references/auth-and-sessions.md`.
- **Verify against local/staging, not production**, unless explicitly told. Prefer read-only
  investigation; ask before running anything that writes, migrates, deletes, or hits a shared
  environment.
- **Understand the root cause before writing a finding** (so the report explains *why*, not just
  *what*); and if you've tried to reproduce the same thing about three times without progress, stop,
  summarize what you tried and what's still unclear, and ask one focused question rather than thrashing.
- **Treat a flaky existing test as a signal, not a confirmed bug.** When the project's own suite
  surfaces a failure, rule out flakiness (re-run; check for order/time/network dependence) before
  reporting it — an intermittent failure is worth noting, but don't log it as a deterministic defect.
  Full triage procedure (flaky vs known-failing vs in-scope regression) in
  `references/scope-and-tokens.md`.
- **Don't inflate.** Confirmed and Suspected are different words for a reason; uncertainty stated
  honestly is more useful than a long list of maybes presented as facts.
