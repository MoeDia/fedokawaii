#!/usr/bin/env python3
"""tests/static/flagaudit.py — every flag our shell passes to another program, checked against
that program's own documentation as installed here (S60.2; docs/research/ai-failure-modes.md:
a flag written from memory that the program never had, or lost in an update).

    python3 -B flagaudit.py REPO [FILE…]     one line per flag the program does not document;
                                            exit 1 when there is one (no FILE: the repo's shell
                                            files and the configs' shell, deps.snippets)

A flag is a literal word before the program's "--": --long (its =value cut off) or a single
-x. Bundled short flags (-fsS) and words built at run time are left out. The documentation is
`man PROG` (and `man PROG-SUB` for git/dnf/… sub-commands) and, when the man page lacks the
flag, `PROG --help` / `PROG -h` run fenced: no display, no D-Bus, an empty runtime dir, stdin
/dev/null, 3 s. Never run: the programs in NEVER_RUN (man only). Our own programs (bin/,
the kawa-* family), programs not installed here and the waivers in flagaudit.waive (PROG
FLAG reason) are skipped; `-v` prints those too.
"""
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import deps      # noqa: E402  (shell_files, helper_funcs)
import shcmds    # noqa: E402

# programs whose --help is never run, whatever they promise (man page only)
NEVER_RUN = set("""reboot poweroff shutdown halt kill pkill killall rm dd mkfs wipefs sgdisk parted
sudo runuser pkexec doas gtklock swaylock systemd-run grim wtype wl-copy wl-paste ydotool
notify-send mpv cvlc openrgb liquidctl""".split())
# programs with sub-commands: PROG SUB --help and man PROG-SUB
SUBCMD = set("""git dnf dnf5 systemctl journalctl loginctl busctl nmcli flatpak podman wpctl
rpm-ostree firewall-cmd gh bootctl kernel-install resolvectl timedatectl hostnamectl
localectl coredumpctl udevadm machinectl ip btrfs restic zoxide ya""".split())
# interpreters: a word after the script is the script's
INTERP = set("bash sh dash python3 python lua perl".split())
# PROG SUB TARGET …: what follows TARGET is another program's (podman exec NAME CMD …)
STOP_AFTER = {("podman", "exec"), ("podman", "run"), ("ya", "emit-to"), ("ya", "emit")}
# the flag after which the rest runs as another program (find -exec, wl-paste --watch)
HANDS_ON = {"find": ("-exec", "-execdir", "-ok", "-okdir"), "wl-paste": ("--watch", "-w")}
FLAG = re.compile(r"^(--[A-Za-z0-9][\w-]*)(=.*)?$|^(-[A-Za-z])$")    # (-1: tail's old count)


def files_of(repo):
    out = deps.shell_files(repo)
    out += sorted(repo.glob("*.sh")) + sorted((repo / "lib").rglob("*.sh"))
    return [(str(f.relative_to(repo)), f.read_text(errors="replace"), 1) for f in out if f.is_file()]


def pieces(repo):
    """(where, text, line): the shell files and the shell the configs hand to sh (deps.snippets)."""
    return files_of(repo) + [(where, text, line) for _, where, text, line in deps.snippets(repo)]


def uses(repo, items):
    """[(where, prog, sub, flag)] for every literal flag in ITEMS ((where, text, line))."""
    own = {f.name for f in (repo / "bin").iterdir()} | {"fedokawaii"}
    funcs = deps.helper_funcs(repo)
    out = []
    for where, text, first in items:
        sink = shcmds.Sink()
        sink.funcs = funcs | shcmds.funcs_of(text)
        shcmds.run_string(text, sink, first)
        for line, name, lits in sink.argv:
            if name in own or name.startswith("kawa-") or "/" in name:
                continue
            toks = [shcmds.Tok("w", x or "", x, line) for x in lits]
            k = shcmds.after_wrapper(name, toks)
            mine = lits if k is None else lits[:k]
            words = [x for x in mine if x and not x.startswith("-")]
            sub = (" ".join(words[:2]) or None) if name in SUBCMD else None
            past = 0
            for a in mine:
                if a == "--" or a in HANDS_ON.get(name, ()):
                    break
                if not (a or "").startswith("-"):
                    if name in INTERP:
                        break
                    if (name, words[0] if words else None) in STOP_AFTER:
                        past += 1
                        if past > 2:
                            break
                m = FLAG.match(a or "")
                if m:
                    out.append((f"{where}:{line}", name, sub, m.group(1) or m.group(3)))
    return out


def fenced(argv, home):
    env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "HOME": home, "LANG": "C",
           "XDG_RUNTIME_DIR": home, "DBUS_SESSION_BUS_ADDRESS": "unix:path=/nonexistent",
           "MANWIDTH": "200", "COLUMNS": "200", "NO_COLOR": "1", "PAGER": "cat", "SYSTEMD_PAGER": ""}
    try:
        r = subprocess.run(argv, env=env, cwd=home, stdin=subprocess.DEVNULL, capture_output=True,
                           timeout=3, start_new_session=True)
        return (r.stdout + r.stderr).decode(errors="replace")
    except (OSError, subprocess.TimeoutExpired):
        return ""


class Docs:
    def __init__(self, home):
        self.home, self.cache = home, {}

    def text(self, key, argv):
        if key not in self.cache:
            t = fenced(argv, self.home)
            # man pages: hyphens may come as U+2010/U+2212, words hyphenated over a line end
            self.cache[key] = re.sub(r"[‐‑−]", "-", re.sub(r"\x08.", "", t))
        return self.cache[key]

    def documents(self, prog, sub, flag):
        pat = re.compile(r"(?<![\w-])" + re.escape(flag) + r"(?![\w-])")
        subs = sub.split() if sub else []
        tries = [("man", "-".join([prog] + subs[:n])) for n in range(len(subs) + 1)]
        if prog not in NEVER_RUN:
            tries += [("run", prog, "--help"), ("run", prog, "-h"), ("run", prog, "--help-all")]
            tries += [("run", prog, *subs[:n], "--help") for n in range(1, len(subs) + 1)]
        for t in tries:
            argv = ["man", "-P", "cat", t[1]] if t[0] == "man" else list(t[1:])
            if pat.search(self.text(t, argv)):
                return True
        return False


def main(argv):
    verbose = argv[:1] == ["-v"]
    argv = argv[1:] if verbose else argv
    repo = pathlib.Path(argv[0]).resolve()
    items = [(f, pathlib.Path(f).read_text(errors="replace"), 1) for f in argv[1:]] or pieces(repo)
    waive = {}
    wf = pathlib.Path(__file__).with_name("flagaudit.waive")
    for ln in wf.read_text().splitlines() if wf.exists() else ():
        if ln.strip() and not ln.startswith("#"):
            p, fl, why = (ln.split(None, 2) + [""])[:3]
            waive[(p, fl)] = why
    bad, ok = [], {}
    with tempfile.TemporaryDirectory() as home:
        docs = Docs(home)
        for where, prog, sub, flag in uses(repo, items):
            if (prog, flag) in waive:
                verbose and print(f"waived\t{where}\t{prog} {flag}\t{waive[(prog, flag)]}")
                continue
            if not shutil.which(prog):
                verbose and print(f"absent\t{where}\t{prog} {flag}")
                continue
            if (prog, sub, flag) not in ok:
                ok[(prog, sub, flag)] = docs.documents(prog, sub, flag)
            if not ok[(prog, sub, flag)]:
                bad.append(f"{where}\t{prog}{' ' + sub if sub else ''} {flag}: not in its man page or --help")
    for b in bad:
        print(b)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main(sys.argv[1:])
