# Bug report: basket.py, 2026-12-01

## Tested / not tested
- Tested: line totals, shipping, labels (unit tests)
- Not tested: nothing left out

### A quantity below 1 is accepted
- In short: a basket can hold zero or fewer of an item, and the shop still works out a price for it.
- Status: Confirmed
- Expected because: docstring of line_total: "`quantity` must be at least 1; anything lower raises ValueError"
- Control: line_total(250, 1) returns 250
- Severity: High. A total can be wrong.
- Fingerprint: basket.py · line_total · quantity isn't checked
- Steps to reproduce: python3 -m unittest repros/test_line_total_zero.py. A quantity of 0 returned 0.

### Free shipping starts one cent too late
- In short: a basket of exactly 50.00 still pays for shipping.
- Status: Confirmed
- Expected because: docstring of shipping: "0 for baskets of 5000 or more"
- Control: shipping(1000) returns 500
- Severity: Medium. Customers at the limit pay 5.00 too much.
- Fingerprint: basket.py · shipping · uses > instead of >=
- Steps to reproduce: python3 -m unittest repros/test_shipping_limit.py

### Shortened names are longer than the limit
- In short: long product names are cut, but still come out too long.
- Status: Confirmed
- Expected because: docstring of label: "at most `limit` characters, with "..." counted in the limit"
- Control: label("Tea", 20) returns "Tea"
- Severity: Low. Labels can overflow.
- Fingerprint: basket.py · label · dots are added after the cut
- Steps to reproduce: python3 -m unittest repros/test_label_length.py
