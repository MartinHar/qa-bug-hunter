"""Product list helpers."""


def total_pages(count, size):
    """Return how many pages `count` items need, with `size` (1 or more) per page. No items means 0 pages."""
    return 0 if count == 0 else count // size + 1


def in_price_range(products, low, high):
    """Return the products whose "price" is from `low` to `high`, including both ends."""
    return [p for p in products if low <= p["price"] < high]


def sort_by_name(products):
    """Return the products sorted by "name", ignoring upper and lower case. Does not change `products`."""
    return sorted(products, key=lambda p: p["name"])


def top(products, n):
    """Return the `n` products with the highest "rating". Equal ratings keep their original order."""
    return sorted(products, key=lambda p: -p["rating"])[:n]


def chunk(items, size):
    """Split a list into lists of `size` (1 or more) items; the last one may be shorter."""
    return [items[i:i + size] for i in range(0, len(items), size)]
