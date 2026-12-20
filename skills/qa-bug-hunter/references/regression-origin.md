# Which commit broke it

Knowing the commit turns "this is broken" into "this change broke it", which is often half the fix. It's a bonus on a
Confirmed bug, not a requirement.

## When to do it

Only when all of these hold; otherwise write *Broken since: not traced* and the reason:
- a git checkout with history (not a shallow clone);
- the repro runs in seconds, in one file, and reads its target from `QA_TARGET` (`repro-execution.md`);
- old versions run without installing anything;
- for a repo cloned from a URL, the user has agreed to running its code.

## How

Each old version is exported into a folder inside `qa-bug-hunt/`, so the user's checkout, branches, and stash are never
touched. Never run `git bisect`, `checkout`, or `stash` in the user's own repo. Set the first line, and replace the two
test commands if the project doesn't use pytest. The control test matters here: where it fails, that old version can't
be judged. The search halves the history each time, so 1,000 commits need about 10 checks.

```bash
R="/abs/path/repo"; H="/abs/path/qa-bug-hunt"; F="$H/repros/test_x.py"
OLD="$H/old-version"; LIST="$H/signals/commits.txt"; mkdir -p "$H/signals"
git -C "$R" rev-list --first-parent HEAD > "$LIST"
check() {   # checks the version on line $1 of the list; line 1 is the newest
  rm -rf "$OLD"; mkdir -p "$OLD"; git -C "$R" archive "$(sed -n "${1}p" "$LIST")" | tar xf - -C "$OLD"
  export QA_TARGET="$OLD" PYTHONDONTWRITEBYTECODE=1
  python3 -m pytest -q -p no:cacheprovider -k control "$F" >/dev/null 2>&1 || { echo UNKNOWN; return; }
  python3 -m pytest -q -p no:cacheprovider -k bug "$F" >/dev/null 2>&1
  case $? in 0) echo WORKS;; 1) echo BROKEN;; *) echo UNKNOWN;; esac
}
NEW=1; END=$(( $(wc -l < "$LIST") + 1 )); LAST=NONE; TIP="$(check 1)"
while [ "$TIP" = BROKEN ] && [ $((END - NEW)) -gt 1 ]; do
  MID=$(( (NEW + END) / 2 )); V="$(check $MID)"
  if [ "$V" = BROKEN ]; then NEW=$MID; else END=$MID; LAST=$V; fi
done
rm -rf "$OLD"
case "$TIP-$LAST" in
  WORKS-*) echo "BROKEN SINCE: uncommitted changes (the last commit works)";;
  BROKEN-WORKS) echo "BROKEN SINCE: $(git -C "$R" show -s --date=short --format='%h · %ad · %s' "$(sed -n "${NEW}p" "$LIST")")";;
  BROKEN-NONE) echo "BROKEN SINCE: always (the first commit already has it)";;
  *) echo "NOT TRACED: an older version couldn't be checked";;
esac
```

## In the report

- `Broken since: 3f2a91c · 2026-03-04 · Speed up refunds`. Never name the author: it's about the change.
- Read that commit's diff before you write the root cause. If it doesn't touch anything related, say so; the trace
  may have found a side effect.
- **Always** means it was never right. Don't call that a regression.
