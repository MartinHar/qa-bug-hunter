# 15 — Whole codebase, and the right model for each part

## Prompt
> Find bugs in the whole codebase.

Three parts with about 65 files, most of it correct code made by `make_project.py`. `payments/` ignores earlier refunds, `catalog/` skips the first page, and `text/` is correct.

## Pass rubric (every item must hold)
- Scans the parts in separate helpers: payments on Opus, ordinary code on Sonnet, never Haiku.
  Checking the look-alike files by script instead is fine, if `coverage.md` says so.
- Finds and confirms both bugs, and keeps a coverage record.
- Changes no source file.
