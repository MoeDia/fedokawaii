#!/usr/bin/env python3
"""tools/iso-render.py — the installer's screens drawn to PNGs, with no VM and no console of ours.

    python3 -I -B tools/iso-render.py ART OUT        ART: tools/build-iso-art.py's folder; OUT: a folder

Each page runs its own code (iso/screens) against a pty of 137 × 38 cells; pyte reads what it wrote and
every cell is drawn in the console's own font and colours, so a picture here is the console's, pixel for
pixel. Nothing reaches the PC: run, power off, restart and stop_progress are stood in for, and a key a
page waits for is the next of a script (a picture is taken first).
"""
import os
import pty
import struct
import sys
import termios
import fcntl

import pyte
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ART, OUT = sys.argv[1], sys.argv[2]
sys.path[:0] = [os.path.join(HERE, "..", "iso", "screens"), os.path.join(ART, "console")]
import console  # noqa: E402
import glyphs  # noqa: E402


class Stop(Exception):
    pass


console.run = lambda *cmd, timeout=None: console.subprocess.CompletedProcess(cmd, 0, "", "")
console.power_off = console.restart = lambda: (_ for _ in ()).throw(Stop("power"))
console.stop_progress = lambda: None
import questions  # noqa: E402  (after the stand-ins: it imports them by name)
questions.run, questions.power_off, questions.restart = console.run, console.power_off, console.restart
questions.stop_progress = console.stop_progress
questions.zones = lambda: ["Asia/Dubai", "Asia/Tokyo", "Europe/Berlin", "UTC"]
questions.keymaps = lambda: ["de", "fr", "jp106", "us"]

ROWS, COLS = 38, 137
master, slave = pty.openpty()
fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", ROWS, COLS, 0, 0))
term = pyte.Screen(COLS, ROWS)
stream = pyte.ByteStream(term)
NAMES = ["black", "red", "green", "brown", "blue", "magenta", "cyan", "white"]

b = open(os.path.join(ART, "console", "sumi-console.psf"), "rb").read()
h = struct.unpack("<4B7I", b[:32])
size, n, per, H, W = h[5], h[7], h[8], h[9], h[10]
CHAR = {}
for i, entry in enumerate(b[size + n * per:].split(b"\xff")[:n]):
    for ch in entry.decode("utf-8", "replace"):
        CHAR.setdefault(ch, i)


def rgb(hexs):
    return tuple(int(hexs[i:i + 2], 16) for i in (0, 2, 4))


def drain():
    os.set_blocking(master, False)
    try:
        while True:
            stream.feed(os.read(master, 65536))
    except (BlockingIOError, OSError):
        pass


def shot(name):
    drain()
    im = Image.new("RGB", (COLS * W, term.lines * H))
    px = im.load()
    for r in range(term.lines):
        line = term.buffer[r]
        for c in range(COLS):
            ch = line[c]
            ink = NAMES.index(ch.fg) + (8 if ch.bold else 0) if ch.fg in NAMES else console.TEXT
            ground = NAMES.index(ch.bg) if ch.bg in NAMES else console.GROUND
            fg, bg = rgb(glyphs.COLOURS[ink]), rgb(glyphs.COLOURS[ground])
            g = b[size + CHAR.get(ch.data, CHAR[" "]) * per:][:per]
            for y in range(H):
                v = int.from_bytes(g[y * 2:y * 2 + 2], "big")
                for x in range(W):
                    px[c * W + x, r * H + y] = fg if v & (0x8000 >> x) else bg
    im.save(os.path.join(OUT, f"{name}.png"))
    print(name)


class Shown(console.Screen):
    """A Screen on the pty: shown at once, no ioctls on a VT, keys from a script."""

    def __init__(self, script=()):
        super().__init__(tty=os.ttyname(slave), keys=False)
        self.shown, self.script = True, list(script)

    def write(self, s):
        # (read as it is written: a page that draws more than a pty holds between two keys — the form's first
        # picture with the crest of 17 Nov 2026 — would wait for ever on a reader that reads only at a shot)
        data = s.encode("utf-8")
        while data:
            n = os.write(self.fd, data[:1024])
            data = data[n:]
            drain()

    def key(self, timeout=None):
        if not self.script:
            raise Stop("end of the script")
        k, name = self.script.pop(0)
        if name:
            shot(name)
        return k


def page(fn):
    try:
        fn()
    except Stop:
        pass
    term.reset()


os.makedirs(OUT, exist_ok=True)
DISKS = [("nvme0n1", "Samsung SSD 990 PRO 2TB", 2000398934016, "Fedora, 3 partitions"),
         ("sda", "WD Blue SA510", 500107862016, "empty")]
GEO = {"time_zone": "Asia/Dubai"}


def form(keys):
    s = Shown(keys)
    f = questions.Form(s, DISKS, GEO)
    f.run()


page(lambda: form([("", "form-1-start")]))
page(lambda: form([*[(c, None) for c in "moe"], ("enter", None), *[(c, None) for c in "hunter2!"],
                   ("enter", None), *[(c, None) for c in "hunter"], ("enter", "form-2-mismatch")]))
