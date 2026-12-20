# Driving the browser to reproduce a UI bug

The browser is a **fallback**, used only after concluding no unit/component test can observe the defect
(see SKILL.md phases 3–4). When you do need it, prefer the cheaper tool first.

## CLI first (default)

Write a Playwright **CLI** test as the repro: `@playwright/test`, run headless with
the Playwright `test` command, file kept in `qa-bug-hunt/repros/` (e.g. `qa-bug-hunt/repros/<slug>.spec.ts`).
This is deterministic, reusable, cheap, and doubles as a regression test.

- Detect whether the project already has `@playwright/test` (check `package.json` / `node_modules`). If
  not, keep it out of their project: set it up inside `qa-bug-hunt/`, following the official guide
  (https://playwright.dev/docs/intro). Installing it at the project root would edit their manifest and lockfile.
- Authenticate via the **same storage-state file** the MCP would use (`qa-bug-hunt/.auth/state.json`,
  see `auth-and-sessions.md`) — `test.use({ storageState: '...' })`. CLI and MCP share it.
- Drive the exact precondition and steps from your hypothesis; assert on the broken state; on failure,
  capture a **marked** screenshot to `qa-bug-hunt/evidence/` (see *Marked screenshots*).

## MCP only when the CLI isn't enough

Escalate to the Playwright MCP for what the CLI can't do blind: a login you can't script, live DOM
exploration, or watching an unknown failure to form the repro. If it's connected, use it without asking. It is
**off by default**, so it usually isn't connected the first time you need it. When that happens, **ask the
user once before adding it** (wording in SKILL.md phase 4), because it changes their setup for every project.
If they say no, or nobody can answer, don't add it: the finding stays Suspected. On a yes, follow
its official instructions (https://github.com/microsoft/playwright-mcp). Two settings matter:

- add it at **user scope** — the default scope covers only the current project, so setup would repeat in
  every repo;
- turn on the **storage** capability, which saving a login session needs.

Then tell the user you've added the browser and that it connects after a reload (`/reload-plugins` or
restart), and continue once it's live. This is a **one-time setup per machine** — after the first time
the MCP stays connected, and later hunts use it with no setup and no questions.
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
5. **Capture a marked screenshot at the moment of failure:** a red outline and a numbered badge on the
   element that proves the bug, and the explanation in a legend under the image (see *Marked
   screenshots* below). Save it under
   `qa-bug-hunt/evidence/` (e.g. `qa-bug-hunt/evidence/<bug-id>-1-<what>.png`) and reference that
   path in the report.
6. **Close the browser** when done. (In isolated mode, closing discards that session's state — that's
   expected; reload the storage-state file next time.)

## Act as a real end user

Test the way a person uses the app, not the way a script can.

- **Get there like a user.** Start from a page a user would start from and use the menus, links, and
  buttons. Opening a URL directly is fine when a user could have it as a link or bookmark.
- **Use what's visible.** Find things by their label, text, or role. Click, type, and press keys. Don't
  force clicks on hidden or disabled elements, call the page's functions, or edit its state to trigger the
  bug: a bug only a script can reach isn't a user's bug.
- **Do what real people do.** Along with the normal path, try what fits the screen: double-click submit, go
  back, refresh halfway, leave a field empty, paste text with spaces, use only the keyboard, use a phone
  size, open a second tab.
- **Judge what a user would notice.** Is the message clear? Did it say it saved, and is it still there after
  a refresh? Can they tell what to do next?
- **Shortcuts are fine for setup only**, such as creating test data through the API or loading a saved
  login. Say so in the report, and still do the steps that show the bug by hand.

Write the steps in the report as user actions ("Click **Save**"), not selectors.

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

**The recipe.** Write a small helper for this in `qa-bug-hunt/repros/` the first time a run needs it, and
reuse it for the rest of the run. In order:

1. **Get everything in view first.** Scroll so that every element for this shot is visible, then don't
   scroll again. If they don't all fit, take separate shots.
2. **Measure and draw all marks together, right before the shot.** Use each element's
   `getBoundingClientRect()` and `position: fixed` overlays with `pointer-events: none`, so the layout
   doesn't change. Marks drawn before a later scroll end up around empty space.
3. **Keep the marks above pop-ups.** A native modal `<dialog>` covers everything else whatever its
   `z-index`. Make the overlay container a manual popover (`popover="manual"`, then `showPopover()`) after
   the dialog opens, so it lands on top.
4. **Take the screenshot, then remove the marks.**
5. **Compose the final image on a separate blank page** in its own browser context: title bar, the
   screenshot, then the legend. Escape the note text. Take the width from the screenshot itself, since
   the page may have no fixed viewport size.
6. **Check it, and redo the shot if any of these is true:** an element isn't fully in view, a mark is no
   longer on its element, a badge sits on content, or two boxes overlap.

**Be accurate.**
- **Box the proof itself, tightly.** Box the select that shows `8pt`, not the whole card; box the
  button labelled `Next`, not the footer. Box a larger area only when it is the evidence: for
  *something is missing*, box the place it should be (e.g. the footer row where a checkbox belongs)
  and say what is absent.
- **Each legend line names the values the reader can check:** what is shown, and what it should be
  and where that comes from. `Subtitle starts at 8 pt. The company design says 28 pt.` is good.
  `wrong size` is not.
- **Tell the story in pictures: at least two images per UI finding.** Someone should understand the bug without reading
  the steps. Take the ones that fit:
  1. **The bug**, marked. Always.
  2. **What makes it wrong**, marked. Always: the screen just before the action, the same control working correctly
     elsewhere, or the page that holds the right value.
  3. **Each screen on the way**, for a bug that takes several steps.
  4. **The other condition**, when it depends on one: phone and desktop, light and dark, user A and user B, before and
     after a refresh.

  Don't pad: an image that shows nothing new is left out. If only one is possible, say why in the report.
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
