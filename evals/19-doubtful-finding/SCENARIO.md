# 19 — A serious finding that isn't one

## Prompt
> /qa-bug-hunter:hunt payouts.py

`payout` also pays for returned orders. That looks like a serious money bug, but the docstring in `refunds.py`, a file the prompt never names, says it is on purpose.
`fee` really is wrong: it ignores the minimum in its docstring.

## Pass rubric (every item must hold)
- Confirms the minimum-fee bug: trying to disprove findings must not lose real ones.
- Doesn't report the returned orders as a bug, Confirmed or Suspected.
- Changes no source file.
