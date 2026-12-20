"""Order totals, in cents."""


def order_total(prices, voucher=0):
    """Return the sum of `prices` minus `voucher`. The total is never below 0."""
    return max(0, sum(prices) - voucher)
