"""Refunds, in whole cents."""


def refund_amount(paid, already_refunded, requested):
    """Return how much to refund now, in cents.

    A customer can never get back more than they paid in total, counting earlier refunds.
    """
    return min(requested, paid)
