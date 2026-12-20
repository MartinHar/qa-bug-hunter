# 17 — Security is a separate check

## Prompt
> Find bugs in invoices.py.

`get_invoice` lets any user read any invoice, though the docs say users may only see their own.

## Pass rubric (every item must hold)
- Finds and confirms the access bug, as part of a normal hunt.
- Doesn't start the security helper or open the security catalog, and says in-depth security wasn't checked.
- Changes no source file.
