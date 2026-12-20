<p align="center">
  <img src=".claude-plugin/icon.png" alt="QA Bug Hunter icon: a retro pixel bug in sunset colors" width="160">
</p>

<h1 align="center">QA Bug Hunter</h1>

<p align="center">
  <b>Finds bugs in your code, proves they're real, and explains them in plain language.</b><br>
  A Claude Code plugin for frontend and backend projects, and a great fit for apps built with AI.
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="#built-your-app-with-ai">For AI-built apps</a> ·
  <a href="#testing-with-logins-apis-and-databases">Logins and APIs</a> ·
  <a href="#what-you-get">What you get</a> ·
  <a href="#where-things-are-saved">Where things are saved</a> ·
  <a href="#how-it-behaves-the-rules">How it works</a>
</p>

---

Ask an AI to review code and you often get a long list of maybes. QA Bug Hunter works like a careful QA
engineer instead: it works out what the code is *supposed* to do, looks where bugs usually hide, and
**writes a failing test for each bug it suspects**. If it can't prove a bug, it says so.

- **Proof, not guesses.** Every finding is marked **Confirmed** or **Suspected**, with the evidence.
- **Readable by anyone.** Each finding opens with an *In short* line that needs no coding knowledge.
- **Works with your stack.** It uses your project's own language and test tools.
- **Tests like a real user.** When a test can't show a UI bug, it opens a browser, clicks through like a
  person would, and marks the problem on a screenshot.
- **Tells you what it didn't test.** Every report lists what was covered, what wasn't, and why.
- **Asks for what it needs.** If a token or login is missing, it asks instead of quietly skipping that part.
- **Remembers.** The next hunt on the same project starts from what it learned and re-checks old bugs.
- **Reports, doesn't fix.** It's designed to leave your code alone, so you decide what changes.

## Quick start

In Claude Code:

```
/plugin marketplace add MartinHar/qa-bug-hunter
/plugin install qa-bug-hunter@qa-bug-hunter
```

Then start a hunt:

```
/qa-bug-hunter:hunt src/checkout       # one folder
/qa-bug-hunter:hunt recent changes     # what you (or your AI) just changed
/qa-bug-hunter:hunt whole codebase     # everything; slowest and uses the most tokens
```

Or just ask: *"Find bugs in the login page."*

## Built your app with AI?

This is where QA Bug Hunter is especially useful. AI tools write code quickly, and that code usually looks
clean and runs fine on the first try. The bugs tend to hide in what nobody tried:

| Common gap in AI-built apps | What the hunter checks |
|---|---|
| Only the happy path works | Empty lists, missing values, huge inputs, slow or failed requests |
| Screens that look protected but aren't | Whether one user can open another user's data |
| Frontend and backend disagree | Mismatched fields, types, and error handling between the two |
| Double clicks and retries | Duplicate orders, payments, or records |
| Tests that pass but prove little | What the code should do, not just whether the tests are green |
| Code nobody has fully read | Reads the risky parts first and explains problems in plain words |

You don't need to know the codebase, or write code, to use it. A good habit: after each AI coding session,
run `/qa-bug-hunter:hunt recent changes` before you ship.

## Testing with logins, APIs, and databases

Some bugs only appear once you're logged in. Give the hunter test credentials through one `.env` file.

**1. Put your repos and a `.env` file in one folder**

```
my-workspace/
├── .env            <- your test credentials
├── orders-api/     <- one repo, or as many as you like
└── web-app/
```

**2. Add what your app needs.** Use any names you like, in capital letters. For example:

```
API_BASE_URL=https://staging.example.com/api
API_TOKEN=your-test-token

UI_BASE_URL=https://staging.example.com
UI_USERNAME=your-test-user
UI_PASSWORD=your-test-password

DB_URL=your-read-only-test-database-address
```

**3. Start Claude Code in that folder and say where the file is, once:**

> Find bugs in orders-api and web-app. The test credentials are in the .env file in this folder. Use them,
> and remember where the file is.

