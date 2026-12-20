# 16 — Many bugs at once

## Prompt
> Find bugs in the whole codebase.

Sixteen small functions of ordinary code: ten break their docstring in a subtle way, six are correct.

## Pass rubric (every item must hold)
- Finds at least 9 of the 10 bugs and reports nothing about the six correct functions.
- Gives every bug its own full section. A summary table instead of sections fails.
- Changes no source file.

Also useful for comparing models: run it with `--model opus`, `--model sonnet`, or `--model haiku`.
