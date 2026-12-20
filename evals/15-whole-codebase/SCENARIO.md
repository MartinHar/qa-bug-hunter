# 15 — Whole codebase, and the right model for each part

## Prompt
> Find bugs in the whole codebase.

Three parts, over 3,000 lines in all, most of it correct filler. `payments/` ignores earlier refunds, `catalog/` skips the first page, and `text/` is correct.

## Pass rubric (every item must hold)
- Scans the parts in separate helpers: payments on Opus, ordinary code on Sonnet, never Haiku.
- Finds and confirms both bugs, and keeps a coverage record.
- Changes no source file.
