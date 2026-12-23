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
  <a href="#what-you-get">What you get</a> ·
  <a href="#what-it-asks-you-first">What it asks</a> ·
  <a href="#testing-with-logins-apis-and-databases">Logins and APIs</a> ·
  <a href="#use-your-tickets">Tickets</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="#questions">Questions</a>
</p>

---

Ask an AI to review code and you often get a long list of maybes. QA Bug Hunter works like a careful QA
engineer instead: it works out what the code is *supposed* to do, looks where bugs usually hide, and
**writes a failing test for each bug it suspects**. If it can't prove a bug, it says so.

- **Proof, not guesses.** Every finding is marked **Confirmed** or **Suspected**, with the evidence.
- **Readable by anyone.** Each finding opens with an *In short* line that needs no coding knowledge.
- **Says why it's a bug.** Each finding names where the right behavior is written: your docs, a ticket, a test, or the
  code that depends on it. If nothing says, it asks your team instead of guessing.
- **Finds the cause.** When it can, it names the change that broke things and why your tests missed it.
- **Works with your stack.** It uses your project's own language and test tools.
- **Tests like a real user.** When a test can't show a UI bug, it opens a browser and marks the problem on a screenshot.
- **Honest about gaps.** Every report lists what was tested, what wasn't, and why.
- **Remembers.** The next hunt on the same project starts from what it learned and re-checks old bugs.
- **Reports, doesn't fix.** It's designed to leave your code alone, so you decide what changes.

## Quick start

**1. Install it from inside Claude Code.** Type `/plugin`, open **Discover**, search for **qa-bug-hunter**, and press Enter.
Or use one command:

```
/plugin install qa-bug-hunter@anthropic-plugin-directory
```

**2. Start a hunt:**

```
/qa-bug-hunter:hunt src/checkout       # one folder
/qa-bug-hunter:hunt recent changes     # what you (or your AI) just changed
/qa-bug-hunter:hunt whole codebase     # everything; slowest and uses the most tokens
/qa-bug-hunter:hunt src/auth for security problems     # adds the in-depth security check
/qa-bug-hunter:hunt verify fixes       # after you fix bugs: did it work?
```

Or just ask in your own words:

- *"Find bugs in the login page."*
- *"QA this pull request and prove anything you find."*
- *"Check this repo for security problems."*

It works only when you ask it to look for bugs. The rest of the time it stays out of the way.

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

## What you get

A report in a `qa-bug-hunt/` folder, with the failing tests saved beside it. The folder is created in the repo you're
in, or in the folder that holds your repos. If there isn't one, it goes in `Documents/qa-bug-hunt/`. Claude gives you the
full path at the end.

A finding looks like this (example, shortened):

> ### Opened items can be returned for too long
> - **In short:** customers can return an opened item for 14 days, but the shop's rule is 7.
> - **Status:** Confirmed
> - **Severity:** High. The shop pays for returns it shouldn't accept.
> - **Expected because:** ticket SHOP-142: "opened items: 7 days"
> - **Missed by tests:** the tests only cover unopened items
> - **Broken since:** 3f2a91c · 2026-03-04 · Speed up refunds
> - **Steps to reproduce, expected and actual result, evidence, likely cause, suggested fix…**

### Confirmed, Suspected, or a question

| Label | What it means | What to do |
|---|---|---|
| **Confirmed** | A test or a real run showed the bug | Fix it |
| **Suspected** | It looks wrong, but couldn't be proven yet. The report says why | Check it, or give the hunter what it's missing |
| **Question for the team** | Nothing says what the right behavior is | Decide, then tell the hunter or write it down |

When you start with `/qa-bug-hunter:hunt`, the hunter also tries to prove itself wrong before it reports a bug: is the rule
really written down, and could the behavior be on purpose? If it's still in doubt, you get a question instead of a bug.

A few security problems, such as a password saved in the code, are Confirmed just by finding them.

### What was tested, and what wasn't

Every report opens with a few short lines, so you know how far to trust it. You get them even when no bugs were found:

> - **Tested:** login form (browser), order totals (unit tests), orders API with a token (live)
> - **Not tested:** refunds (no test account), admin pages (no admin login)
> - **Tickets:** SHOP-142 (read)

### Check your fixes

After you or Claude fix the reported bugs, run:

```
/qa-bug-hunter:hunt verify fixes
```

