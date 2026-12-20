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

Everything happens in a separate clone inside `qa-bug-hunt/`, so the user's checkout, branches, and stash are never
touched. Never run `git bisect`, `checkout`, or `stash` in the user's own repo. Set the first line, and replace the two
test commands if the project doesn't use pytest. The control test matters here: where it fails, that old version
can't be judged, and is skipped.

```bash
R="/abs/path/repo"; H="/abs/path/qa-bug-hunt"; export F="$H/repros/test_x.py" C="$H/bisect-clone"
rm -rf "$C"; git clone -q --shared "$R" "$C" && cat > "$H/repros/bisect-check.sh" <<'SH'
#!/bin/sh
# 0 = works here, 1 = bug is here, 125 = can't tell
cd "$C" || exit 125; export QA_TARGET="$C" PYTHONDONTWRITEBYTECODE=1
python3 -m pytest -q -p no:cacheprovider -k control "$F" >/dev/null 2>&1 || exit 125
python3 -m pytest -q -p no:cacheprovider -k bug "$F" >/dev/null 2>&1; case $? in 0) exit 0;; 1) exit 1;; *) exit 125;; esac
SH
TIP="$(git -C "$C" rev-parse HEAD)"; GOOD=""; N=1
sh "$H/repros/bisect-check.sh"; AT_TIP=$?
if [ $AT_TIP = 0 ]; then echo "BROKEN SINCE: uncommitted changes (the last commit works)"
elif [ $AT_TIP = 125 ]; then echo "NOT TRACED: the control fails on the last commit"
else
  while [ $N -le 1024 ] && git -C "$C" rev-parse -q --verify "$TIP~$N" >/dev/null; do
    git -C "$C" checkout -q "$TIP~$N"; sh "$H/repros/bisect-check.sh" && { GOOD="$TIP~$N"; break; }; N=$((N * 2)); done
  if [ -z "$GOOD" ]; then   # the doubling can step over the oldest commit
    OLD="$(git -C "$C" rev-list --first-parent "$TIP" | tail -1)"; git -C "$C" checkout -q "$OLD"
    sh "$H/repros/bisect-check.sh" && GOOD="$OLD"; fi
  if [ -z "$GOOD" ]; then echo "BROKEN SINCE: no working version found (probably since this code was added)"
  else git -C "$C" bisect start --first-parent "$TIP" "$GOOD" > "$H/signals/bisect.txt" 2>&1
    git -C "$C" bisect run sh "$H/repros/bisect-check.sh" >> "$H/signals/bisect.txt" 2>&1
    if grep -q "is the first bad commit" "$H/signals/bisect.txt"; then
      echo "BROKEN SINCE: $(git -C "$C" show -s --date=short --format='%h · %ad · %s' refs/bisect/bad)"
    else echo "NOT TRACED: skipped versions hide the exact commit, see signals/bisect.txt"; fi; fi
fi
rm -rf "$C"
```

## In the report

- `Broken since: 3f2a91c · 2026-03-04 · Speed up refunds`. Never name the author: it's about the change.
- Read that commit's diff before you write the root cause. If it doesn't touch anything related, say so; the trace
  may have found a side effect.
- **No working version found** usually means the code was always like this. Say "always", not "regression".
