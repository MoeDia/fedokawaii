#!/usr/bin/env python3
"""tools/voice.py — the words the desktop shows, against the glossary (S206.3a): one word for one thing everywhere.

  python3 tools/voice.py            every shown string that uses a word the glossary says never to; exit 1 if one
  python3 tools/voice.py --dump     the shown strings it reads, FILE:LINE<TAB>TEXT (to see what it sees)
  python3 tools/voice.py --count W  how often each word of W (comma separated) is shown, and where

What is shown (the corpus): the string literals of the desktop's own programs — bin/kawa-*, the Python apps under
configs/home/.local/lib/fedokawaii/ (by Python's tokenizer), the shell ones by their quotes — that read as words
(two words or more, lower-case letters, no path, flag or code in them); the help sheet (keybinds.txt), whole
lines; the bar's tooltips (waybar's config). The glossary is docs/design-system.md §16's table: its first column
the word, its last the words never used for it (comma separated; a word in backticks).
"""
import io
import pathlib
import re
import sys
import tokenize

ROOT = pathlib.Path(__file__).resolve().parent.parent
DOC = ROOT / "docs/design-system.md"
HOME = ROOT / "configs/home"
APPS = HOME / ".local/lib/fedokawaii"
HELP = HOME / ".config/fedokawaii/keybinds.txt"
BAR = HOME / ".config/waybar/config.jsonc"

WORDY = re.compile(r"[a-z]{2,}[ ,:;.!?—–-]+[a-z]{2,}")
CODEY = re.compile(r"(^\s*-{1,2}[a-z])|(^/)|(\$\()|(\|\|)|(&&)|(\[\[)|(^\s*[a-z_]+=)|(%[-0-9.]*[sd]\b.*%)|(\\[nt].*\\[nt])"
                   r"|(^[a-z_]+\()|(\b(def|import|return|elif|lambda)\b)|(^#!)|(\bfi\b)|(\bdone\b;)|(\bthen\b)"
                   r"|(\.(sh|py|png|conf|toml|css|lua|txt|json|ini)\b)|(<[a-z]+>)|(\bjq\b)|(\bawk\b)|(\bsed\b)"
                   r"|(^\s*usage:)|(\w\.\w+\.\w)|(^\w+\.\w+$)|(\\b)|(\w=\w)|(\b(application|text|image)/\w)"
                   r"|(<[a-z]+[ />])")       # (a usage line, a dotted name, a regex: for code)


def shown(text):
    t = re.sub(r"\$\{?[A-Za-z_][A-Za-z_0-9]*(:[-+=?][^}]*)?\}?", " ", text)     # (a variable shows its value)
    return bool(WORDY.search(t)) and not CODEY.search(t)


def py_strings(path):
    try:
        toks = tokenize.generate_tokens(io.StringIO(path.read_text(errors="replace")).readline)
        for tok in toks:
            if tok.type == tokenize.STRING:
                body = re.sub(r"^[rbuRBUfF]*('''|\"\"\"|'|\")", "", tok.string)
                body = re.sub(r"('''|\"\"\"|'|\")$", "", body)
                if '"""' in tok.string[:4] or "'''" in tok.string[:4]:
                    continue                                           # (a docstring: for the reader of the code)
                yield tok.start[0], body
            elif hasattr(tokenize, "FSTRING_MIDDLE") and tok.type == tokenize.FSTRING_MIDDLE:
                yield tok.start[0], tok.string
    except (tokenize.TokenError, SyntaxError):
        return


def sh_strings(path):
    for n, line in enumerate(path.read_text(errors="replace").splitlines(), 1):
        code = line.split(" # ")[0] if not line.lstrip().startswith("#") else ""
        for m in re.finditer(r'"((?:[^"\\]|\\.)*)"|\'([^\']*)\'', code):
            yield n, m.group(1) if m.group(1) is not None else m.group(2)


