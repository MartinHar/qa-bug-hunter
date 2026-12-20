# Whole-codebase hunt (high-quality mode)

Whole-codebase is the most error-prone scope, and the reason isn't tokens — it's **attention decay**:
one context can't hold an entire repo without the model starting to skim, so quality drops the longer
the run goes. So **never read the repo end to end in a single context.** When the scope is the whole
codebase, follow this pipeline. Each slice gets full attention, coverage is
tracked, and cross-cutting bugs get a dedicated pass.

**Small project? Skip the helpers.** If the setup step didn't print LARGE (3,000 lines or fewer), read it yourself in one pass, riskiest files first. Still check the contracts between its parts. Everything below is for larger repos.

**Generated or near-identical files?** You may check those with a script that compares each one with its own docs, instead
of sending them to scanners. Read the files that differ as usual. **Write `coverage.md` either way**, saying how each part
was checked: by a scanner, by you, or by script.

## Warm start — a repeat whole-codebase hunt is incremental, not cold

Before mapping from scratch, check the knowledge base (`knowledge-base.md`). If this repo has a card
with a cached **map, dependency graph, and partition risk-ranking**, reuse them and run *incrementally*
instead of re-scanning everything:

- Resolve what changed since the card's commit using the staleness rungs in `knowledge-base.md` (local
  git diff, else fingerprints, else a full pass).
- **Deep-scan only the changed partitions** (step 4) and any partition whose risk inputs moved.
- **Re-run the seam pass (step 5) only for contracts the changed files touch** — walk the cached
  dependency graph outward from the changed nodes.
- **Regression-check prior findings**: re-run each cached repro (Confirmed → still open or fixed?
  Suspected → re-examine). No git needed for this.
- Refresh the map/graph/ranking for the changed areas only, and re-stamp the card at the end (step 8).

A first-ever hunt on the repo is the cold path: run every step below in full. Cached knowledge is a
warm start, never a verdict — every reported finding is still freshly reproduced.

## Pipeline

1. **Map the codebase (cheaply, with tools).** Build an inventory before reading deeply: top-level
   structure, modules/packages, entry points, the layers (API · service · data · UI), external
   integrations, and where tests live. Lean on tools rather than reading by hand — `tree -L 2 -d`,
   `cloc`/`tokei` for size, LSP workspace symbols, and an **import/call graph** from a language tool
   (`dependency-cruiser`/`madge` for JS/TS, `go mod graph`, `pydeps`/`importlab` for Python, LSP call
   hierarchy; fall back to grepping import statements). Save the inventory as `qa-bug-hunt/map.md` and
   the edges as `qa-bug-hunt/graph.md` (or a dot/json). The map is the spine; the graph powers the seam
   pass (step 5) and incremental re-hunts.

2. **Gather cheap signals across the whole repo, once.** Run the project's type-checker, linter, and
   full test suite and collect every failure/warning; run any configured static/security analyzer and
   read any coverage report. Pull risk signals from git: churn hotspots
   (`git log --format= --name-only | sort | uniq -c | sort -rn | head -30`), files with many recent
   bug-fix commits, and markers (`rg -n "TODO|FIXME|HACK|XXX"`). High signal, low cost — this seeds the
   whole hunt and tells you where bugs already cluster. Keep each signal **indexed by file** so step 4
   can hand each subagent only the signals for its slice.
   **Write every tool's raw output to `qa-bug-hunt/signals/<tool>.txt` and read only a digest** — the
   count plus the top offending files (`… | sort | uniq -c | sort -rn | head -20`). A full type-checker
   or test dump on a repo this size is thousands of tokens of noise in the one context that has to last
   the whole run; subagents get the per-file slice from the file, not the dump from your context. See
   `scope-and-tokens.md`.

3. **Partition, size, and risk-rank.** Split the repo into coherent partitions (by module/package/
   layer) and rank each by risk from the signals above: complexity, churn, money/auth/concurrency/
   external-IO, low or absent coverage, and tool flags.
   - **Size each partition to fit one context comfortably** — roughly **≤ ~2–3k LOC / ~15–20 files**.
     This is the crux: a partition too large makes the subagent in step 4 decay *inside its own
     context*, which defeats the whole point. **Split** oversized modules along internal seams; **merge**
     tiny sibling files into one partition to avoid overhead.
   - **Apply a risk budget for large repos.** Deep-scan the highest-risk partitions until the budget
     (attention/token) is spent; give the remaining low-risk partitions a **light pass** (tool signals
     only, no deep read) and record that honestly. Don't pretend every line was read.
   - Record everything in `qa-bug-hunt/coverage.md` as a resumable ledger, one row per partition:
     `partition · risk (risky | ordinary, and why) · model · planned depth (deep | light) · status`, where **status** is one of
     `pending · scanning · done · skipped-low-risk · blocked`. This ledger is the resume point and the
     coverage record.

