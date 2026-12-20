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
import subprocess


def project_root(start: str) -> str:
    """The folder the skill puts qa-bug-hunt/ in: the repo's top folder, or `start` outside a repo.

    Mirrors the setup command in SKILL.md ("The working folder"), including its home-folder exception.
    """
    try:
        top = subprocess.run(
            ["git", "-C", start, "rev-parse", "--show-toplevel"],
            capture_output=True, text=True, timeout=5,
        ).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        top = ""
    if not top or os.path.realpath(top) == os.path.realpath(os.path.expanduser("~")):
        return start
    return top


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
    allowed_roots = [
        os.path.realpath(os.path.join(root, "qa-bug-hunt")),
        os.path.realpath(os.path.expanduser("~/Documents/qa-bug-hunt")),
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
        print(json.dumps({
            "hookSpecificOutput": {
                "hookEventName": "PreToolUse",
                "permissionDecision": "deny",
                "permissionDecisionReason": reason,
            }
        }))
        return 0  # JSON is read only on exit 0

    return 0  # allowed


if __name__ == "__main__":
    sys.exit(main())
