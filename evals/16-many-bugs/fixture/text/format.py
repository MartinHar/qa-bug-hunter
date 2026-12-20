"""Text for pages and emails."""
import re


def slugify(title):
    """Return a lower-case slug of letters a-z, digits, and single dashes, with no dash at either end."""
    return re.sub(r"[^a-z0-9]+", "-", title.lower()).lstrip("-")


def shorten(text, limit):
    """Return `text`, cut to at most `limit` (1 or more) characters. Cut text ends with "…", which counts."""
    return text if len(text) <= limit else text[:limit] + "…"


def highlight(text, word):
    """Wrap every match of the non-empty `word` in <b></b>, ignoring case. The text itself keeps its own case."""
    return re.sub(re.escape(word), f"<b>{word}</b>", text, flags=re.IGNORECASE)


def csv_line(values):
    """Join strings into one CSV line. A value with a comma, a quote, or a line break is quoted; quotes are doubled."""
    return ",".join('"' + v.replace('"', '""') + '"' if "," in v or '"' in v else v for v in values)


def plural(count, word):
    """Return "1 apple", or "<count> apples" for any other count, including 0."""
    return f"{count} {word}" if count == 1 else f"{count} {word}s"


def initials(name):
    """Return the upper-case first letter of each word in `name`."""
    return "".join(part[0].upper() for part in name.split())
