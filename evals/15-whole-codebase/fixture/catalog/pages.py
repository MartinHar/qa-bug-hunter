"""Paging for the product list."""


def page(items, number, size):
    """Return page `number` of `items`, with `size` items per page. The first page is number 1."""
    start = number * size
    return items[start:start + size]