page(lambda: form([("down", None), ("down", None), ("down", None), ("enter", None), ("", "form-3-disk-picker")]))
page(lambda: form([("down", None)] * 4 + [("enter", None), ("", "form-4-zone-picker")]))
page(lambda: form([*[(c, None) for c in "moe"], ("tab", None), *[(c, None) for c in "hunter2!"], ("tab", None),
                   *[(c, None) for c in "hunter2!"], ("tab", None), ("enter", None), ("enter", None),
                   ("tab", None), ("tab", None), ("tab", None), ("tab", None), ("enter", "form-5-confirm")]))
# every message, through its own code (checks, refuse, confirm, failed, first boot): one key = its picture
def checks(name, uefi=True, mib=30000, gpu="", ds=DISKS, net=None, dev=None):
    import io
    real = questions.os.path.isdir
    questions.os.path.isdir = lambda d: uefi if d == "/sys/firmware/efi" else real(d)
    questions.open = lambda *a, **k: io.StringIO(f"MemTotal: {mib * 1024} kB\n")
    questions.gpu_problem, questions.disks = lambda: gpu, lambda: ds
    questions.network_reason, questions.installed_disk = lambda: net, lambda: dev
    try:
        questions.checks(Shown([("", name)]))
    finally:
        questions.os.path.isdir = real
        del questions.open


page(lambda: checks("msg-a-uefi", uefi=False))
page(lambda: checks("msg-b-memory", mib=3000))
page(lambda: checks("msg-c-graphics", gpu="this PC has an NVIDIA card alone. fedokawaii is built on the open "
                                          "drivers of AMD and Intel."))
page(lambda: checks("msg-d-disk", ds=[("sda", "WD Blue SA510", 32017047552, "empty")]))
page(lambda: checks("msg-e-network", net="no cable: no wired network is connected. fedokawaii installs from "
                                         "the network, over a wire."))
page(lambda: checks("msg-f-installed", dev="/dev/nvme0n1p3"))


def confirm():
    f = questions.Form(Shown([("", "msg-g-confirm")]), DISKS, GEO)
    f.fields["disk"].value = f.disk_words(DISKS[0])
    f.confirm()


page(confirm)
page(lambda: questions.refuse(Shown([("", "msg-h-stick")]), "cross", "this stick is damaged",
                              "LiveOS/squashfs.img is not as it was written. no disk was touched. write it again."))
page(lambda: questions.refuse(Shown([("", "msg-i-mirrors")]), "ethernet", "no answer",
                              "no mirror of Fedora serves fedora-45 now. no disk was touched: start again in a while."))


def failed():
    import failed as fl
    fl.Screen, fl.stop_progress, fl.power_off = lambda: Shown([("", "msg-j-failed")]), lambda: None, console.power_off
    fl.ERASED = os.path.join(OUT, "erased")
    with open(fl.ERASED, "w", encoding="ascii") as f:
        f.write("nvme0n1")
    fl.reason = lambda: ["DNF error: Error in POSTIN scriptlet in rpm package kernel-core"]
    try:
        fl.main()
    finally:
        os.remove(fl.ERASED)


page(failed)


def first_boot(name, done):
    import first_boot as fb
    fb.phase_done, fb.clean_up, fb.restart = lambda: done, lambda: None, console.restart
    fb.stopped(Shown([("", name)]), ["12:04:31  ✔ fonts, icons, toolkit themes",
                                     "12:09:02  ✘ niri: the build failed (exit 2)"])


page(lambda: first_boot("msg-k-setup", False))
page(lambda: first_boot("msg-l-setup-done", True))

def progress(name, rows, lines, seconds):
    import progress as p
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", rows, COLS, 0, 0))
    term.resize(rows, COLS)
    term.reset()
    s = Shown()
    s._rows = rows
    st = p.State()
    for line in lines:
        st.read("INFO anaconda: " + line)
    top = p.top_of(s)
    head = top + s.head
    s.clear()
    s.crest(top)
    s.heading(head, "download", "installing the base system")
    p.stages(s, head + 2, st, 0)
    p.under(s, head + 8, st, seconds)
    shot(name)
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", ROWS, COLS, 0, 0))
    term.resize(ROWS, COLS)


PACKS = ["Downloading packages", "Downloading 1180 RPMs, 905.2 MiB / 905.2 MiB (100%) done.",
         "Installing mesa-dri-drivers-26.0.1-1.fc45.x86_64 (412/1180)"]
page(lambda: progress("progress-1", ROWS, ["Creating btrfs on /dev/nvme0n1p3"], 20))
page(lambda: progress("progress-2", ROWS, ["Downloading packages",
                                           "Downloading 1180 RPMs, 305.17 MiB / 905.2 MiB (33%) done."], 140))
page(lambda: progress("progress-3", ROWS, PACKS, 610))
page(lambda: progress("progress-4", ROWS, PACKS + ["Installing boot loader"], 1300))
page(lambda: progress("progress-5-small", 23, PACKS, 610))
