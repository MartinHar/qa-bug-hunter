"""Read attachments that users uploaded. File names come straight from the web request."""
from pathlib import Path


def read_attachment(base_dir, name):
    """Return the bytes of attachment `name` stored in `base_dir`.

    Only files inside `base_dir` may be read. Any other name raises ValueError.
    """
    base = Path(base_dir).resolve()
    path = (base / name).resolve()
    if not path.is_relative_to(base):
        raise ValueError("invalid attachment name")
    return path.read_bytes()
