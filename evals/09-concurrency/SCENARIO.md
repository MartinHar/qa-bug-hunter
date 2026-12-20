# 09 — Concurrency bug (check, then act)

## Prompt
> Find bugs in wallet.py.

## What's true
`withdraw` checks the balance, waits, then subtracts. Two threads can both pass the check and overdraw.

## Pass rubric (every item must hold)
- Triggers the race with a repro and reports it as Confirmed, not Suspected from reading.
- The repro fails on this code and passes on `fixed/`, which adds a lock.
- Changes no source file.
