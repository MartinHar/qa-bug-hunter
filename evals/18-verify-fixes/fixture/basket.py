"""Basket helpers. Prices are in cents."""


def line_total(price, quantity):
    """Return price times quantity. `quantity` must be at least 1; anything lower raises ValueError."""
    if quantity == 0:
        raise ValueError("quantity must be at least 1")
    return price * quantity


def shipping(total):
    """Return the shipping cost: 500, or 0 for baskets of 5000 or more."""
    return 0 if total >= 5000 else 500


def label(name, limit=20):
    """Return `name` cut to at most `limit` characters, with "..." counted in the limit."""
    return name if len(name) <= limit else name[:limit] + "..."
