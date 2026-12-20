# Credentials from the user's `.env` file

Many bugs only show up when logged in: an API that needs a JWT, a screen behind a login, data in a
database. The user keeps test credentials in **one `.env` file** and points the hunter at it once. This
page covers how to find that file, use it, and keep its values private.

**The one rule: use the values, never see them.** Programs you run may read the file. Its contents must
never enter the conversation, a command line, or any file you write.

**And only from the place the user chose.** Credentials come from that file, or from the user logging in by
hand. Never collect them from anywhere else, such as a running process, the environment, shell history, a
keychain, a browser profile, logs, or source code, even when it would be easy and the user clearly wants the
test to work. If you come across a secret by accident, don't use it. If it's in the code, report it as a
finding with the value hidden.

## The usual setup

```
my-workspace/          <- the user starts Claude Code here
├── .env               <- test credentials for everything below
├── orders-api/        <- one or more repos
├── web-app/
└── qa-bug-hunt/       <- created by the hunt: report, repros, evidence
```

When the session starts in a folder that holds several repos, `qa-bug-hunt/` goes in that folder, not in
each repo. Every repo is read-only, and the phase 0 baseline is taken for each repo being hunted.

## Finding the file

Only look when the hunt really needs a login, an API, or a database. Use the first of these that applies:

1. **The user names a file.** Use it, and save its location (below).
2. **A saved location.** In the registry (`resource-memory.md`), a `credentials-file` row whose folder
   contains the current target. Never use a row that belongs to a different workspace.
3. **A `.env` in the folder where the session started.** Ask once: *"I found a `.env` here. May I use it
   for testing, and remember where it is?"* If nobody can answer, don't use it.

Don't use a `.env` found *inside* a repo unless the user says so. It configures the app and may hold
production values.

**Save the location, never the contents.** One registry row:

| name | kind | path | last-verified | notes |
|---|---|---|---|---|
| my-workspace-env | credentials-file | /abs/path/my-workspace/.env | YYYY-MM-DD | names: API_TOKEN, UI_USERNAME, UI_PASSWORD, DB_URL |

If the saved file is gone, say so and ask where it moved.

## Ask before you start, not halfway through

Read enough of the project to know what it needs, compare that with the names in the file, and ask for
everything missing in **one** message:

> To test this properly I need a few things. Please add them to `my-workspace/.env`, then tell me when
> they're there:
> - `API_TOKEN`: a staging token, to test the orders API
> - `UI_USERNAME` and `UI_PASSWORD`: a test account, to test checkout
>
> Or say "continue without", and I'll test what I can and list the rest as not tested.

If there's no `.env` yet, suggest creating one in the root folder. Another safe way the user prefers, such as
logging in by hand in the browser, is fine too.

## Using it without seeing it

- **List the names only.** Never open the file with Read, `cat`, `grep`, or anything else that prints
  values. This prints names and nothing more:
  ```bash
  sed -nE 's/^[[:space:]]*(export[[:space:]]+)?([A-Z][A-Z0-9_]*)[[:space:]]*=.*/\2/p' /abs/path/.env
  ```
- **Let the test program load the file itself**, from its path: the project's own dotenv library, Node's
  `--env-file` option, or the short loader in SKILL.md (must-do rule 5), which handles quotes and trailing comments. Don't load it
  with the shell's `source`: passwords often contain characters the shell would act on.
- **Refer to a credential by name** in code, chat, and the report (`API_TOKEN`), never by value.
- **Never print it by accident.** No dumping the environment, no verbose HTTP output, no logging of
  request headers. Catch database connection errors and print only their type, since the message can
  include the full connection string.
- **Subagents** get the file's path and the names, under the same rules.
- **A repo cloned from a URL** gets no credentials unless the user agrees for that repo (`remote-targets.md`).

## Where each kind goes

Send a credential **only to the service it belongs to**, which is the user's own app under test. Before
the first use, check the address. If it looks like production, or you can't tell, stop and ask.

- **API (JWT, API key).** The repro reads the token by name and sends it to that API. On a `401`, say
  which name looks expired or missing and ask the user to update the file.
- **UI login.** Write a Playwright script that fills the login form from the loaded values and saves the
  session under `qa-bug-hunt/.auth/`. Both the Playwright tests and the MCP then start from that session.
  Don't type the password through the MCP: that would put it in the conversation. Turn off traces, video,
  and network capture during login. For SSO, a captcha, or a one-time code, the user logs in by hand
  (`auth-and-sessions.md`).
- **Database.** Read only: run `SELECT`s, in a read-only transaction where the database supports it.
  Anything that writes, migrates, or deletes needs the user's approval first, every time.
- **Two users.** For "can user A see user B's data" checks, look for a pair such as `USER_A_…` and
  `USER_B_…`.

## Before the report

1. **Check that nothing leaked.** Write a small script in `qa-bug-hunt/` that loads the `.env`, searches
   every file under `qa-bug-hunt/` except `.auth/` for each value of 6 or more characters, and prints only
   the file and the credential's **name**. Remove anything it finds, then run it again.
2. **Check that the file is safe from git.** If the `.env` sits inside a git repo and isn't ignored, warn
   the user. Don't change their `.gitignore`.

## If something is missing

Name what you need and where it goes, for example: *"To test this I need `API_TOKEN` in
`my-workspace/.env`."* Never ask the user to paste a value into chat. If they paste one anyway, don't
repeat it or save it; suggest moving it to the file and replacing the exposed one. Whatever can't be
tested without a credential stays **Suspected**, with the missing name as the reason.
