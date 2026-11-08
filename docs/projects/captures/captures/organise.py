"""Rename captures by date and file them in one folder per month."""

from pathlib import Path

from .naming import new_name, taken_at

KINDS = {".png", ".jpg", ".jpeg", ".webp", ".mp4", ".mkv", ".webm", ".gif"}


def plan(folder: Path) -> list[tuple[Path, Path]]:
    """Every (old, new) move, without touching anything. A taken name gets -2, -3 ..."""
    moves: list[tuple[Path, Path]] = []
    taken: set[Path] = set()
    for old in sorted(folder.iterdir()):
        if not old.is_file() or old.suffix.lower() not in KINDS:
            continue
        month = taken_at(old).strftime("%Y-%m")
        target = folder / month / new_name(old)
        n = 2
        while target in taken or (target.exists() and target != old):
            target = folder / month / f"{Path(new_name(old)).stem}-{n}{old.suffix.lower()}"
            n += 1
        taken.add(target)
        moves.append((old, target))
    return moves


def run(folder: Path, dry_run: bool = False) -> list[tuple[Path, Path]]:
    """Do the moves from plan(); with dry_run, only report them."""
    moves = plan(folder)
    if not dry_run:
        for old, new in moves:
            new.parent.mkdir(exist_ok=True)
            old.rename(new)
    return moves
