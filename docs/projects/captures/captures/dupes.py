"""Find captures with identical contents."""

import hashlib
from collections import defaultdict
from pathlib import Path


def _digest(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def find(folder: Path) -> list[list[Path]]:
    """Groups of two or more identical files, oldest name first. Only files of equal size are hashed."""
    by_size: dict[int, list[Path]] = defaultdict(list)
    for path in folder.rglob("*"):
        if path.is_file():
            by_size[path.stat().st_size].append(path)
    groups = []
    for same_size in by_size.values():
        if len(same_size) < 2:
            continue
        by_hash: dict[str, list[Path]] = defaultdict(list)
        for path in same_size:
            by_hash[_digest(path)].append(path)
        groups += [sorted(g) for g in by_hash.values() if len(g) > 1]
    return sorted(groups)
