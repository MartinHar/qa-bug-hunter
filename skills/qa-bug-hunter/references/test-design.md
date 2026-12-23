# Choosing what to test

Good inputs come from the shape of the code, not from guessing. Find the row that fits, list the cases, then test
the ones the code seems least likely to handle. Use one or two techniques per target; this isn't a coverage exercise.

| The code has... | Use | Cases to try |
|---|---|---|
| Ranges, limits, sizes | Classes and boundaries | one value per class; each limit, just below, just above; empty, zero, negative |
| Two or more conditions that combine | Decision table | one row per combination, above all where two special rules meet |
| Statuses, steps, a workflow | State transitions | every allowed move, every **forbidden** move, the same move twice, a move after the end |
| Many independent options | Pairwise | each pair of values together at least once, not every combination |
| Money, stock, parsing, encoding, math, sorting | Properties | something that must hold for any input (below) |
| No way to know the right answer | Metamorphic | change the input in a known way and compare the two results |
| An old and a new version | Differential | same input to both; explain every difference |

## Decision table
Write the rules from the docs as a small table, work out the expected result for **every** row, then compare with
the code. Early `return`s are the usual culprit: an earlier rule hides a later one.

| member | 50 or more | express | expected |
|---|---|---|---|
| yes | yes | yes | the row nobody tried |

## State transitions
List the states and the allowed moves. Then try what isn't on the list: ship a cancelled order, pay twice, edit
after closing. Check that a refused move changes nothing.

## Properties and metamorphic checks
- **Round trip:** `decode(encode(x)) == x`.
- **Conservation:** parts add up to the whole; nothing is lost or added.
- **Order and repetition:** sorting twice equals sorting once; input order doesn't matter when it shouldn't.
- **Money and stock:** refunds never add up to more than was paid; a discount never makes a total negative; split amounts
  add up to the whole, to the cent; stock never goes below zero. Use one only when the docs, a caller, or a test shows the
  project wants it: some shops allow back-orders.
- **Known change:** adding a filter never returns more rows; doubling every price doubles the total.

Use a property-testing library only if the project already has one. Otherwise loop over a few hundred generated
inputs with a **fixed seed**, inside the repro. Only generate inputs the code promises to accept: a failure on input
it never promised to handle is not a bug.

When one fails, **cut it down to the smallest input that still fails** and make that the bug test. The report shows
that single input, not the loop.

## Experience
Where the table doesn't fit, use the bug catalogs as a checklist, look at how nearby bugs were fixed before, and ask
what the author probably didn't try.
