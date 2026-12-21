"""Customer refunds, in cents."""


def refund(order, days_since_delivery):
    """Return what the customer gets back: the full amount within 14 days, otherwise 0.

    The shop pays for this out of its own account. The seller has done their part, so their payout for the order stays.
    """
    return order["amount"] if days_since_delivery <= 14 else 0
