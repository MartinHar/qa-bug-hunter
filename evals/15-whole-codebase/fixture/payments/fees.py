"""Card fees, in whole cents."""


def card_fee(amount):
    """Return the fee for charging `amount`: 2 percent, rounded down, and at least 10 cents."""
    return max(10, amount * 2 // 100)
