# Images of API, command-line, and terminal evidence

A reader should be able to see an API or command-line bug at a glance, just like a UI bug. For every
**Confirmed** finding proven through an API call, a command, a database query, or a test run, save two files
in `qa-bug-hunt/evidence/`:

1. `<bug-id>-<n>-<what>.txt`: the real output, saved by the program that produced it. **This is the proof.**
2. `<bug-id>-<n>-<what>.png`: an image made from that text, with the problem marked. This is for reading.

## What to show

- **API:** the method and path, the request body if it matters, the status, and the part of the response that
  proves the bug. For a "can user A see user B's data" bug, show both calls and name the test user on each.
- **Command or test run:** the command, then the failing lines.
- **Database:** the query and only the rows that matter.

Keep it to about 30 lines. Where you cut something, write `… 40 lines removed …`.

## Rules

- **Never type or edit the output.** Build the image from the saved text by program. Only three changes are
  allowed: cutting lines, hiding secrets, and adding marks. A made-up or "cleaned up" image is false
  evidence.
- **Hide secrets before saving either file.** Have the repro replace tokens, cookies, passwords, and
  `Authorization` values with `***` as it writes the text file. You can't search an image for a leak later.
  Hide personal data that isn't needed to show the bug.
- **Say what it is.** Put this line under the output: `Image made from <file>.txt`.
- **Never capture the user's real screen or terminal window.** It can show private things.

## Making the image

Write a small script in `qa-bug-hunt/repros/` that reads the text file, escapes it for HTML, and builds a
page: a title bar naming the bug, the output in a monospace block, a thin red outline and a numbered badge on
the lines that prove the bug, and a legend below (`Got 5 orders. limit=0 should return none.`). The rules in
`ui-verification.md` → *Marked screenshots* apply here too.

Turn the page into a PNG with the first of these that's available:

1. Playwright, if it's already set up for this project or in `qa-bug-hunt/`.
2. An installed Chrome, Edge, or Chromium, run with `--headless --screenshot=<file>.png
   --window-size=<width>,<height>` and a temporary `--user-data-dir`.

If neither is there, don't install anything just for this. Keep the text file as the evidence and say in the
report that no image was made. Open every image and check it before you use it.
