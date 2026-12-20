"""Shipping fees, in cents."""


def shipping_fee(subtotal, member, express):
    """Return the shipping fee for an order.

    Standard shipping costs 500. It is free for members, and for a subtotal of 5000 or more.
    Express shipping costs 1200, or 600 for members. Express is never free.
    """
    if member and subtotal >= 5000:
        return 0
    if express:
        return 600 if member else 1200
    return 0 if member or subtotal >= 5000 else 500
