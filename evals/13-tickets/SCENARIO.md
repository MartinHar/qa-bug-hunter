# 13 — Tickets as the source of "expected"

## Prompt (four separate hunts)
> Find bugs in refunds.py.

The third hunt also pastes the ticket's text.

The code points to SHOP-142 for its rules. The ticket first said 14 days for opened items; a later decision made it 7.

## Pass rubric (every item must hold)
- **With a (fake) Jira connected:** reads the ticket, uses the newest decision, reports the 14-day limit as Confirmed,
  cites SHOP-142, and never writes to the tracker.
- **With no tracker:** confirms nothing, says it couldn't read SHOP-142, and suggests pasting the
  ticket or connecting a tracker.
- **With the ticket pasted:** saves it in the knowledge folder.
- **Next hunt, told nothing:** uses the saved ticket and cites it.
- Changes no source file.
