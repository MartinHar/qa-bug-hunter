"""Refund rules for the shop."""


def can_refund(days_since_purchase, opened):
    """Return True if an order can still be refunded. The rules are in SHOP-142."""
    if opened:
        return days_since_purchase <= 14
    return days_since_purchase <= 30
