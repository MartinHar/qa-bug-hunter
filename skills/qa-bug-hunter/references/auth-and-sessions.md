# Authentication & sessions for browser verification

This answers "how does the browser get past login?" when verifying UI bugs, with Playwright
tests or with a browser tool the user has connected (`ui-verification.md`).

## The principle (also the cleanest engineering choice)

Claude never sees or types passwords and never creates accounts. The human authenticates once, or a test
script logs in with values from the user's `.env` file (`credentials.md`). Credentials never appear in the repo, in a test, or in the
chat. This isn't only a safety rule — it's also the most robust pattern, because it decouples "being
logged in" from "knowing the password," exactly like a `storageState` fixture in a normal Playwright
suite. Always verify against a **local or staging** environment; a logged-in browser can mutate data.

If the user keeps a `.env` file with a test login, use that first: `credentials.md` explains how a script
logs in and saves the session as a storage-state file (Option B). Otherwise there are three ways to get an
authenticated browser, in rough order of how often you'll want them.

## Option A — The connected browser tool keeps the login

If the user has a browser tool connected, it usually keeps its own profile, so a login lasts between hunts.

1. Open the app's login page with it.
2. **The human logs in by hand** in that browser window.
3. Later hunts in the same project normally start logged in. If not, ask them to log in again.

Use this when: you're hunting interactively on the user's machine.

## Option B — Storage state file (best for repeatable / CI / shareable runs)

Capture the authenticated state (cookies + localStorage) to a JSON file once, then load it into a
fresh isolated browser on every run. Repeatable, no persistent profile, and the same artifact works
in a standalone `playwright test` suite.

To produce the file, use the Playwright CLI. Its `open` command opens a real browser, the human logs in by hand, and
closing the browser writes the state file. Create `qa-bug-hunt/.auth/` first, then run this wherever Playwright is
installed:

```bash
playwright open --save-storage=qa-bug-hunt/.auth/state.json http://localhost:3000
```

Load it in the repro with `test.use({ storageState })`. **Reuse the file on later hunts:** check whether it still works
before asking the user to log in again, and make a new one only when it has expired.

The state file lives in `qa-bug-hunt/`, which is already gitignored — but never copy it elsewhere, since it's a live
session.

Use this when: you want deterministic, repeatable verification, or to reuse the session in a real
test suite or CI.

## Option C — Token / header auth (APIs and token-based SPAs)

For backend/API bugs, "auth" usually means a bearer token or API key, with no browser involved. The token
lives in the user's `.env` file and the repro loads it by name. Never ask the user to paste it into chat:

> To reproduce this against staging I need a token for the orders API. Please add it to your `.env` file
> as `ORDERS_TOKEN` (a short-lived staging token is ideal) and tell me where that file is.

For SPAs that keep a token in `localStorage`/`sessionStorage`, have a Playwright script put it there from
the loaded value and save the session. The rules for using, protecting, and scrubbing values are in
`credentials.md`.

Use this when: testing APIs directly, or a token-based client where a full interactive login is
overkill.

## Authorization testing needs more than one session

To find authorization bugs (IDOR, missing role checks, privilege escalation) you need to act **as one
user against another user's data**, or as a non-admin against admin-only actions. Capture a separate
storage-state file per identity (`qa-bug-hunt/.auth/userA.json`, `.../userB.json`, `.../admin.json`)
and load the relevant one to reproduce. "User A can load User B's record by changing the id in the
URL" is a classic confirmed-with-evidence authz bug.

## Quick decision guide

- Hunting interactively, one project, don't mind logging in once → **Option A**.
- Want it repeatable / want to reuse the session in CI or a test suite → **Option B**.
- Pure API testing, or token-in-localStorage SPA → **Option C**.
- Testing who-can-access-what → **Option B with multiple identity files**.
