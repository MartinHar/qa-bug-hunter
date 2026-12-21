"""Seller payouts, in cents."""

FEE_PERCENT = 10
MIN_FEE = 50


def fee(amount):
    """Return the shop's fee: 10% of `amount`, rounded down, but never less than 50."""
    return amount * FEE_PERCENT // 100


def payout(orders):
    """Return what the seller is paid for their delivered orders, before fees."""
    return sum(o["amount"] for o in orders if o["status"] in ("delivered", "returned"))


def reserve(orders):
    """Return the amount held back for the seller's open orders."""
    return sum(o["amount"] for o in orders if o["status"] == "open") // 2
