# Install, share, and update

Most people need only the first section. To learn what the plugin does, see the [README](README.md).

## Install it for yourself

### 1. From inside Claude Code (recommended)

The plugin is in the plugin directory that's built into Claude Code, so there's nothing to add first:

1. Type `/plugin` and open the **Discover** tab.
2. Search for **qa-bug-hunter** and press Enter.
3. Choose to install it for yourself.

Or do the same with one command:

```
/plugin install qa-bug-hunter@anthropic-plugin-directory
```

### 2. From GitHub, for the newest version

Each new version is checked before it appears in the directory, so the directory can be behind. To get new versions as
soon as they're out:

```
/plugin marketplace add MartinHar/qa-bug-hunter
/plugin install qa-bug-hunter@qa-bug-hunter
```

**Use one way, not both,** or you'll have the plugin twice. To switch, [remove](#turn-it-off-or-remove-it) the one you have
first.

### Then try it

Start with one folder of your project:

```
/qa-bug-hunter:hunt src/checkout
```

If the command isn't found, run `/reload-plugins` or restart Claude Code.

**What you need:** Claude Code, and the tools your project already uses to run its tests. Pictures of API and
command-line bugs also need Python and a browser such as Chrome. Without them you still get the bug, with the saved text.

## Try it without installing

This loads the plugin for one session only:

```bash
git clone https://github.com/MartinHar/qa-bug-hunter
claude --plugin-dir ./qa-bug-hunter
```

## Share it with your team

**1. One person** runs this in the project's folder, and commits the changed `.claude/settings.json`:

```bash
claude plugin install qa-bug-hunter@anthropic-plugin-directory --scope project
```

**2. Everyone else** runs the same command once in their own copy of the project. The commit turns the plugin on for the
project, but it doesn't download it to other people's computers.

**Optional: share what the hunter learns.** Set `QA_KNOWLEDGE_DIR` to a folder you all can reach. Everyone then shares
project notes, known bugs, and pasted tickets, so check that everybody with access may read those. Keep the location of
each person's `.env` file out of it.

## Update

Use the commands for the way you installed it. The first one refreshes the list of versions, the second updates the
plugin.

**From inside Claude Code:**

```bash
claude plugin marketplace update anthropic-plugin-directory
claude plugin update qa-bug-hunter@anthropic-plugin-directory
```

**From GitHub:**

```bash
claude plugin marketplace update qa-bug-hunter
claude plugin update qa-bug-hunter@qa-bug-hunter
```

Add `--scope project` to the second command if you installed it for a project. Then run `/reload-plugins` or restart
Claude Code. Not sure which way you used? `claude plugin list` shows it, along with your version. See
[what changed](CHANGELOG.md) in each one.

## Turn it off or remove it

```bash
claude plugin disable qa-bug-hunter@anthropic-plugin-directory      # keep it, but turn it off
claude plugin uninstall qa-bug-hunter@anthropic-plugin-directory    # remove it
```

If you installed it from GitHub, write `qa-bug-hunter@qa-bug-hunter` instead.

Removing the plugin keeps your reports and notes. To delete those too, remove the `qa-bug-hunt/` folder in your project
and `~/.qa-bug-hunter/` in your home folder.

## Copying only the skill

You can copy the folder `skills/qa-bug-hunter` into `~/.claude/skills/` instead of installing the plugin. It works, but
you don't get the `/qa-bug-hunter:hunt` command or the helpers for large projects and security checks, and you have to update it by hand. Use
it only where plugins aren't allowed. Before copying a newer version, delete the old folder.

## Extra protection: block edits to your code

The hunter is told never to change your code. If you want Claude's file tools blocked from doing it as well, see the
[read-only hook](hooks/README.md). Use it only for sessions where you do nothing but hunt, since it blocks all other edits.

## Something isn't working?

| Problem | Try this |
|---|---|
| The command isn't found | `/reload-plugins`, or restart Claude Code |
| It fixed the code instead of hunting | Start with `/qa-bug-hunter:hunt`, or write "find bugs in…" |
| Windows: commands fail or ask for Bash | Install [Git for Windows](https://git-scm.com/downloads/win), or start with `/qa-bug-hunter:hunt` |
| It can't log in | Check the names in your `.env` file, and whether the token has expired |
| You have a link to a repo | Download the repo first, then give the hunter the folder. If the code isn't yours, say so |
| It says a folder is missing | Tell it where the folder is now; it remembers the new place |
| The report says in-depth security wasn't tested | That check runs only when you ask. Write "check this for security problems" |
| The security check was paused | Claude's safeguards stopped it. The rest of your report is still valid. See [the security check](README.md#the-in-depth-security-check) |
| A feature in the README is missing | You may have an older version: [update](#update), or install from GitHub |
| It says it needs a browser tool | A few screen bugs can only be checked with one. The hunter uses a browser tool if Claude Code already has it connected |

Still stuck? [Open an issue](https://github.com/MartinHar/qa-bug-hunter/issues). Please don't include credentials or
private code.
