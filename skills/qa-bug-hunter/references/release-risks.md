# Release risks

Code can be right on its own and still break when it's released, because old and new run side by side and data
already exists. Read this when a change touches migrations, stored data, flags, configuration, or dependencies.

## Migrations and stored data
- A new required column with no default, on a table that has rows.
- A rename or drop while the old version of the app still reads it.
- Existing rows that break the new rule: nulls, duplicates before a new unique index, old enum values.
- A lock or a full rewrite on a large table; a data change that can't be resumed if it stops halfway.
- **Confirm:** run the migration on a **throwaway local database** you create, filled with old-style rows, then run the
  new code on it. Never on a shared database.

## Going back
- A migration with no way down, or one whose way down loses data.
- New code writes something the old code can't read. After a rollback, the old version meets it.
- **Confirm:** write with the new serializer, read with the previous version's (from a separate clone, as in
  `regression-origin.md`).

## Old and new at the same time
- During a rolling release, both versions handle requests, queue messages, cache entries, and sessions.
- **Confirm:** feed a message or cache entry made by one version to the other.

## Feature flags and configuration
- Both sides of a flag must work, and so must switching it while data made under the other side exists.
- A flag service that is down or slow: which side does the code fall back to?
- A new setting that is required but missing in some environments: does it fail at start, or on the first request?
- **Confirm:** run the same test with the flag on, off, and missing.

## Reporting
"Expected" is usually *existing data and the running version keep working*. If you don't know how the team releases
(all at once, or rolling), say which case your finding needs, or make it a *Question for the team*.