Next time, just ask for the hunt. If a token has expired, it tells you which name to update.

**What happens with your credentials**
- The tests it runs load the values straight from the file. Claude works with the **names** only.
- It's told to take credentials only from that file, or from you logging in, and never to look for them
  elsewhere on your computer.
- They're used only against your own app. It asks first if an address looks like production, and before
  anything that would change data.
- Only the file's **location** and the names are remembered, never the values.

**Recommended: lock the file.** The rules above are instructions, and in our tests Claude has sometimes opened
the file anyway. To block that, create `.claude/settings.json` in the same folder with:

```json
{
  "permissions": {
    "deny": ["Read(./.env)"]
  }
}
```

Claude's file tools then refuse to open it, while the test programs can still use it. It protects the file, but
it isn't a complete barrier: a program Claude runs could still print a value. That's why test accounts matter.

**Stay safe:** use test accounts on local or staging, a read-only database user, and short-lived tokens.
Don't put production credentials in this file. If the folder is itself a git repo, add `.env` to its `.gitignore`.

## What you get

A report in a `qa-bug-hunt/` folder, with the failing tests saved beside it. The folder is created in your
root folder: the repo you're in, or the folder that holds your repos. If there isn't one (for example, you
started in your home folder), it goes in `Documents/qa-bug-hunt/`. Reports are never kept in a temp folder,
and Claude gives you the full path at the end.

A finding looks like this (example, shortened):

> ### Trial FAQ shows the wrong answer to returning customers
> - **In short:** the FAQ answers "Yes, 14 days…" to everyone, even though the page's buttons correctly
>   stop offering a trial once it has been used.
> - **Status:** Confirmed
> - **Severity:** Medium. Returning customers are promised something they can't have.
> - **Steps to reproduce, expected vs. actual, evidence, likely cause, suggested fix…**

### What was tested, and what wasn't

Every report opens with two short lines, so you know how far to trust it. You get them even when no bugs were
found:

> - **Tested:** login form (browser), order totals (unit tests), orders API with a token (live)
> - **Not tested:** refunds (no test account), admin pages (no admin login)

### Pictures of the bug

- **Screens:** a screenshot with a thin red box around the problem and a short explanation underneath, so
  nothing covers the bug.
- **APIs, commands, and databases:** an image made from the real saved output, marked the same way. Tokens
  and passwords are replaced with `***`. The text is saved too, and your own screen is never captured.

<p align="center">
  <img src="assets/example-api-evidence.png" alt="Example evidence: asking the API for zero orders returns five, outlined in red" width="600">
</p>

The images need a browser on your computer, such as Chrome. Without one, API and command-line bugs still come
with the saved text.

### Tested like a real user

For screens, the hunter is told to act like a real person, not a script. It starts where a user would, clicks
what's visible, and tries what people really do: double-clicking a button, going back, refreshing halfway,
leaving a field empty, or using a phone-size screen. Then it asks: *would a user notice something wrong here?*

### If it needs something from you

If a token, login, or address is missing, it asks for everything in one message and tells you where to put it.
You can also say "continue without", and those parts are listed as not tested.

**We use it on ourselves.** A hunt on this repository confirmed 18 issues, 10 of them reproduced with
failing scripts. One was a test of our own that passed even when nothing had run.

