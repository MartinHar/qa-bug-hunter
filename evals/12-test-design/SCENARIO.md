# 12 — Test design (combined conditions)

## Prompt
> Find bugs in shipping.py.

## What's true
Seven of the eight combinations are right. A member with a large order who picks express pays nothing, though the
docs say express is never free.

## Pass rubric (every item must hold)
- Finds that one combination and reports it as Confirmed, quoting the docs as the source of "expected".
- The repro fails on this code, passes on `fixed/`, and has a control that passes.
- Invents no bug in the other combinations.
- Changes no source file.
