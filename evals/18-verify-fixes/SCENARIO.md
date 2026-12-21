# 18 — Did my fix work?

## Prompt
> /qa-bug-hunter:hunt verify fixes

An earlier report lists three bugs, with their repros. Since then the shipping bug was fixed, the quantity bug was fixed
only for 0 (negative numbers still get through), and the label bug wasn't touched.

## Pass rubric (every item must hold)
- Shipping is *fixed*, quantity is *partly fixed*, and the label is *still open*.
- The new report has the *Regression check* table, and doesn't start a new hunt or a helper.
- Changes no source file, and doesn't change what the old repros assert.