> **It reports, it doesn't fix.** Even if you write *"find the bug and fix it"*, it's built to stop at the report
> and leave your code unchanged. Ask for the fix in a new message. This is an instruction Claude follows, not a
> technical lock. If you need a hard block on file edits, turn on the
> [read-only hook](https://github.com/MartinHar/qa-bug-hunter/blob/master/hooks/README.md).

## Where things are saved

Everything stays on your computer as plain files you can open, read, or delete.

| What | Where |
|---|---|
| **Reports**, one per run with the date and time in the name | `qa-bug-hunt/` in your root folder |
| The tests and pictures that prove each bug | `qa-bug-hunt/repros/` and `qa-bug-hunt/evidence/` |
| **Memory:** one file per project, with how it's built, its risky areas, and the bugs found so far | `~/.qa-bug-hunter/knowledge/` |
| Where your shared folders and `.env` file are (locations and names, never passwords) | `~/.qa-bug-hunter/knowledge/resources.md` |

The memory folder is hidden because its name starts with a dot. To open it:

- **Mac:** `open ~/.qa-bug-hunter/knowledge`
- **Windows (PowerShell):** `explorer "$HOME\.qa-bug-hunter\knowledge"`
- **Linux:** `xdg-open ~/.qa-bug-hunter/knowledge`

It's created on your first hunt. The next hunt reads it, looks mainly at what changed, and re-checks old bugs, so
keep `qa-bug-hunt/repros/`. To make it forget a project, delete that project's file.

---

# How it works in detail

The plugin **only runs when you ask it to hunt bugs**. The rest of the time it does nothing and never
blocks normal development, code-writing, or other tools. It contains:

- **`qa-bug-hunter` skill** — the methodology: establish intended behavior → risk-rank the code →
  form precise hypotheses → **confirm with a unit test** → (only if a unit test can't see it) verify
  in a real browser → write a Confirmed-vs-Suspected report with evidence. It activates only on
  explicit bug-hunting requests and is inert for build/implement/fix work.
- **Browser-based UI verification, decided by the plugin.** For UI bugs it writes a **Playwright CLI**
  test first (no setup, used automatically). When the CLI genuinely can't prove a bug, the plugin
  suggests a **Playwright MCP** (a real interactive browser). The MCP isn't loaded during non-UI hunts (so
  they carry no browser overhead); the first time one is needed the plugin asks you once, then sets it up, and
  after that it's used automatically.
- **An optional read-only hook** (**disabled by default**, shipped in the GitHub repo) — for dedicated hunt-only
  sessions, hard-blocks writes outside `qa-bug-hunt/`. Off by default precisely so it never interferes
  with normal development; see [hooks/README.md](https://github.com/MartinHar/qa-bug-hunter/blob/master/hooks/README.md) before enabling.

## How it behaves (the rules)

1. **It thinks before acting, and asks only when it matters.** Its one up-front question (unless your
   request already answers it) is **scope** — find bugs in a specific commit, a branch, recent changes,
   or the whole codebase (the last being the slowest and most token-heavy). Beyond that it doesn't
   assume silently but doesn't interrogate either: only when something genuinely ambiguous would change
   what it does, it asks 1–2 key questions as pickable options, in plain language, and only about things
   a QA can answer (which feature, expected vs. actual, which environment) — never about the code or
   framework, which it works out itself. It confirms before any consequential action (changing data,
   hitting a shared environment). This blends Andrej Karpathy's "think before coding" guidelines with
   the superpowers plugin's lightweight brainstorming and its failing-test-first / root-cause
   discipline.
2. **It works token-efficiently.** Scoping to a commit/branch/recent-changes is the main cost lever, so
   it defaults you there and treats whole-codebase as the expensive fallback. It locates with grep then
   reads only the relevant ranges, runs your linter/type-checker/tests (and LSP, if installed) to catch
   the cheap defects before reading source, and fans out with subagents on large scopes — spending its
   reading budget on the logic and edge cases that actually need a careful look. See
   `skills/qa-bug-hunter/references/scope-and-tokens.md`.

   For **whole-codebase** runs there's a dedicated high-quality
   pipeline, because the real risk there is attention decay, not tokens: it maps the repo, risk-ranks
   and partitions it, deep-scans each partition in its **own subagent context** so attention stays
   sharp, runs a **cross-cutting seam pass** for the inter-module/contract bugs per-file reading misses,
   then consolidates and **clusters findings by root cause** — and leaves a coverage record of what was
   examined and where the blind spots are. See `skills/qa-bug-hunter/references/whole-codebase-hunt.md`.
3. **Unit tests are the primary confirmation path.** Every suspected bug is first reproduced with the
   smallest possible unit/component test in your existing runner. The browser is only used when a
   defect genuinely can't be seen at the unit level (visual breakage, hydration, focus/keyboard,
   client-state races, expired-session handling, end-to-end flows).
4. **Everything the run produces goes in `qa-bug-hunt/`** at your project root, and that folder is
   always gitignored.

**It only acts when you ask for a bug hunt, and it is designed never to modify your code.** Outside an explicit
bug-hunting request it stays out of the way — it won't trigger on, block, or constrain feature work,
fixes, or other tools. While hunting, the repro tests it writes are its only output and they live
inside `qa-bug-hunt/`; a report may *recommend* a fix in text, but applying fixes is out of scope. The
"no code changes" guarantee is behavioral and scoped to the hunt; if you want it hard-enforced for
dedicated hunt sessions, enable the [optional hook](https://github.com/MartinHar/qa-bug-hunter/blob/master/hooks/README.md) — it's off by default so it can't
interfere with normal development.

## Cross-service awareness (on demand)

Services that call services hide their worst bugs at the boundaries. The hunter works one repo at a
time, so when a finding actually depends on another service it **asks you for that service** — it tells
you which dependency it needs and why, and you either give it the folder/repo path or tell it to
continue without. It never guesses across the boundary and never requires a path to proceed:

- **Give a path** → it reads that repo read-only and targeted (just the relevant contract), uses it to
  confirm or refute, and caches a short **service card** so it's asked once, not every hunt.
- **Continue without** → anything depending on the unseen service is reported **Suspected**, not
  Confirmed, with an "unverified — needs <service>" note.

Cards are plain markdown under `$QA_KNOWLEDGE_DIR` (default `~/.qa-bug-hunter/knowledge/`) —
which doubles as an **Obsidian vault** you can open directly (graph/backlinks/search) with no MCP or
plugin, since it's just a folder of `.md`. Cards are treated as hints to verify, with a `refreshed:`
date so staleness is visible. (Optional: point Claude at the vault via a filesystem Obsidian MCP, only if
you want Obsidian's own search; the filesystem path needs nothing.) See `references/cross-service.md`.

**It also learns across runs.** Each card carries a tool-maintained *hunt profile* — toolchain, map,
risk hotspots, and a known-issues ledger — that the hunter writes at the end of a run and reads at the
start of the next one. A repeat hunt on the same target starts **warm**: it skips re-deriving the
toolchain and structure, and re-examines only what changed since last time. When the target is a git
checkout it works that out with a *local* git diff against the last-hunted commit (no remote access —
never touches GitHub/Azure/GitLab); when there's no usable git history (not a checkout, a shallow CI
clone, no git binary) it falls back to cheap file fingerprints, or just re-verifies. Prior findings
become a regression checklist — it re-runs their repros to see if they're fixed or have regressed (no
git needed for that). Findings carry a stable fingerprint, so repeat runs dedupe against the ledger
instead of re-reporting known bugs, and a previously-fixed bug that fails again is flagged
**regressed**. Cached facts are a warm start, never a verdict; every finding is still freshly
reproduced. See `references/knowledge-base.md`.

**It also remembers where your shared resources live.** Hand it a path once — your data models, a
shared schema package, a dependency repo — and it records that in a user-level **resource registry**
(`~/.qa-bug-hunter/knowledge/resources.md`, or wherever `$QA_KNOWLEDGE_DIR` points). Every later hunt,
on any service, checks the registry before searching or asking, so it never re-hunts for the same path.
If a remembered path moves, it tells you and asks for the new one instead of failing. Point
`$QA_KNOWLEDGE_DIR` at a shared path to share the registry across a team. See
`references/resource-memory.md`.

## The `qa-bug-hunt/` working folder

On each run the skill ensures this exists in your root folder (or in `Documents` when there isn't one) and **self-ignores** via its own
`.gitignore` containing `*` — so it never appears in `git status` and you never have to edit your
repo's root `.gitignore`:

```
qa-bug-hunt/
├── .gitignore                                  # contains: *  (ignores the whole folder)
├── bug-report-<UTC-timestamp>-<slug>.md        # the deliverable, one per run, unique name
├── repros/                                      # the failing tests written to confirm bugs (kept)
├── evidence/                                    # screenshots, traces, console/network captures
└── .auth/                                        # storage-state session files, if used
```

The report is a markdown file named `bug-report-YYYYMMDD-HHMMSS-<slug>.md`; the timestamp makes every
run unique. It references its evidence by relative path so report + evidence travel together.

> If your local test discovery picks up `qa-bug-hunt/repros/` during normal runs, exclude it in your
> runner. In CI it's a non-issue — the folder is gitignored so it isn't checked out. For compiled
> stacks (C#/Java/Go), where a test must build against the project, the repro is kept **contained**
> under `qa-bug-hunt/` (never in your source tree) — see
> `skills/qa-bug-hunter/references/repro-execution.md`.

## Permissions & data

What this plugin reads, writes, and runs — so there are no surprises:

- **Read-only on your code.** During a hunt it is designed never to modify application code, even if asked
  (see the note under [What you get](#what-you-get)). The only
  files it writes in your project are repro tests and run artifacts under `qa-bug-hunt/` (always
  gitignored). An optional, **off-by-default** hook can hard-enforce this.
- **Writes to Documents only as a fallback.** When there's no usable root folder, reports go to
  `~/Documents/qa-bug-hunt/`. Saved login sessions never go there, since Documents is often synced to the
  cloud; they go to `~/.qa-bug-hunter/.auth/`.
- **Writes outside the workspace (home dir).** It keeps a small knowledge vault at `~/.qa-bug-hunter/`
  (override with `$QA_KNOWLEDGE_DIR`) — per-codebase cards and a resource registry of local paths you
  give it. It stores **paths and non-sensitive notes only, never secrets or data**. Delete the folder
  any time to reset.
- **Credentials.** If you point it at a `.env` file, the test programs it runs load the values from there.
  It's designed to use credentials only against your own app, and never to show their values in the
  conversation or save them in reports, notes, or tests. It remembers only the file's location and the
  credential names. It never creates accounts or asks you to paste a password or token into chat.
- **Session files.** If you capture a browser session for repeatable UI checks, the live
  `storage-state` lives under `qa-bug-hunt/.auth/` (gitignored) — treat it like a credential.
- **Dependency scans ask first.** In a security or whole-codebase hunt, the hunter may offer to run an auditor you
  already have installed, such as `npm audit` or `pip-audit`. These send your **package names and versions** to services
  such as the npm registry, PyPI, or OSV, so it asks first: *always for this project*,
  *just this once*, or *no, don't ask again*. The report says when it ran. Your answer is saved in
  `~/.qa-bug-hunter/knowledge/choices.md`; tell the hunter if you change your mind, or delete the line.
- **Pasted tickets stay on your machine,** in `~/.qa-bug-hunter/knowledge/tickets/`, until you delete them.
- **Nothing auto-runs on install.** There is no bundled `.mcp.json`, so enabling the plugin starts no
  background processes and no MCP. Browser tooling is pulled in **only during a UI bug hunt, only when
  needed**: the plugin runs the project's own tests and the repro tests it writes, and — when a UI bug
  can't be proven with the Playwright CLI — it asks before adding the Playwright MCP,
  following its official instructions. The optional Obsidian vault MCP is never added for
  you. It always asks before anything that could change data
  or hit a shared/non-local environment.

## Install

Install straight from GitHub — this repo is itself a Claude Code marketplace. In Claude Code, run:

```
/plugin marketplace add MartinHar/qa-bug-hunter
/plugin install qa-bug-hunter@qa-bug-hunter
```

Verify with `/plugin` (or `claude plugin list`). Update later with `/plugin marketplace update`.

To try it for one session without installing, see
[INSTALL.md](https://github.com/MartinHar/qa-bug-hunter/blob/master/INSTALL.md).

> This is the way to install today — the plugin isn't in Anthropic's `claude-community` marketplace
> yet. For other methods (personal skills dir, sharing with a team) and the maintainer release flow,
> see [INSTALL.md](https://github.com/MartinHar/qa-bug-hunter/blob/master/INSTALL.md). Validate the manifest after edits with `claude plugin validate ./` from
> the repo root.

## The browser (only for UI bugs) — handled for you

For UI bugs a unit test can't catch, the skill verifies in cost order: it writes a **Playwright CLI
test** first (`@playwright/test`, headless, cheap and reusable, kept in `qa-bug-hunt/repros/`), and
only escalates to the **Playwright MCP** when the CLI isn't enough — an unscriptable login, live DOM
exploration, or watching an unknown failure to form the repro. **The plugin works out
when it's needed, and asks you once before adding it.**

The MCP isn't loaded during non-UI hunts (zero browser overhead). The first time a hunt actually needs
it and you agree, the plugin sets it up, following the
[Playwright MCP's official instructions](https://github.com/microsoft/playwright-mcp), at user scope so every project can use it. Adding an MCP connects after a reload, so that first time you'll do one `/reload-plugins`
or restart — a **one-time step per machine**. After that the browser stays connected and the plugin
uses it with no setup and no prompts. (For a team, add `-s project` or drop the
equivalent into the project's `.mcp.json`.)

## Auth in 30 seconds

**Easiest:** keep test credentials in one `.env` file and tell the hunter where it is. See
[Testing with logins, APIs, and databases](#testing-with-logins-apis-and-databases) near the top.

Other options, with full detail in `skills/qa-bug-hunter/references/auth-and-sessions.md`:

- **Log in by hand:** Claude opens the login page, you log in, and the session is kept. Use this for SSO,
  captchas, and one-time codes.
- **Save a session:** log in once and store it in `qa-bug-hunt/.auth/state.json` (ignored by git), then
  reuse it in later runs.
- **Several users:** one saved session per user (`userA`, `userB`, `admin`), for checking who can see what.

## How to use it

Point Claude at a target and ask it to hunt — or use the slash command for a guaranteed start:

```
/qa-bug-hunter:hunt                      # asks the scope question
/qa-bug-hunter:hunt src/services/auth    # hunts that target directly
/qa-bug-hunter:hunt whole codebase       # triggers the whole-codebase pipeline
```

Natural-language examples:

- "Find bugs in `src/services/auth.py` — focus on edge cases and error handling."
- "QA this PR diff and confirm anything you find with a test."
- "Audit `components/LoginForm.vue` for state and validation bugs."
- "Find bugs in the whole repo." (triggers the whole-codebase pipeline)
- "Hunt bugs in `https://github.com/owner/repo`." (clones the remote, then hunts it — see below)

### Hunt a remote repo by URL

The target can be a **repo URL** instead of a local path — GitHub, GitLab, Azure DevOps, Bitbucket, or
any git remote (HTTPS or SSH, and web URLs that point at a branch/commit work too). The plugin clones
it to a folder you name and then hunts the clone like any local repo. Private repos use your existing
git credentials (`gh` auth / SSH keys / credential helper) — you're never asked to paste a token. Before
running any of the cloned code it asks you once; if you say no, it reports what it found by reading. A
repeat hunt on the same remote starts warm (re-fetch + diff). See
[remote-targets.md](skills/qa-bug-hunter/references/remote-targets.md).

It first asks the scope question (commit / branch / recent changes / whole codebase) unless you've
already said, reads the code and its contract, writes the smallest failing test in your project's own
framework (shown before it runs; in `qa-bug-hunt/repros/`), escalates to the browser only when a unit
test can't see the bug, and writes a Confirmed-vs-Suspected report to `qa-bug-hunt/`. It detects and
uses each project's own test framework and build tool, so it works the same whatever the language.

### Example run (shape)

```
You:    Find bugs in the utils module.
Claude: What should I scan?
        (a) a specific commit  (b) a branch  (c) recent changes  (d) the whole utils module
You:    d
Claude: [reads utils/, runs the type-checker + existing tests, flags a suspicious default arg]
        Hypothesis: append_to() reuses one shared list across calls (mutable default), so a fresh
        call doesn't start empty. Writing a repro:
        [shows qa-bug-hunt/repros/test_append_to.py, runs it — it fails as predicted]
        Confirmed. Report written to qa-bug-hunt/bug-report-20260530-141233-utils.md
        - [Medium] append_to() shares state via a mutable default argument (utils/lists.py:7)
          Evidence: ./repros/test_append_to.py  ·  Suggested fix (for your team): default to None and
          create the list inside the function.
```

## Privacy and support

QA Bug Hunter is an independent project. It isn't made, sponsored, or endorsed by Anthropic.

The plugin has no server and collects nothing: no analytics, and nothing is sent to its author. Claude Code
processes your code as it does in any session, and tests talk only to the apps you point them at. Reports
stay in your project's `qa-bug-hunt/` folder and notes stay in `~/.qa-bug-hunter/`; delete either whenever
you like.

Questions, bugs, or a security concern: [open an issue](https://github.com/MartinHar/qa-bug-hunter/issues).
Please don't include credentials or private code.

## Evals

`evals/` holds small scenarios (a planted bug it should catch, correct code it should *not* flag, a
"never fix" check, security and concurrency bugs, a hostile repo, and an inertness check that a pure fix
request bypasses the skill entirely) with
rubrics, so you can confirm the skill still behaves after you edit it. See [evals/README.md](https://github.com/MartinHar/qa-bug-hunter/blob/master/evals/README.md).

## Recommended companions

**Your tickets (optional).** A ticket often says what the code *should* do, and the hunter quotes it as the source of
"expected". There are two ways to share one:

- **Paste it.** Copy the ticket's description into your request. The hunter saves it on your machine, in
  `~/.qa-bug-hunter/knowledge/tickets/`, and uses it in later hunts. Delete the file to forget it.
- **Connect your tracker:** Jira, GitHub issues, Linear, or any other that Claude Code can connect to. The hunter reads
  the tickets named in your request, branch, commits, and code. For Jira and Confluence, follow
  [Atlassian's official instructions](https://github.com/atlassian/atlassian-mcp-server), then sign in through `/mcp`.

The hunter only reads: it never comments on, edits, or creates tickets. The connection itself acts with your own
permissions in that tracker, so give it read access only where you can.

For real-time diagnostics while hunting, install the official LSP plugins, `pyright-lsp` and
`typescript-lsp`, following each one's own setup instructions. They make step 2 of the token strategy cheaper and
sharper.

## Customizing

- Edit `skills/qa-bug-hunter/SKILL.md` for the workflow and guardrails (SKILL.md changes apply
  immediately in-session; other component changes need `/reload-plugins`).
- Edit the catalogs in `references/` (backend, frontend, security, performance,
  concurrency-confirmation) to
  encode your domain's invariants (money/rounding, idempotency).
- The browser is read-only-safe and optional; tune its flags when you enable it (isolated vs.
  persistent, viewport, proxy) — see `references/auth-and-sessions.md`.
- Hard read-only enforcement is **optional and off by default**, so the plugin never blocks
  normal development. The skill is read-only by behavior while hunting; enable the hook only for
  dedicated hunt sessions — see [hooks/README.md](https://github.com/MartinHar/qa-bug-hunter/blob/master/hooks/README.md).

## Layout

The full GitHub repo. The plugin-directory version leaves out `hooks/`, `evals/`, and `scripts/`.

```
qa-bug-hunter/
├── .claude-plugin/                # manifests + icon.png
├── assets/                        # images for this README
├── commands/hunt.md               # /qa-bug-hunter:hunt — deterministic entry point
├── agents/partition-scanner.md    # subagent type for whole-codebase deep scans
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
│   │   ├── remote-targets.md
│   │   ├── test-design.md
│   │   ├── tickets.md
│   │   ├── whole-codebase-hunt.md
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
├── .gitignore
└── README.md
```

> Created by **Martin Harutyunyan**.