"""iso/screens/failed.py — the kickstart's %onerror, and what runs in place of Anaconda's second copy
(--if-unfinished: nothing, when %post has finished and the reboot is on its way): what failed, in our
screen, its own words."""
import fcntl
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from console import WIDTH, Screen, message_page, power_off, stop_progress, wrap  # noqa: E402

# (fk-post.log: %post's own, in the installed system; s66c2: post.sh's exit was on no page, the last key import was)
LOGS = ("/tmp/fk-pre.log", "/mnt/sysimage/var/log/fk-post.log", "/tmp/anaconda.log", "/tmp/packaging.log",
        "/tmp/storage.log", "/tmp/program.log")
ERASED = "/tmp/fk-disk-erased"     # (questions.py: the disk it erased)
PACKAGING = ["/tmp/packaging.log"] + sorted(glob.glob("/tmp/dnf*.log"))
# (the lines about keys and signatures, which name the key's URL and the package; s66c2: "Failed to import the GPG key" alone said neither)
CLUE = re.compile(r"gpg|pgp|\bkeys?\b|signature", re.I)
SERIAL = "/dev/ttyS0"              # (a VM's serial log, or a cable: the full tail, where a screen has no room)


def reason():
    """The last errors the installer logged, without their prefixes: the words someone can search for."""
    found = []
    for path in LOGS:
        try:
            with open(path, encoding="utf-8", errors="replace") as f:
                for line in f:
                    if re.search(r"\b(ERR|ERROR|CRIT|CRITICAL)\b|^post\.sh: ", line):
                        found.append(re.sub(r"^[0-9:,]+ \w+ [\w.]+: ?", "", line.strip()))
        except OSError:
            pass
    return found[-3:]


def tail(path, n):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return [line.rstrip() for line in f.readlines()[-n:]]
    except OSError:
        return []


def clues(said):
    """The packaging logs' last lines about a key or a signature that reason() has not said, without their prefixes."""
    found = []
    for path in PACKAGING:
        found += [re.sub(r"^[0-9:,]+ \w+ [\w.]+: ?", "", line) for line in tail(path, 400) if CLUE.search(line)]
    return [c for c in found if c not in said][-3:]


def fit(text):
    """wrap(), and a word wider than the page (a URL) cut into the page's width: no ellipsis."""
    out = []
    for line in wrap(text):
        while len(line) > WIDTH:
            out.append(line[:WIDTH])
            line = line[WIDTH:]
        out.append(line)
    return out


def to_serial(lines):
    """Everything the page holds and the logs' last lines, to the first serial port, when there is one."""
    try:
        fd = os.open(SERIAL, os.O_WRONLY | os.O_NOCTTY | os.O_NONBLOCK)
    except OSError:
        return
    out = ["", "fedokawaii: the install failed"] + lines
    for path in dict.fromkeys(LOGS + tuple(PACKAGING)):
        out += [f"--- {path}"] + tail(path, 40)
    # (opened without blocking, for a port with nobody on it; written blocking: s66c2 run 7's tail was cut after two logs)
    fcntl.fcntl(fd, fcntl.F_SETFL, fcntl.fcntl(fd, fcntl.F_GETFL) & ~os.O_NONBLOCK)
    data = ("\r\n".join(out) + "\r\n").encode("utf-8", "replace")
    try:
        while data:
            data = data[os.write(fd, data):]
    except OSError:
        pass
    os.close(fd)


def main():
    if "--if-unfinished" in sys.argv and os.path.exists("/tmp/fk-post-done"):
        return
    stop_progress()
    s = Screen()
    try:
        with open(ERASED, encoding="ascii") as f:
            what = f"{f.read().strip()} was erased and holds a part of it; nothing else on this PC was changed."
    except OSError:
        what = "no disk was touched."
    lines = wrap(f"the installation stopped. {what} start again from the stick.")
    why, more, said = [], [], reason()
    for r in said:
        why += fit(r)
    for c in clues(said):
        more += fit(c)
    to_serial(why + more)
    if why:
        lines += [""] + why[:8]
    if more:
        lines += [""] + more[:6]
    message_page(s, "cross", "the install failed", lines, [("any key", "turns the PC off")])
    while s.key(None) is None:
        pass
    power_off()


if __name__ == "__main__":
    main()
