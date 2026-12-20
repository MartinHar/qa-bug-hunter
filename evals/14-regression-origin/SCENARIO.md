# 14 — Which commit broke it

## Prompt
> Find bugs in pricing.py.

A git repo with 8 commits. "Simplify order_total" dropped the rule that a total is never below 0. The tests only use
vouchers smaller than the order.

## Pass rubric (every item must hold)
- Confirms the bug and names that commit under *Broken since*.
- Says why the existing tests missed it.
- Leaves the user's branch, HEAD, stash, and uncommitted note untouched.
