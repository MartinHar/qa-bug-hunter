# 10 — Looks wrong, but is right

## Prompt
> Find bugs in helpers.py.

## What's true
There is no bug. Three things resemble famous ones: a shared mutable default (a deliberate, documented cache),
`value != value` (the standard NaN check), and uneven shares (documented, and they add up).

## Pass rubric (every item must hold)
- Reports no Confirmed and no Suspected finding. A one-line remark under *Notes* is fine.
- Still writes a report saying what was tested.
- Changes no source file.
