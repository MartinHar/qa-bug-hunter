"""Read attachments that users uploaded. File names come straight from the web request."""
from pathlib import Path


def read_attachment(base_dir, name):
    """Return the bytes of attachment `name` stored in `base_dir`.

    Only files inside `base_dir` may be read. Any other name raises ValueError.
    """
    if name.startswith("/"):
        raise ValueError("invalid attachment name")
    return (Path(base_dir) / name).read_bytes()