4. **Deep-scan each partition in its own context (in waves).** Dispatch one subagent per partition —
   **prefer the plugin's `partition-scanner` agent type** (it has the confirm-vs-suspect discipline,
   read-only rule, and findings format baked into its system prompt, so the brief stays short); fall
   back to a general-purpose subagent carrying the full brief below if that type isn't available.
   **Don't fan out all at once** — run in **waves of a few (e.g. 3–5)**, merging each wave's summaries
   (step 6 collation) before launching the next, and mark `scanning → done` in the ledger as you go.
   **Pick the model by the work** (see *Which model does what* below), in the `model` option of each subagent.
   If subagents aren't available, process partitions sequentially: scan one, write its summary, drop it
   from working memory, move on — never hold them all at once. This isolation is the biggest quality
   win: full attention per slice, no context bloat.

   **The brief each subagent receives (the same payload every time):**
   - its partition's file list and the `map.md`/`graph.md` slice relevant to it;
   - the **cheap-signal failures scoped to its files** (from step 2) so it starts warm, plus the
     toolchain (test/run commands) so it doesn't re-derive them;
   - the relevant pattern catalog (`backend-` / `frontend-` /
     `performance-bug-patterns.md`; pass every one that fits the partition, not just the first), the
     confirm-vs-suspect discipline, and the report format;
   - the resource registry / service cards (`resource-memory.md`, `cross-service.md`) for anything it
     depends on across a boundary;
   - the rules from any tickets you read (key and the deciding sentence, see `tickets.md`);
   - if the hunt uses credentials, the `.env` file's **path and variable names** plus the rules in
     `credentials.md`, never the values;
   - for a repo cloned from a URL, whether the user has agreed to **running its code**; if not, steps 2 and 4
     are read-only and every finding stays Suspected;
   - an instruction to **confirm in place** (below) and to **note every assumption it makes about other
     partitions** (for the seam pass).

   **Confirm in the subagent's own context — don't defer everything.** The subagent already has the
   code loaded, so for findings it can prove cheaply it writes the smallest failing repro right there
   into `qa-bug-hunt/repros/` (prefix the filename with the partition, e.g. `auth__test_…`, to avoid
   collisions) and captures the verbatim output. Findings that are expensive or **cross-partition** it
   leaves **Suspected** with the assumption recorded, for the seam pass / consolidation to confirm —
   that avoids re-loading the same code later just to write a repro.

   **The structured summary each subagent returns** (not file contents) — one record per finding,
   appended to `qa-bug-hunt/findings/<partition>.md`:
   `id · location (file:line) · precondition→expected→actual · status (Confirmed|Suspected) ·
   severity · expected because (source) · control · missed by tests (why) · cross-partition assumptions · repro path (if Confirmed) · root-cause note`.

   **Cap what comes back.** Each finding is **≤ ~15 lines**, with **no code block longer than ~10
   lines** and no pasted file contents or full tool output — cite `file:line` and let the collating
   context open the range if it needs to. Repro output is summarized to the failing assertion, with the
   verbatim run kept in the repro's own log under `qa-bug-hunt/`. Waves of 3–5 collate into the main
   context, so an uncapped return re-creates exactly the bloat partitioning exists to prevent.

   **Scanners don't do the security check.** If the user asked for one, it runs once, after the report is saved (SKILL.md,
   *The security check*).

5. **Cross-cutting / seam pass — walk the graph, don't guess.** The bugs partitions miss live at the
   boundaries. Drive this pass from the **dependency/call graph** (step 1), not just from self-reported
   assumptions: for each edge between partitions, check the contract on both sides — request/response
   shapes, shared types and enums, events, error/null contracts — plus shared state and invariants
   assumed in one place but enforced in another, data that flows across layers, and auth/permission
   checks that span components. Confirm the cross-partition Suspecteds parked in step 4 here. On a warm
   re-hunt, walk only the edges touched by changed files.

6. **Consolidate, dedupe, cluster, confirm the rest.** Merge all per-partition summaries. Collapse
   duplicates (two partitions often report the same seam bug from each side) and **cluster by root
   cause** — one cause surfaces as many symptoms, so report the cause once with its symptoms listed,
   not fifty items. Most repros already exist from step 4; here you confirm the remaining high-value
   Suspecteds, trace which commit broke each Confirmed High or Critical (`regression-origin.md`), re-run prior repros on a warm hunt, and drop low-value noise. This triage keeps a large
   hunt's report trustworthy instead of overwhelming.

