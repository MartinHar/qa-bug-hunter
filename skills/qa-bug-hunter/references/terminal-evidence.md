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

Save this as `qa-bug-hunt/repros/make_image.py` and run it once per image. It needs only Python and an
installed Chrome, Edge, or Chromium:

```python
"""python3 make_image.py OUTPUT.txt "Title" FIRST-LAST "What is wrong"   -> OUTPUT.png beside the text"""
import html, pathlib, shutil, subprocess, sys, tempfile

src, title, span, note = pathlib.Path(sys.argv[1]).resolve(), sys.argv[2], sys.argv[3], sys.argv[4]
first, last = (int(n) for n in span.split("-"))          # lines to outline, counted from 1
lines = src.read_text(encoding="utf-8", errors="replace").splitlines()
esc = lambda part: html.escape("\n".join(part)) or " "
page = f"""<meta charset="utf-8"><style>
body{{margin:0;background:#fff;font:16px/1.4 Arial}} h1{{margin:0;padding:12px 18px;background:#b00000;color:#fff;font-size:18px}}
.out{{background:#1e1e1e;color:#ddd;padding:18px 24px}} pre{{margin:0;font:15px/24px Menlo,Consolas,monospace;white-space:pre-wrap;word-break:break-all}}
.bad{{position:relative;margin:10px 40px 10px -8px;padding:4px 5px;border:3px solid #f22;border-radius:5px}}
b{{display:inline-block;width:26px;height:26px;border-radius:50%;background:#e00;color:#fff;font:bold 15px/26px Arial;text-align:center}}
.bad b{{position:absolute;right:-40px;top:0}} p{{margin:0;padding:14px 18px 6px}} small{{display:block;padding:0 18px 14px;color:#666}}
</style><h1>{html.escape(title)}</h1><div class="out"><pre>{esc(lines[:first-1])}</pre>
<pre class="bad">{esc(lines[first-1:last])}<b>1</b></pre><pre>{esc(lines[last:])}</pre></div>
<p><b>1</b> {html.escape(note)}</p><small>Image made from {html.escape(src.name)}</small>"""

apps = ["/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
        "/Applications/Chromium.app/Contents/MacOS/Chromium",
        r"C:\Program Files\Google\Chrome\Application\chrome.exe",
        r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"]
names = ["google-chrome", "google-chrome-stable", "chromium", "chromium-browser", "microsoft-edge"]
browser = next((a for a in apps if pathlib.Path(a).exists()), None) or next(filter(None, map(shutil.which, names)), None)
if not browser:
    sys.exit("No browser found: keep the text file as evidence and say so in the report.")
rows = sum(1 + len(line) // 88 for line in lines)
with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
    web = pathlib.Path(tmp, "page.html"); web.write_text(page, encoding="utf-8")
    subprocess.run([browser, "--headless", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={tmp}/profile",
                    f"--window-size=900,{rows * 24 + 260}", f"--screenshot={src.with_suffix('.png')}", web.as_uri()],
                   check=True, capture_output=True, timeout=60)
print(src.with_suffix(".png"))
```

If Playwright is already set up, you can use it instead. If no browser is found, don't install one just for
this: keep the text file and say in the report that no image was made. Open every image and check that the
outline is on the right lines and nothing secret is visible. The rules in `ui-verification.md` → *Marked
screenshots* apply here too.
