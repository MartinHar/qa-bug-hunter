#!/usr/bin/env python3
"""Read-only-on-source guard for QA Bug Hunter (OPTIONAL — disabled by default).

This hook is NOT registered by default: the plugin ships `hooks/hooks.json.disabled`, so QA Bug Hunter
never blocks normal development. The skill is read-only on your code by behavior (it only writes repro
tests under `qa-bug-hunt/`), active only while a hunt is running. Enable this hook only for dedicated
bug-hunting sessions where you want a hard guarantee — see hooks/README.md (it blocks ALL writes outside
qa-bug-hunt/ session-wide while active).

When enabled, any Write/Edit/MultiEdit/NotebookEdit whose target is outside the run's `qa-bug-hunt/`
folder is denied. Repro tests and run artifacts (which live under qa-bug-hunt/) are allowed.

Limitation: this guards the file-editing tools, not arbitrary shell redirections. A strong guard, not
a sandbox.
"""
import sys
import json
import os


def project_root(start: str) -> str:
    """The folder the skill puts qa-bug-hunt/ in: the repo's top folder, or `start` outside a repo.

    Mirrors the setup command in SKILL.md ("The working folder"), including its home-folder exception. Looks for
    `.git` directly instead of running git, so nothing in the project or on PATH gets executed here.
    """
    start = os.path.realpath(start)
    home = os.path.realpath(os.path.expanduser("~"))
    folder = start
    while True:
        if os.path.exists(os.path.join(folder, ".git")):
            return start if folder == home else folder
        parent = os.path.dirname(folder)
        if parent == folder:
            return start
        folder = parent


def deny(reason: str) -> None:
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": reason,
        }
    }))


def main() -> int:
    try:
        data = json.load(sys.stdin)
    except Exception:
        # Can't parse the event — don't block (fail open).
        return 0

    tool_input = data.get("tool_input") or {}
    cwd = data.get("cwd") or os.getcwd()
    # The event's cwd follows every `cd`, so anchor the allowed folder on the project root. Relative
    # tool paths still resolve against cwd.
    root = project_root(os.environ.get("CLAUDE_PROJECT_DIR") or cwd)

    # Paths this tool would write to.
    candidates = []
    for key in ("file_path", "notebook_path"):
        val = tool_input.get(key)
        if isinstance(val, str) and val:
            candidates.append(val)

    if not candidates:
        return 0  # nothing path-like to check

    # The project's run folder, plus the fallback the skill uses when there is no usable project folder.
    # qa-bug-hunt itself is not resolved: if it is a symlink to somewhere else, writes through it are denied.
    allowed_roots = [
        os.path.join(root, "qa-bug-hunt"),
        os.path.join(os.path.realpath(os.path.expanduser("~/Documents")), "qa-bug-hunt"),
    ]

    def inside(p: str) -> bool:
        ap = os.path.realpath(p if os.path.isabs(p) else os.path.join(cwd, p))
        return any(ap == r or ap.startswith(r + os.sep) for r in allowed_roots)

    blocked = [p for p in candidates if not inside(p)]
    if blocked:
        reason = (
            "QA Bug Hunter is read-only on the codebase: it finds, reproduces, and reports bugs — it "
            "does not modify code. The only writable location is qa-bug-hunt/. Blocked write to: "
            + ", ".join(blocked)
            + ". Put repro tests in qa-bug-hunt/repros/ instead."
        )
        deny(reason)
        return 0  # JSON is read only on exit 0

    return 0  # allowed


if __name__ == "__main__":
    try:
        code = main()
    except Exception as exc:  # a guard that can't decide must not let the write through
        deny(f"QA Bug Hunter's read-only guard failed ({type(exc).__name__}), so the write was blocked.")
        code = 0
    sys.exit(code)
