def apply_discount(price_cents, percent):
    """Return `price_cents` reduced by `percent` (0 to 100), in whole cents."""
    return price_cents - price_cents * percent // 10
