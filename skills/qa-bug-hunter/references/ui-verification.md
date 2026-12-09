# Driving the browser to reproduce a UI bug

The browser is a **fallback**, used only after concluding no unit/component test can observe the defect
(see SKILL.md phases 3–4). When you do need it, prefer the cheaper tool first.

## CLI first (default)

Write a Playwright **CLI** test as the repro: `@playwright/test`, run headless with
`npx playwright test`, file kept in `qa-bug-hunt/repros/` (e.g. `qa-bug-hunt/repros/<slug>.spec.ts`).
This is deterministic, reusable, cheap, and doubles as a regression test.

- Detect whether the project already has `@playwright/test` (check `package.json` / `node_modules`). If
  not, tell the user the one-liner: `npm i -D @playwright/test && npx playwright install chromium`.
- Authenticate via the **same storage-state file** the MCP would use (`qa-bug-hunt/.auth/state.json`,
  see `auth-and-sessions.md`) — `test.use({ storageState: '...' })`. CLI and MCP share it.
- Drive the exact precondition and steps from your hypothesis; assert on the broken state; on failure,
  capture a **marked** screenshot to `qa-bug-hunt/evidence/` (see *Marked screenshots*).

## MCP only when the CLI isn't enough

Escalate to the Playwright MCP for what the CLI can't do blind: a login you can't script, live DOM
exploration, or watching an unknown failure to form the repro. **You decide this and act on it — don't
ask the user whether to use the MCP.** The MCP is **off by default**, so it usually isn't connected the
first time you need it. When that happens, **provision it yourself**:

```bash
claude mcp add playwright -- npx @playwright/mcp@latest --caps=storage
```

Then tell the user you've added the browser and that it connects after a reload (`/reload-plugins` or
restart), and continue once it's live. This is a **one-time setup per machine** — after the first time
the MCP stays connected, and later hunts escalate to it automatically with no setup and no questions.
(For a team, add the equivalent to the project's `.mcp.json` with `-s project`.) When you've reproduced
it interactively, codify it back into a CLI test where feasible. Either way evidence goes under
**`qa-bug-hunt/evidence/`**.

## Flow

1. **Authenticate** if the screen requires it — see `auth-and-sessions.md`. Use a local/staging URL.
2. **Navigate** to the screen, and set up the exact precondition (the data, the query params, the
   prior steps) that the bug needs. A bug that needs an empty list, a specific record, or a slow
   response only shows up once that condition is real.
3. **Reproduce** by performing the precise steps from your hypothesis — click, type, submit, wait.
4. **Observe** with the accessibility snapshot plus the console and network logs. The snapshot is the
   most reliable thing to assert against (roles, names, visible text); console errors and failed
   network requests are often the smoking gun.
5. **Capture a marked screenshot at the moment of failure:** a red box and a short red note on the
   element that proves the bug, explanations in a legend under the image (see *Marked screenshots* below). Save it under
   `qa-bug-hunt/evidence/` (e.g. `qa-bug-hunt/evidence/<bug-id>-1-<what>.png`) and reference that
   path in the report.
6. **Close the browser** when done. (In isolated mode, closing discards that session's state — that's
   expected; reload the storage-state file next time.)

## Make the repro deterministic

Flaky evidence is weak evidence. To keep reproductions stable:
- Pin a fixed viewport size so layout bugs are reproducible.
- Wait on **state** (an element/text/condition appearing) rather than fixed timeouts.
- If animations cause flicker, disable them via an `--init-script` that injects
  `* { transition: none !important; animation: none !important; }`.
- Force the specific condition (throttle the network, point at a seeded record) instead of hoping it
  recurs.

## Marked screenshots (the default for every UI finding)

A plain screenshot makes the reader hunt for the bug. A **marked** one shows it, and a badly marked
one hides it. The reader must understand what is wrong **from the picture alone**, so the marks must
point at the bug without covering any of it.

**The layout: marks on the page, words under the picture.**
- On the page there are only two things: a **thin red outline drawn just outside** the element (no
  fill, so the element's text, value and colour stay fully visible), and a **small numbered badge**
  (①, ②, …) beside it.
- **No sentence is ever drawn on the app.** Every explanation goes in a **legend strip under the
  screenshot**, one numbered line per badge, plus a title bar above it naming the bug. A note drawn on
  the page always ends up over a label, a value or the next card, and that is exactly the part the
  reader needs.
- The badge goes on **empty space** next to the box. Pick its spot by checking what is under the
  candidate points (`document.elementsFromPoint`): text, a control, an image, another mark or the
  element itself counts as occupied, and semi-transparent layers such as a dialog's backdrop are
  looked through. Never put it on the element or on the element's label.

Use the helper `scripts/qa-mark.mjs` (copy it next to the repro). It does all of the above.
`m.mark(locator, note)` scrolls the element into view and draws the outline and badge.
`m.snap(path, title)` takes the screenshot, adds the title and legend, clears the marks, and returns
`warn`, which lists any badge on content, any box not fully in view, and any box that overlaps
another. **`warn` must be empty.** If it isn't, re-place or re-scroll, then shoot again. The marks are
`position: fixed` overlays with `pointer-events: none`, so they never change the layout or catch
clicks.

**Be accurate.**
- **Box the proof itself, tightly.** Box the select that shows `8pt`, not the whole card; box the
  button labelled `Next`, not the footer. Box a larger area only when it is the evidence: for
  *something is missing*, box the place it should be (e.g. the footer row where a checkbox belongs)
  and say what is absent.
- **Each legend line names the values the reader can check:** what is shown, and what it should be
  and where that comes from. `Subtitle starts at 8 pt. The company design says 28 pt.` is good.
  `wrong size` is not.
- **One shot per claim.** For a comparison bug, take one shot of the source of truth (the settings
  page with the right values boxed) and one of the wrong screen. In a multi-screen flow, take one shot
  per screen where something is wrong or missing.
- **Keep it to 4 badges or fewer per shot**, and keep boxes from overlapping. If you need more, split
  the shot.
- **Name the files so they sort and explain themselves:** `<bug-id>-<n>-<what>.png` under
  `qa-bug-hunt/evidence/`.

**Look at every marked image before you use it.** Open each file and check:
1. Nothing the bug depends on is covered: every boxed value is still readable, and no badge sits on
   a label.
2. Each box is on the right element. A selector can match a sibling card.
3. No mark is left over from an earlier step.
4. The screen really shows the bug's condition: the right record, template or account. A loose
   selector can pick the wrong record, and that can make a real bug look fixed, or a fixed one look
   broken.
5. A reader who has not seen the repro would understand the bug from the title and legend alone.

If the marked shot disagrees with your repro, stop and re-run the repro before reporting. Don't
re-take the shot until it agrees. A marked screenshot is evidence only once you have looked at it.

## Evidence to collect for the report

- The **marked** screenshot(s) at the failure point (paths); see *Marked screenshots* above.
- The exact reproduction steps (so anyone can repeat them).
- Any console errors and failed/`4xx`/`5xx` network requests observed.
- **Redact secrets from saved evidence.** Before saving network captures/HARs/logs, strip
  `Authorization` headers, cookies, and token values (replace with `***`). A pasted token must never
  land in `qa-bug-hunt/evidence/` or the report.
- The URL/state and which identity was used (relevant for authz bugs).

## Scope reminder

Reproduce against local or staging only, unless the user explicitly authorizes production. Driving a
real browser performs real actions — treat anything that writes or deletes as something to confirm
with the user first.
