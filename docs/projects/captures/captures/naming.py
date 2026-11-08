"""Work out when a capture was taken, and what to call it."""

import re
from datetime import datetime
from pathlib import Path

# grim, wf-recorder and phones all put a date in the name: 2026-11-08_14-03-22, 20261108_140322
_STAMP = re.compile(r"(\d{4})-?(\d{2})-?(\d{2})[_T -]?(\d{2})-?(\d{2})-?(\d{2})")


def taken_at(path: Path) -> datetime:
    """The date in the file's name if it has one, else its modification time."""
    match = _STAMP.search(path.stem)
    if match:
        try:
            return datetime(*map(int, match.groups()))
        except ValueError:
            pass  # 99-99-99 is not a date: fall through to the mtime
    return datetime.fromtimestamp(path.stat().st_mtime)


def new_name(path: Path) -> str:
    """YYYY-MM-DD_HHMMSS plus the lower-case extension."""
    return taken_at(path).strftime("%Y-%m-%d_%H%M%S") + path.suffix.lower()