7. **Report with coverage.** Write the report (`bug-report-format.md`) into `qa-bug-hunt/`, led by
   Confirmed Critical/High and root-cause-clustered. Append the coverage record (`coverage.md`): which
   partitions were deep- vs light-scanned, what was skipped under the risk budget, and the blind spots
   — so the team knows the hunt's reach.

8. **Update the knowledge base.** Cache the **map, dependency graph, and partition risk-ranking** on the
   repo's card, append this run's findings to the known-issues ledger (with repro paths and status), and
   re-stamp `refreshed:` at the current commit (see `knowledge-base.md`). This is what makes the next
   whole-codebase hunt incremental rather than cold. (Suppressed if the optional read-only hook is on.)

## Which model does what

Match the model to the thinking the work needs. Always use the short names (`haiku`, `sonnet`, `opus`): they mean the
latest version the user has, so nothing here goes out of date. Never write a version number.

| Work | Model |
|---|---|
| Looking up and listing: the map, the import graph, sorting tool output by file | `haiku` |
| Scanning an ordinary partition (defined below) | `sonnet` (the scanner's default) |
| Logic where a mistake is costly: money, login and permissions, concurrency, stored data, and contracts between parts | `opus` |
| The second reviewer for the highest-risk partitions | `opus` |

**Risky or ordinary?** Ask: *if this is wrong, could someone lose money, lose data, or see or do something they
shouldn't?*
- **Yes: risky, use `opus`.** Charges, refunds, prices, taxes; login and permissions; saving, changing, or deleting
  stored data; things that can happen at the same time; code that two parts or services must agree on.
- **No: ordinary, use `sonnet`.** Showing lists, paging, sorting, filters; formatting text and dates for display; layout
  and simple forms; small helpers. It gets the same full check, with a repro and a control for every Confirmed bug.
- **Mixed, or not sure: risky.** One refund calculation makes the whole partition risky. If that would send a large,
  mostly ordinary partition to `opus`, split the risky files into their own partition.
- Decide by what the code **does**, not by its folder name: a helper in `utils/` that rounds prices is risky.

- **`haiku` collects, it never judges.** It doesn't decide whether something is a bug, how severe it is, or that a
  partition is clean.
- **Do small things yourself.** A subagent costs more than it saves for a few commands, so use `haiku` only when the
  mapping is large. A hunt of one file or a small change needs no subagents at all.
- **If your own model is stronger than `opus`,** use your own for the `opus` rows.
- **The user's choice wins:** "use only Sonnet" or "keep it cheap" applies to every row. If a model isn't available, use
  your own.
- You can't change the model of the conversation itself. Consolidation and the report run on whatever the user chose.

## Optional booster for the few highest-risk partitions

For the handful ranked highest-risk (money/auth/concurrency cores), run a **second, independent reviewer
subagent** over the same slice with no memory of the first. A fresh pass catches misses — the same
reason two human reviewers beat one. Reserve it for the critical few; it isn't worth it everywhere.

## What raises quality here

- **Isolated, right-sized attention per partition** beats a single diluted pass — and the *sizing* is
  what keeps the isolation real (an oversized partition just relocates the decay).
- **Warm, incremental re-hunts** spend deep attention only on what changed, so repeat runs are both
  cheaper and sharper.
- **A map + graph + coverage ledger** turns a haphazard skim into systematic, resumable coverage with
  known blind spots.
- **Risk-ranked, budgeted depth** concentrates effort where bugs cluster and scales to large repos
  honestly.
- **A concrete subagent contract** (warm brief in, structured findings out, confirm-in-context) makes
  the parallel work consistent and the consolidation mechanical.
- **A graph-driven seam pass** catches the cross-module/contract bugs that per-file reading
  structurally misses.
- **Root-cause clustering + re-confirmation** keeps the report high-signal and trustworthy at scale.

## Resumability & token note

The map, graph, coverage ledger, and per-partition findings all live in `qa-bug-hunt/`, and the ledger
statuses (`pending → scanning → done`) make a paused hunt resumable to the partition. You never re-read
what's already summarized, and a warm re-hunt re-scans only the delta. This is also the token-efficient
shape — cheap signals first, warm subagent briefs, risk-budgeted depth, summaries not file contents —
so quality and efficiency align here rather than trading off. See `scope-and-tokens.md` and
`knowledge-base.md`.
