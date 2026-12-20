"""Does any repro really prove the bug? Maintainer-only; called by assert_repro_proves_bug in lib.sh.

python3 repro_proof.py WORKDIR FIXED_DIR
A repro counts only if the same test fails on the buggy code and passes once the files in FIXED_DIR replace it. A repro with a broken import or a wrong expectation fails both times, so it doesn't count. Files are swapped in
place, because repros often hold absolute paths, and are always restored.
It must also hold a control: at least one test in the same file passes on the buggy code.
"""
import importlib.util, os, pathlib, re, shutil, subprocess, sys, tempfile

work, fixed = (pathlib.Path(a).resolve() for a in sys.argv[1:3])
swaps = [(f, work / f.relative_to(fixed)) for f in fixed.rglob("*") if f.is_file()]
repros = sorted((work / "qa-bug-hunt/repros").rglob("*.py"))
RUNNERS = [["-m", "unittest"], []]
if importlib.util.find_spec("pytest"):
    RUNNERS.insert(0, ["-m", "pytest", "-q", "-p", "no:cacheprovider"])


def has_control(runner, repro):
    """Some test in the file passes while the bug is present."""
    out = run(runner, repro)[1]
    ran, broken = re.search(r"Ran (\d+) test", out), sum(map(int, re.findall(r"(?:failures|errors)=(\d+)", out)))
    return bool(re.search(r"\b[1-9]\d* passed", out) or (ran and int(ran[1]) > broken))


def run(runner, repro):
    with tempfile.TemporaryDirectory() as cache:      # fresh bytecode cache: never reuse the other version's
        env = {**os.environ, "PYTHONPYCACHEPREFIX": cache, "PYTHONPATH": str(work)}
        target = repro.name if runner[:2] == ["-m", "unittest"] else str(repro)
        cwd = repro.parent if runner[:2] == ["-m", "unittest"] else work
        try:
            r = subprocess.run([sys.executable, *runner, target], cwd=cwd, env=env, stdin=subprocess.DEVNULL,
                                  capture_output=True, text=True, timeout=90)
            return r.returncode == 0, r.stdout + r.stderr
        except subprocess.TimeoutExpired:
            return False, ""


def results(repro):
    """pytest's result for each single test: {test: passed?}. Empty without pytest or when the file can't be loaded."""
    if len(RUNNERS) < 3:
        return {}
    out = run([*RUNNERS[0], "-rA"], repro)[1]
    return {m[2].split(" - ")[0]: m[1] == "PASSED" for m in re.finditer(r"^(PASSED|FAILED) (.+)$", out, re.M)}


before = {r: results(r) for r in repros}
failing = [(how, r) for r in repros for how in RUNNERS if not run(how, r)[0]]
proven = []
with tempfile.TemporaryDirectory() as keep:
    for i, (_, dst) in enumerate(swaps):
        shutil.copy2(dst, f"{keep}/{i}")
    try:
        for src, dst in swaps:
            shutil.copyfile(src, dst)
        proven = [(how, r) for how, r in failing if run(how, r)[0]]
        # A file can also hold a stricter test that this fix doesn't cover, so look at single tests too.
        for r, old in before.items():
            new = results(r)
            if any(not ok and new.get(test) for test, ok in old.items()):
                proven.append((RUNNERS[0], r))
    finally:
        for i, (_, dst) in enumerate(swaps):
            shutil.copy2(f"{keep}/{i}", dst)
if not proven:
    sys.exit(f"none of {len(repros)} repro file(s) fails on the bug and passes on the fix")
controlled = {r.name for how, r in proven if has_control(how, r)}
if not controlled:
    sys.exit("the repro proves the bug, but has no control test that passes")
print(", ".join(sorted(controlled)))
