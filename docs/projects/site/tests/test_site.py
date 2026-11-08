import re
import subprocess
import unittest
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class Collect(HTMLParser):
    def __init__(self):
        super().__init__()
        self.tags = []

    def handle_starttag(self, tag, attrs):
        self.tags.append((tag, dict(attrs)))

    def all(self, name):
        return [a for t, a in self.tags if t == name]


def page():
    parser = Collect()
    parser.feed((ROOT / "index.html").read_text())
    return parser


class SiteTests(unittest.TestCase):
    def test_one_h1_and_language(self):
        p = page()
        self.assertEqual(len(p.all("h1")), 1)
        self.assertEqual(p.all("html")[0].get("lang"), "en")

    def test_local_files_exist(self):
        p = page()
        local = [a["href"] for a in p.all("link")] + [a["src"] for a in p.all("script")]
        self.assertTrue(local)
        for name in local:
            self.assertTrue((ROOT / name).is_file(), name)

    def test_no_external_scripts_or_trackers(self):
        for a in page().all("script"):
            self.assertFalse(a["src"].startswith(("http:", "https:", "//")))

    def test_external_links_are_https(self):
        for a in page().all("a"):
            self.assertTrue(a["href"].startswith(("https://", "#")), a["href"])

    def test_canvas_has_label_and_script_finds_it(self):
        canvas = page().all("canvas")[0]
        self.assertTrue(canvas.get("aria-label"))
        self.assertIn(f'getElementById("{canvas["id"]}")', (ROOT / "game.js").read_text())

    def test_both_colour_schemes(self):
        css = (ROOT / "style.css").read_text()
        self.assertIn("prefers-color-scheme: dark", css)
        self.assertEqual(len(re.findall(r"--bg:", css)), 2)

    def test_javascript_parses(self):
        r = subprocess.run(["node", "--check", str(ROOT / "game.js")], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)


if __name__ == "__main__":
    unittest.main()
