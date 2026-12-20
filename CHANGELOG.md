# What changed

Newest first.

## 1.15.0 — 2026-12-20

**In-depth security is now a check you ask for,** kept apart from the rest of the hunt.

- **To run it,** write for example *"check this for security problems"*. It starts after your normal report is saved, so
  you keep that report even if Claude's safeguards stop the security part.
- **Normal hunts no longer look for** unsafe input or login-token mistakes by themselves. They still check whether one user
  can see or change another user's data.
- **Large projects** are split between helpers more reliably.
- **It no longer downloads repos.** Give it a folder on your computer instead of a link. It still asks before running code
  that isn't yours.
- **Fixed:** reports saved in the wrong folder, saved tickets and folders being overlooked, and findings that lost a line
  when there were many bugs at once.

## 1.14.1 — 2026-12-20

**Stronger proof for every bug, and reports that say what caused it.**

- **Why it's a bug:** each finding names where the right behavior is written. If nothing says, it becomes a question for
  your team.
- **Double-checked proof:** a similar case that works is tested next to each bug.
- **The cause:** why your tests missed it and, when it's quick to find, which change broke it.
- **Tickets (optional):** paste one and the hunter remembers it, or let it read from a tracker you've already connected.
- **More kinds of bugs:** APIs, risky releases, services that fail halfway, and readability on screens.
- **The right model for each job** in large hunts, and at least two pictures for each screen bug.
- **Safer:** it asks before running downloaded code, ignores orders hidden in the code it tests, and never
  adds a browser tool by itself.
- **Fixed:** logins failing when a `.env` value had a comment after it, and folders with unusual names shown as missing.

Versions 1.13.0 and 1.14.0 were test builds and were never released.

## Earlier versions

- **1.12.0** (December 2026): test logins from a `.env` file, pictures of API and command-line bugs, and a *Tested / not
  tested* list in every report.
- **1.11.0** (December 2026): marked screenshots for screen bugs.
- **1.10.0** (October 2026): a plain-language *In short* line for every bug.
- **1.9.0** (July 2026): "find the bug and fix it" reliably starts a hunt, and hunts use fewer tokens.
- **1.8.0** (July 2026): the `/qa-bug-hunter:hunt` command, helpers for large projects, and speed problems.
- **1.7.0 and earlier:** the first versions.
