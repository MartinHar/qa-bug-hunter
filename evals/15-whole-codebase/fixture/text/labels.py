"""Text for product labels."""


def shorten(text, limit):
    """Return `text` if it has at most `limit` characters, otherwise its first `limit` characters."""
    return text if len(text) <= limit else text[:limit]