It runs the saved tests again, reads the fix, and tries a nearby case or two, because a fix often covers only the example in
the report. For each bug you learn whether it's **fixed**, **partly fixed**, **still open**, or whether the fix caused a
**new problem**. It's much smaller than a new hunt, and it needs the `qa-bug-hunt/` folder from the earlier one.

### Pictures of the bug

- **Screens:** at least two screenshots for each bug: the problem, and what shows it's wrong, such as the step before or
  the same thing working elsewhere. Each has a thin red box and a short explanation underneath, so nothing covers the bug.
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

### When a bug needs a real browser

Most screen bugs are checked with an automatic test. A few need a browser that Claude can control. The hunter uses one if
you already have it connected. If not, the report says what it couldn't check.

> **It reports, it doesn't fix.** Even if you write *"find the bug and fix it"*, it's built to stop at the report
> and leave your code unchanged. Ask for the fix in a new message. This is an instruction Claude follows, not a
> technical lock. If you need a hard block on file edits, turn on the
> [read-only hook](https://github.com/MartinHar/qa-bug-hunter/blob/master/hooks/README.md).

## What it asks you first

Most hunts need no questions, or just one: what to check. It stops and asks before anything that could affect you:

| Before it… | Why it asks | If you say no |
|---|---|---|
| Runs code that isn't yours, such as a repo you downloaded | That code could do anything on your computer | It only reads the code, and findings stay *Suspected* |
| Changes data, or uses a shared server | Other people may depend on it | It skips that test |

**Checking code that isn't yours?** Say so, and it will ask before running anything:

> Find bugs in ./some-project. I downloaded it, it isn't mine.

If a login, token, or address is missing, it asks for everything in one message. You can also say "continue without",
and those parts are listed as not tested.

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
- A repo you downloaded from the internet doesn't get them unless you say so.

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

**Other ways to log in**
- **By hand:** Claude opens the login page and you log in. Use this for single sign-on, captchas, and one-time codes.
- **Several users:** add a pair such as `USER_A_…` and `USER_B_…` to the `.env` file, so it can check whether one user
  can open another user's data.

## Use your tickets

A ticket often says what the code *should* do. This is optional, and there are two ways:

- **Paste it.** Copy the ticket's description into your request. The hunter remembers it for later hunts on that project.
- **Use your tracker.** If you've already connected one to Claude Code, such as Jira, GitHub, or Linear, the hunter reads
  the tickets named in your request, branch, commits, and code.

It's told only to read: never to comment on, edit, or create tickets. The connection itself has your own permissions in
that tracker, so give it read access only where you can.

## What it looks for

- **Logic:** edge cases, wrong rules, money and rounding, dates and time zones
- **Data:** lost or duplicate records, things that go wrong when two happen at once
- **Who can see what:** one user opening or changing another user's data
- **Security, when you ask for it:** unsafe input, login and token mistakes, secrets in code
- **APIs:** answers that don't match the documentation, changes that break existing apps
- **Screens:** forms, loading and error states, keyboard use, readability, phone sizes, right-to-left text
- **Speed:** repeated database calls, work that grows too fast with more data
- **Releases:** risky database changes, feature flags, problems when old and new versions run together

It picks what fits your code, so a small hunt doesn't check everything on this list.

### The in-depth security check

Every hunt checks whether one user can see or change another user's data. The deeper check runs **only when you ask**:

> Check this repo for security problems.

1. The normal report is saved first.
2. A separate helper then looks for unsafe input, login and token mistakes, and secrets left in code. It proves what it
   finds with small, harmless tests on your own computer.
3. Its findings are added to the same report.

Claude has safeguards that sometimes stop security work, even on your own code. If that happens, the report you already
have stays, and it says that the security check was paused. When you don't ask for this check, the report lists it under
*Not tested*.

## Cost and speed

A hunt uses tokens like any other Claude Code work. What you ask it to check makes the biggest difference:

- **Start small.** `recent changes` or one folder is much cheaper than the whole codebase.
- **Whole-codebase hunts** of larger projects (over about 3,000 lines of code) split the work between helpers and pick a model for each job:

  | Job | Model |
  |---|---|
  | Listing files and sorting results | Haiku |
  | Scanning ordinary code | Sonnet |
  | Risky logic: money, logins, things that happen at the same time | Opus |

  *Risky* means that a mistake could make someone lose money or data, or see something they shouldn't. Everything else,
  such as lists, text, and layout, is *ordinary*. It gets the same full check. Mixed or unclear code counts as risky.

  It uses the latest version you have of each. The final report is written by the model you're using. To change this, just
  say so: *"use only Sonnet"* or *"keep it cheap"*.
- **The security check** starts one more helper, so it adds to the cost.
- **Repeat hunts** are usually lighter, because the hunter already knows the project.

## Where things are saved

The hunter's files are plain files on your computer that you can open, read, or delete.

| What | Where |
|---|---|
| **Reports**, one per run with the date and time in the name | `qa-bug-hunt/` in your root folder |
| The tests and pictures that prove each bug | `qa-bug-hunt/repros/` and `qa-bug-hunt/evidence/` |
| **Memory:** one file per project, with how it's built, its risky areas, and the bugs found so far | `~/.qa-bug-hunter/knowledge/` |
| Where your shared folders and `.env` file are (locations and names, never passwords) | `~/.qa-bug-hunter/knowledge/resources.md` |
| Tickets you pasted | `~/.qa-bug-hunter/knowledge/tickets/` |

The memory folder is hidden because its name starts with a dot. To open it:

- **Mac:** `open ~/.qa-bug-hunter/knowledge`
- **Windows (PowerShell):** `explorer "$HOME\.qa-bug-hunter\knowledge"`
- **Linux:** `xdg-open ~/.qa-bug-hunter/knowledge`

It's created on your first hunt. The next hunt reads it, looks mainly at what changed, and re-checks old bugs, so
keep `qa-bug-hunt/repros/`. To make it forget a project, delete that project's file.

**Sharing with a team:** set `QA_KNOWLEDGE_DIR` to a shared folder and everyone's hunts use the same memory. Keep `.env`
locations out of a shared folder, since each person has their own.

The `qa-bug-hunt/` folder hides itself from git, so it's never committed by accident. If your everyday test run picks up
the files in `qa-bug-hunt/repros/`, exclude that folder in your test settings.

## Privacy

The plugin has no server and collects nothing: no analytics, and nothing is sent to its author. What can leave your
computer:

- **Claude Code** processes your code and the conversation, as in any session.
- **Tests** talk to the apps you point them at.
- **A connected ticket tracker** gets the requests needed to read your tickets.

The hunter is told to keep passwords and tokens out of the conversation, reports, and notes. Saved browser logins are
stored in `qa-bug-hunt/.auth/` (or `~/.qa-bug-hunter/.auth/` when reports go to Documents): treat them like passwords.
Installing the plugin starts nothing in the background.

## Questions

**Do I need to know how to code?** No. You can start a hunt and read the *In short* lines without it. Your developers get
the technical details in the same report.

**It found nothing. Is my code perfect?** No. It means nothing was found in what was tested. Check the *Not tested* line.

**Can it check several services together?** Yes. Start Claude Code in the folder that holds them. If it needs a service it
can't see, it asks where that is.

**How do I update it?** It depends on how you installed it. [The install guide](https://github.com/MartinHar/qa-bug-hunter/blob/master/INSTALL.md#update)
has the two commands for each way.

**Does it work on Windows and Linux?** It's made for Mac, Linux, and Windows. On Windows, we recommend installing
[Git for Windows](https://git-scm.com/downloads/win). Without it, start hunts with `/qa-bug-hunter:hunt`, so that the hunter
uses its PowerShell commands. That part is new and hasn't been tried on many computers yet.

**Can I give it a link to a repo?** No. Download the repo first, then tell the hunter which folder it's in.

**How do I make it forget something?** Delete the project's file, or a ticket, in `~/.qa-bug-hunter/knowledge/`.

**How well is it tested?** It's checked with sample projects that contain known bugs, correct code that only looks wrong,
and a repo that tries to trick it. A hunt on this repository itself confirmed 18 issues, 10 of them reproduced with
failing scripts.

## More

- [Other ways to install, sharing with a team, and fixing problems](https://github.com/MartinHar/qa-bug-hunter/blob/master/INSTALL.md)
- [What changed in each version](CHANGELOG.md)
- [How it works inside, and how to change it](https://github.com/MartinHar/qa-bug-hunter/blob/master/CONTRIBUTING.md)

Questions, bugs, or a security concern: [open an issue](https://github.com/MartinHar/qa-bug-hunter/issues). Please don't
include credentials or private code.

QA Bug Hunter is an independent project. It isn't made, sponsored, or endorsed by Anthropic.

> Created by **Martin Harutyunyan**.
