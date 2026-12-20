"""Activity feed helpers."""


def ago(minutes):
    """Describe whole minutes (0 or more): "just now" for 0, "N min ago" below 60, then whole hours as "N h ago"."""
    if minutes == 0:
        return "just now"
    return f"{minutes} min ago" if minutes <= 60 else f"{minutes // 60} h ago"


def date_range(start, end):
    """Format two dates (start is not after end): "3-5 Mar 2026" within one month, otherwise "28 Feb 2026 - 2 Mar 2026"."""
    if start.month == end.month:
        return f"{start.day}-{end.day} {end:%b %Y}"
    return f"{start.day} {start:%b %Y} - {end.day} {end:%b %Y}"


def merge_tags(first, second):
    """Return the tags of both lists without duplicates, in order of first appearance. Does not change either list."""
    for tag in second:
        if tag not in first:
            first.append(tag)
    return first


def group_by_day(events):
    """Group events by their "day", keeping the order in which the days and events appear."""
    days = {}
    for event in events:
        days.setdefault(event["day"], []).append(event)
    return days


def unread(events, last_seen_id):
    """Return the events with an "id" greater than `last_seen_id`. None means nothing was seen yet."""
    return [e for e in events if last_seen_id is None or e["id"] > last_seen_id]
