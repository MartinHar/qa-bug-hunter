# What changed

Newest first.

## 1.16.0 — 2026-12-21

**A quick way to check your fixes.**

- **Check your fixes:** `/qa-bug-hunter:hunt verify fixes` runs the saved tests again and tries nearby cases, so a fix that
  only covers part of the problem is caught.
- **One more check before reporting:** it tries to prove each bug wrong, in hunts started with `/qa-bug-hunter:hunt`. If the rule isn't
  really written down, you get a question instead of a false alarm.
- **Windows without Git:** hunts started with `/qa-bug-hunter:hunt` now have PowerShell commands to use.
- **Money and stock** rules are checked with many different inputs, such as *refunds never add up to more than was paid*.
- **Fixed:** wrong characters in pictures of saved output on Windows.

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

## Earlier versions

- **1.14.1** (December 2026): says why each thing is a bug and what caused it, reads tickets, and asks before running code
  that isn't yours. Versions 1.13.0 and 1.14.0 were test builds and were never released.
- **1.12.0** (December 2026): test logins from a `.env` file, pictures of API and command-line bugs, and a *Tested / not
  tested* list in every report.
- **1.11.0** (December 2026): marked screenshots for screen bugs.
- **1.10.0** (October 2026): a plain-language *In short* line for every bug.
- **1.9.0** (July 2026): "find the bug and fix it" reliably starts a hunt, and hunts use fewer tokens.
- **1.8.0** (July 2026): the `/qa-bug-hunter:hunt` command, helpers for large projects, and speed problems.
- **1.7.0 and earlier:** the first versions.