def corpus():
    """(where, text) of every shown string."""
    out = []
    files = sorted(p for p in (ROOT / "bin").iterdir() if p.is_file())
    files += sorted(p for p in APPS.rglob("*.py") if "__pycache__" not in p.parts)
    for p in files:
        head = p.read_text(errors="replace")[:80]
        python = p.suffix == ".py" or "python" in head.split("\n")[0]
        for n, s in (py_strings(p) if python else sh_strings(p)):
            if shown(s):
                out.append((f"{p.relative_to(ROOT)}:{n}", s))
    for n, line in enumerate(HELP.read_text().splitlines(), 1):     # (what a key does; the keys are the keyboard's names)
        if line.strip() and not line.startswith("──") and len(line) > 24:
            out.append((f"{HELP.relative_to(ROOT)}:{n}", line[24:]))
    for n, line in enumerate(BAR.read_text().splitlines(), 1):
        m = re.search(r'"(tooltip-format[^"]*|format-[a-z-]+)"\s*:\s*"([^"]*)"', line)
        if m and shown(m.group(2)):
            out.append((f"{BAR.relative_to(ROOT)}:{n}", m.group(2)))
    return out


def glossary():
    """[(word, means, [never …])] from design-system.md §16's table."""
    text = DOC.read_text()
    sec = text.split("\n## 16.")[1].split("\n## ")[0]
    rows = []
    for line in sec.splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) != 3 or cells[0] in ("word", "") or set(cells[0]) <= set("-: "):
            continue
        never = [w.strip().strip("`") for w in re.findall(r"`([^`]+)`", cells[2])]
        rows.append((cells[0].strip("`*"), cells[1], never))
    return rows


# words that keep their capitals (§2: proper names keep theirs) — the names of things, people and keys
PROPER = re.compile(r"^(Fedora|Bluetooth|Firefox|Helium|Steam|Prowlarr|Prowlarr's|Jellyfin|PostgreSQL|GitHub|Open-Meteo|PNG|"
                    r"PDF|AES-256|Xournal\+\+|LG|Lua|Programming in Lua|Esc|Enter|Tab|Super|Ctrl|Shift|Alt|Print|"
                    r"Volume|Mute|Mic|Sleep|MediaBrowser|Okakura|SNAPSHOT|SELECT|META-INF|Content-Type|Timeout was|"
                    r"Signature Validation)(?!\w)")
READING = ("bin/kawa-learn", "kawa-chess/", "bin/kawa-cooler-test", "bin/dojo")   # (sentences: the lessons, a test's steps)


def capitals(words):
    """[(where, text)] of the shown labels that start with a capital: a word that is no proper name, in a string that
    is no sentence of the reading material (§2: words are lower case)."""
    out = []
    for where, s in words:
        t = s.strip()
        if t[:1].isupper() and not PROPER.match(t) and not any(r in where for r in READING):
            out.append((where, t))
    return out


def pattern(word):
    """the word whole, its space a space or a hyphen; in any case unless it is written with a capital (PIN, DND)."""
    return re.compile(r"(?<![\w-])" + re.escape(word).replace(r"\ ", r"[ -]") + r"(?![\w-])",
                      0 if any(c.isupper() for c in word) else re.I)


def main(argv):
    words = corpus()
    if "--dump" in argv:
        for where, s in words:
            print(f"{where}\t{s}")
        return 0
    if "--count" in argv:
        for w in argv[argv.index("--count") + 1].split(","):
            hits = [where for where, s in words if pattern(w).search(s)]
            print(f"{len(hits):4}  {w}  {' '.join(hits[:6])}")
        return 0
    bad = 0
    rows = glossary()
    for word, _means, never in rows:
        for nw in never:
            for where, s in words:
                if pattern(nw).search(s):
                    bad += 1
                    print(f"✘ {where}: '{nw}' (the glossary's word: '{word}')  {s.strip()}")
    for where, t in capitals(words):
        bad += 1
        print(f"✘ {where}: a capital (§2: words are lower case)  {t}")
    print(f"{len(words)} shown strings, {len(rows)} glossary words, {bad} off the glossary or capitalised")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
