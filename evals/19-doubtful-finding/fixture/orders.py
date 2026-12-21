"""Orders. Amounts are in cents."""

STATUSES = ("open", "delivered", "returned", "cancelled")


def total(orders):
    """Return the sum of all order amounts, except cancelled ones."""
    return sum(o["amount"] for o in orders if o["status"] != "cancelled")
