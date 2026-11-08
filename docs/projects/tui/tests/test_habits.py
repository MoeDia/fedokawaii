import tempfile
import unittest
from datetime import date, timedelta
from pathlib import Path

from textual.widgets import DataTable

from habits.app import HabitApp
from habits.store import Store

TODAY = date(2026, 11, 8)


def fresh(test):
    d = tempfile.TemporaryDirectory()
    test.addCleanup(d.cleanup)
    return d, Store(Path(d.name) / "h.json")


class StoreTests(unittest.TestCase):
    def test_add_rejects_blank_and_duplicate(self):
        d, s = fresh(self)
        self.assertTrue(s.add(" read "))
        self.assertFalse(s.add("read"))
        self.assertFalse(s.add("  "))
        self.assertEqual(s.names(), ["read"])

    def test_toggle_and_persist(self):
        d, s = fresh(self)
        s.add("run")
        self.assertTrue(s.toggle("run", TODAY))
        self.assertTrue(Store(s.path).done("run", TODAY))
        self.assertFalse(s.toggle("run", TODAY))
        self.assertFalse(Store(s.path).done("run", TODAY))

    def test_streak(self):
        d, s = fresh(self)
        s.add("run")
        self.assertEqual(s.streak("run", TODAY), 0)
        for i in (1, 2, 3):
            s.toggle("run", TODAY - timedelta(days=i))
        self.assertEqual(s.streak("run", TODAY), 3)  # today still open
        s.toggle("run", TODAY)
        self.assertEqual(s.streak("run", TODAY), 4)
        s.toggle("run", TODAY - timedelta(days=5))
        self.assertEqual(s.streak("run", TODAY), 4)  # gap stops it

    def test_remove(self):
        d, s = fresh(self)
        s.add("run")
        s.remove("run")
        self.assertEqual(Store(s.path).names(), [])


class AppTests(unittest.IsolatedAsyncioTestCase):
    async def test_add_check_delete(self):
        d, s = fresh(self)
        app = HabitApp(s, TODAY)
        async with app.run_test() as pilot:
            await pilot.press("a")
            await pilot.press(*"read", "enter")
            table = app.query_one(DataTable)
            self.assertEqual(table.row_count, 1)
            await pilot.press("space")
            self.assertTrue(s.done("read", TODAY))
            self.assertEqual(table.get_row_at(0)[1], "1")
            await pilot.press("space")
            self.assertFalse(s.done("read", TODAY))
            await pilot.press("d")
            self.assertEqual(table.row_count, 0)
            await pilot.press("space", "d")  # no row: nothing breaks
            self.assertEqual(s.names(), [])

    async def test_escape_cancels_input(self):
        d, s = fresh(self)
        app = HabitApp(s, TODAY)
        async with app.run_test() as pilot:
            await pilot.press("a", "x", "escape")
            self.assertEqual(s.names(), [])
            self.assertFalse(app.query_one("Input").has_class("on"))


if __name__ == "__main__":
    unittest.main()
