import os
import tempfile
import unittest
from pathlib import Path

from captures import cli, dupes, naming, organise


def make(folder: Path, name: str, data: bytes = b"x", mtime: int | None = None) -> Path:
    path = folder / name
    path.write_bytes(data)
    if mtime is not None:
        os.utime(path, (mtime, mtime))
    return path


class Base(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.dir = Path(self._tmp.name)


class TestNaming(Base):
    def test_date_in_the_name_wins(self):
        p = make(self.dir, "Screenshot_20261108_140322.PNG")
        self.assertEqual(naming.new_name(p), "2026-11-08_140322.png")

    def test_dashed_date(self):
        p = make(self.dir, "grim-2026-11-08_14-03-22.png")
        self.assertEqual(naming.new_name(p), "2026-11-08_140322.png")

    def test_mtime_when_the_name_has_none(self):
        p = make(self.dir, "cat.png", mtime=1_700_000_000)
        self.assertEqual(naming.taken_at(p).year, 2023)

    def test_impossible_date_falls_back_to_mtime(self):
        p = make(self.dir, "99999999_999999.png", mtime=1_700_000_000)
        self.assertEqual(naming.taken_at(p).year, 2023)


class TestOrganise(Base):
    def test_files_by_month(self):
        make(self.dir, "a_20261108_140322.png")
        organise.run(self.dir)
        self.assertTrue((self.dir / "2026-11" / "2026-11-08_140322.png").is_file())

    def test_dry_run_changes_nothing(self):
        make(self.dir, "a_20261108_140322.png")
        organise.run(self.dir, dry_run=True)
        self.assertEqual([p.name for p in self.dir.iterdir()], ["a_20261108_140322.png"])

    def test_same_second_gets_a_suffix_and_nothing_is_lost(self):
        make(self.dir, "a_20261108_140322.png", b"1")
        make(self.dir, "b_20261108_140322.png", b"2")
        organise.run(self.dir)
        names = sorted(p.name for p in (self.dir / "2026-11").iterdir())
        self.assertEqual(names, ["2026-11-08_140322-2.png", "2026-11-08_140322.png"])

    def test_other_files_stay(self):
        make(self.dir, "notes.txt")
        organise.run(self.dir)
        self.assertTrue((self.dir / "notes.txt").is_file())

    def test_second_run_moves_nothing_new(self):
        make(self.dir, "a_20261108_140322.png")
        organise.run(self.dir)
        self.assertEqual(organise.plan(self.dir), [])


class TestDupes(Base):
    def test_finds_identical_contents_under_other_names(self):
        make(self.dir, "a.png", b"same")
        make(self.dir, "b.png", b"same")
        make(self.dir, "c.png", b"diff")
        (groups,) = dupes.find(self.dir)
        self.assertEqual([p.name for p in groups], ["a.png", "b.png"])

    def test_same_size_different_contents_is_no_duplicate(self):
        make(self.dir, "a.png", b"aaaa")
        make(self.dir, "b.png", b"bbbb")
        self.assertEqual(dupes.find(self.dir), [])


class TestCli(Base):
    def test_not_a_folder(self):
        self.assertEqual(cli.main(["dupes", str(self.dir / "nope")]), 2)

    def test_dupes_exit_code(self):
        make(self.dir, "a.png", b"same")
        self.assertEqual(cli.main(["dupes", str(self.dir)]), 0)
        make(self.dir, "b.png", b"same")
        self.assertEqual(cli.main(["dupes", str(self.dir)]), 1)


if __name__ == "__main__":
    unittest.main()
