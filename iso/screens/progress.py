"""iso/screens/progress.py — what the screen shows while Anaconda installs the base system.

The one owner of the screen from %pre to the reboot (its VT, console.py); Anaconda's own words stay on
tty1 (console=tty1, inst.notmux). It reads what Anaconda says, as the journal hands it to /tmp/syslog
("INFO anaconda:").
"""
import os
import re
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from console import ACCENT_TEXT, FAINT, MUTED, TEXT, WIDTH, G, Screen  # noqa: E402

SYSLOG = "/tmp/syslog"
FRAMES = ("hg-0", "hg-1", "hg-2", "hg-3", "hg-4")
STUCK = 900                      # seconds of nothing from Anaconda before the screen says so
# how the meter is shared out: a slow disk and a fast line, or the other way round, come out about right
DOWNLOAD, INSTALL = 40, 90       # the meter's percent when each has finished
# what the installer is at, in our words: the first that fits a line of its own
WORDS = (("Creating ", "the disk"), ("Running pre-installation", "the disk"),
         ("Downloading packages", "the packages"), ("Configuring installed system", "the system"),
         ("Writing network", "the system"), ("Creating users", "the system"),
         ("Installing boot loader", "the boot menu"), ("Performing post-installation", "the boot menu"),
         ("Generating initramfs", "the boot menu"), ("Running post-installation", "the toolkit"),
         ("Storing configuration", "the toolkit"))
DOWN_RE = re.compile(r"Downloading \d+ RPMs?, ([\d.]+) (\w+) / ([\d.]+) (\w+) \((\d+)%\)")
UNIT = {"B": 1, "KiB": 1024, "MiB": 1024 ** 2, "GiB": 1024 ** 3}
PACK_RE = re.compile(r"(?:Installing|Configuring|Verifying) (\S+) .*\((\d+)/(\d+)\)")
NEVRA_RE = re.compile(r"(.+?)-\d[^-]*-[^-]+$")        # name-version-release, the arch already off
STAGES = ("the disk", "the packages", "the system", "the boot menu", "the toolkit")
ROWS = 11                        # the page under its heading: the stages, the meter, its line, the stuck line


def lines_since(pos):
    try:
        with open(SYSLOG, "rb") as f:
            f.seek(pos)
            data = f.read()
            return data.decode("utf-8", "replace"), f.tell()
    except OSError:
        return "", pos


def human(n):
    return f"{n / 1024 ** 3:.1f} GB" if n >= 1024 ** 3 else f"{round(n / 1024 ** 2)} MB"


def package(nevra):
    """mesa-dri-drivers-26.0.1-1.fc45.x86_64 → mesa-dri-drivers."""
    base = nevra.rsplit(".", 1)[0] if nevra.rsplit(".", 1)[-1] in ("x86_64", "noarch", "i686") else nevra
    m = NEVRA_RE.match(base)
    return m.group(1) if m else base


def left(percent, seconds):
    """Time left from the pace so far, in words; none until the pace means something."""
    if percent < 5 or seconds < 60:
        return ""
    minutes = round(seconds * (100 - percent) / percent / 60)
    return "under a minute left" if minutes < 1 else f"about {minutes} min left"


class State:
    def __init__(self):
        self.word, self.count, self.percent, self.package = "the disk", "", 0, ""

    def read(self, line):
        said = line.split("INFO anaconda:", 1)
        if len(said) != 2:
            return
        said = said[1].strip()
        m = DOWN_RE.search(said)
        if m:
            got = float(m.group(1)) * UNIT.get(m.group(2), 1)
            total = float(m.group(3)) * UNIT.get(m.group(4), 1)
            self.word = "the packages"
            self.count = f"{human(got)} of {human(total)}"
            self.percent = DOWNLOAD * got / max(total, 1)
            return
        m = PACK_RE.search(said)
        if m:
            self.word, self.package = "the packages", package(m.group(1))
            self.count = f"{m.group(2)} of {m.group(3)}"
            self.percent = DOWNLOAD + (INSTALL - DOWNLOAD) * int(m.group(2)) / max(int(m.group(3)), 1)
            return
        for key, words in WORDS:
            if key in said:
                if words != self.word:
                    self.count = ""
                self.word, self.package = words, ""
                if words in ("the system", "the boot menu", "the toolkit"):
                    step = ("the system", "the boot menu", "the toolkit").index(words)
                    self.percent = max(self.percent, INSTALL + 3 * step)
                return


def stages(s, row, state, frame):
    """The five steps, one a row: done ✓ muted, the one at work its hourglass turning and its words in text with
    its count at the right edge, what is still to come faint (§9, §5)."""
    at = STAGES.index(state.word)
    for i, name in enumerate(STAGES):
        s.clear_row(row + i, s.left, WIDTH)
        if i < at:
            s.at(row + i, s.left + 1, G["check"], MUTED)
            s.at(row + i, s.left + 4, name, MUTED)
        elif i == at:
            s.at(row + i, s.left + 1, G[FRAMES[frame % len(FRAMES)]], ACCENT_TEXT)
            s.at(row + i, s.left + 4, name, TEXT)
            if state.count:
                s.at(row + i, s.left + WIDTH - len(state.count), state.count, MUTED)
        else:
            s.at(row + i, s.left + 4, name, FAINT)


def turn(s, row, state, frame):
    """Only the hourglass, each step: nothing else on the page is written again."""
    s.at(row + STAGES.index(state.word), s.left + 1, G[FRAMES[frame % len(FRAMES)]], ACCENT_TEXT)


def under(s, row, state, seconds):
    """The meter, and under it the package at hand (left) and the time left (right)."""
    s.meter(row, s.left, int(state.percent), 100)
    s.clear_row(row + 1, s.left, WIDTH)
    late = left(state.percent, seconds)
    room = WIDTH - len(late) - 2
    name = state.package if len(state.package) <= room else ""
    s.at(row + 1, s.left, name, MUTED)
    s.at(row + 1, s.left + WIDTH - len(late), late, MUTED)


def top_of(s):
    return max(1, (s.rows - s.head - ROWS) // 2)


def main():
    s = Screen(keys=False)
    state = State()
    pos = 0
    drawn = None
    frame = 0
    began = moved = time.monotonic()
    said = False

    def page():
        top = top_of(s)
        s.clear()
        s.crest(top)
        s.heading(top + s.head, "download", "installing the base system")
        return top + s.head

    head = page()
    while True:
        if s.undressed():
            head = page()
            drawn = None
        text, pos = lines_since(pos)
        for line in text.splitlines():
            state.read(line)
        if text:
            moved = time.monotonic()
            if said:
                said = False
                s.clear_row(head + 10, s.left - 1, WIDTH + 2)
        elif not said and time.monotonic() - moved > STUCK:
            said = True
            s.at(head + 10, s.left, "nothing moved for 15 minutes. hold the power button, then start again.", MUTED)
        late = left(state.percent, time.monotonic() - began)
        now = (state.word, state.count, int(state.percent), state.package, late)
        if now != drawn:
            drawn = now
            stages(s, head + 2, state, frame)
            under(s, head + 8, state, time.monotonic() - began)
        turn(s, head + 2, state, frame)
        frame += 1
        time.sleep(0.6)


if __name__ == "__main__":
    main()
