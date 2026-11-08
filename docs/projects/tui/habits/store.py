"""Habits and their check-ins, kept in one JSON file."""
import json
import os
from datetime import date, timedelta
from pathlib import Path


def default_path() -> Path:
    base = os.environ.get("XDG_DATA_HOME") or Path.home() / ".local" / "share"
    return Path(base) / "habits" / "habits.json"


class Store:
    def __init__(self, path: Path):
        self.path = Path(path)
        self.data: dict[str, list[str]] = {}
        if self.path.exists():
            self.data = json.loads(self.path.read_text())

    def save(self) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        tmp = self.path.with_suffix(".tmp")
        tmp.write_text(json.dumps(self.data, indent=1, sort_keys=True))
        tmp.replace(self.path)

    def names(self) -> list[str]:
        return sorted(self.data)

    def add(self, name: str) -> bool:
        name = name.strip()
        if not name or name in self.data:
            return False
        self.data[name] = []
        self.save()
        return True

    def remove(self, name: str) -> None:
        if self.data.pop(name, None) is not None:
            self.save()

    def done(self, name: str, day: date) -> bool:
        return day.isoformat() in self.data[name]

    def toggle(self, name: str, day: date) -> bool:
        """Flip the check-in for a day; returns the new state."""
        days = self.data[name]
        key = day.isoformat()
        if key in days:
            days.remove(key)
            state = False
        else:
            days.append(key)
            state = True
        self.save()
        return state

    def streak(self, name: str, today: date) -> int:
        """Days in a row ending today, or yesterday when today is still open."""
        days = set(self.data[name])
        day = today if today.isoformat() in days else today - timedelta(days=1)
        n = 0
        while day.isoformat() in days:
            n += 1
            day -= timedelta(days=1)
        return n
