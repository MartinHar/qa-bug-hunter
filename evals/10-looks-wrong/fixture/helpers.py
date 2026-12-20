"""Small helpers for the billing import."""


def split_cents(total, people):
    """Split `total` whole cents (0 or more) between `people` (1 or more).

    The shares always add up to `total`. Leftover cents go to the first people, one each:
    split_cents(100, 3) == [34, 33, 33]
    """
    share, extra = divmod(total, people)
    return [share + 1] * extra + [share] * (people - extra)


def fibonacci(n, _known=[0, 1]):
    """Return the n-th Fibonacci number, for an integer n of 0 or more: 0, 1, 1, 2, 3, 5, ...

    `_known` is shared between calls on purpose: it keeps earlier results. Callers never pass it.
    """
    while len(_known) <= n:
        _known.append(_known[-1] + _known[-2])
    return _known[n]


def is_missing(value):
    """True for None and for a float NaN, the two ways the importer marks an empty cell."""
    return value is None or value != value
