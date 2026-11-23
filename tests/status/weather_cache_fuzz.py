#!/usr/bin/env python3
"""weather_cache_fuzz.py — kawa-weather's readers of what it keeps (S60.3): the forecast
(~/.cache/kawa-weather.json) and why the last fetch failed (kawa-weather.failed), over files of
every shape: missing, a folder, empty, noise, not UTF-8, cut off, JSON of another type, another
place, and the forecast with one field made odd (a huge or tiny number, a float or text code,
null, true, a date that is no date, arrays of other lengths, an offset of a year).
Run inside test_weather.sh's box (HOME, the stubs, MENU for fake_menu). The fetch is kept out:
this holds the cache's lock, so a background refresh gives up at once.
Checks, each mode: exit 0, nothing on stderr. The line: "ICON  CITY  T°  WORDS" for a forecast
that is good (by the rules below), else the city alone. The bar: JSON, its text ending in a
whole degree of at most two digits or "-°", the tooltip one line of text. The menu: the city's
heading, then at most 7 days "info ICON Ddd N FEEL T°" or one "off" row.
A good forecast: for this place, the temperature now a number under 1000° either way, its code a
WMO code, is_day 0 or 1, an offset of at most 18 h, 1+ dates, three arrays as long. A day is
shown when its three values are numbers, its temperatures under 1000° and its code a WMO code.
A failure prints the seed.

    python3 -B -I weather_cache_fuzz.py KAWA_WEATHER BASE_FORECAST DIR [--rounds N] [--seed S]"""
import argparse
import copy
import fcntl
import json
import os
import random
import re
import shutil
import subprocess
import sys

ap = argparse.ArgumentParser()
ap.add_argument("weather")
ap.add_argument("base")
ap.add_argument("dir")
ap.add_argument("--rounds", type=int, default=100)
ap.add_argument("--seed", type=int, default=None)
a = ap.parse_args()
HOME = os.environ["HOME"]
CACHE = os.path.join(os.environ.get("XDG_CACHE_HOME", HOME + "/.cache"), "kawa-weather.json")
FAILED = CACHE[:-5] + ".failed"
MENU = os.environ["MENU"]
CITY = "Sharjah"
PLACE = "25.35:55.40"
WMO = {0, 1, 2, 3, 45, 48, 51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82, 71, 73, 75, 77, 85, 86, 95, 96, 99}
FEEL = "freezing|cold|cool|mild|warm|hot|scorching"
base = json.load(open(a.base))
base["place"] = PLACE

ODD = [None, True, False, "33", "", [], {}, 1e300, -1e300, 1e17, -1e17, 2 ** 63, 99.4, 999.4, 999.5, -999.5, -999.6, 1000,
       100, -100, 0.5, 3.7, -0.4, 0, 45, 98, 100.0, 0.0, 1.0, 3.0, "2026-10-19", "x" * 300, "$(touch x)"]


def odd_value(r, v):
    if r.random() < .6:
        return r.choice(ODD)
    if isinstance(v, (int, float)) and not isinstance(v, bool):
        return v * r.choice([10 ** 6, -1, 1.5, 0])
    return r.choice(ODD)


def mutate(r, f):
    f = copy.deepcopy(f)
    for _ in range(r.choice([1, 1, 1, 2, 3])):
        try:
            change(r, f)
        except (KeyError, TypeError, IndexError, ValueError):
            pass                                  # (a part an earlier change took away)
    return f


def change(r, f):
    k = r.choice(["cur", "cur", "off", "place", "day", "day", "day", "time", "len", "drop"])
    if k == "cur":
        f["current"][r.choice(["temperature_2m", "weather_code", "is_day"])] = odd_value(r, 1)
    elif k == "off":
        f["utc_offset_seconds"] = r.choice([0, -43200, 50400, 64800, 64801, -64801, 10 ** 9, 31536000, 1.5, "4", None])
    elif k == "place":
        f["place"] = r.choice(["25.35:55.41", "", None, 25.35, "25.35:55.40 "])
    elif k == "day":
        arr = r.choice(["weather_code", "temperature_2m_mean", "apparent_temperature_mean"])
        i = r.randrange(len(f["daily"][arr]))
        f["daily"][arr][i] = odd_value(r, f["daily"][arr][i])
    elif k == "time":
        i = r.randrange(len(f["daily"]["time"]))
        f["daily"]["time"][i] = r.choice(["2026-13-45", "2026-02-30", "0000-00-00", "9999-12-31",
                                          "2026-1-1", "", None, 20261019, "2026-10-19T00:00"])
    elif k == "len":
        arr = r.choice(["time", "weather_code", "temperature_2m_mean", "apparent_temperature_mean"])
        f["daily"][arr] = f["daily"][arr][:r.randrange(len(f["daily"][arr]))]
    else:
        part = r.choice(["current", "daily", "utc_offset_seconds"])
        if r.random() < .5:
            f.pop(part, None)
        else:
            f[part] = r.choice([None, [], "x", 1])


def write_cache(r):
    for p in (CACHE, FAILED):
        if os.path.isdir(p) and not os.path.islink(p):
            shutil.rmtree(p)
        elif os.path.lexists(p):
            os.remove(p)
    shape = r.choice(["missing", "folder", "empty", "bytes", "latin", "cut", "other", "good", "good",
                      "odd", "odd", "odd", "odd", "odd", "huge"])
    data = None
    if shape == "folder":
        os.mkdir(CACHE)
    elif shape != "missing":
        if shape == "empty":
            data = b""
        elif shape == "bytes":
            data = bytes(r.randrange(256) for _ in range(r.randint(1, 200)))
        elif shape == "latin":
            data = json.dumps(dict(base, place=PLACE), ensure_ascii=False).replace("Asia", "Asi\udcff").encode("utf-8", "surrogateescape")
        elif shape == "cut":
            t = json.dumps(base)
            data = t[:r.randrange(len(t))].encode()
        elif shape == "other":
            data = json.dumps(r.choice([[base], "forecast", 33, None, {"place": PLACE}])).encode()
        elif shape == "huge":
            f = copy.deepcopy(base)
            f["daily"]["noise"] = ["x" * 1000] * 2000
            data = json.dumps(f).encode()
        else:
            data = json.dumps(base if shape == "good" else mutate(r, base)).encode()
        open(CACHE, "wb").write(data)
        if r.random() < .3:
            t = os.path.getmtime(CACHE) - r.choice([3601, 7200, 90000, 400000, -86400])
            os.utime(CACHE, (t, t))
    fshape = r.choice(["missing", "missing", "offline", "down", "folder", "noise", "long"])
    if fshape == "folder":
        os.mkdir(FAILED)
    elif fshape != "missing":
        text = {"offline": b"offline\n", "down": b"Open-Meteo down\n",
                "noise": bytes(r.randrange(256) for _ in range(r.randint(0, 80))),
                "long": b"y" * 100000 + b"\n"}[fshape]
        open(FAILED, "wb").write(text)
    return shape + "/" + fshape, data


def good(data):
    """the forecast's now, for this place (temp, code, day), or None; its shown days' count"""
    try:
        f = json.loads(data.decode("utf-8", "replace"))
    except (AttributeError, ValueError):
        return None

    def num(x):
        return isinstance(x, (int, float)) and not isinstance(x, bool)

    def deg_ok(x):
        return num(x) and -999.5 <= x < 999.5

    def code_ok(x):
        return num(x) and x in WMO

    try:
        c, d = f["current"], f["daily"]
        n = len(d["time"])
        if not (f.get("place") == PLACE and deg_ok(c["temperature_2m"]) and code_ok(c["weather_code"])
                and num(c["is_day"]) and c["is_day"] in (0, 1)
                and num(f["utc_offset_seconds"]) and abs(f["utc_offset_seconds"]) <= 64800
                and n >= 1 and all(isinstance(t, str) and re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", t) for t in d["time"])
                and all(isinstance(d[k], list) and len(d[k]) == n for k in ("weather_code", "temperature_2m_mean", "apparent_temperature_mean"))):
            return None
    except (KeyError, TypeError):
        return None
    return c


seed = a.seed if a.seed is not None else random.randrange(1 << 30)
r = random.Random(seed)
os.makedirs(a.dir, exist_ok=True)
os.makedirs(os.path.dirname(CACHE), exist_ok=True)
lock = open(CACHE + ".lock", "w")
fcntl.flock(lock, fcntl.LOCK_EX)
LINE = re.compile(r"\S+  %s  -?[0-9]{1,3}°  [a-z ,]+" % CITY)
INFO = re.compile(r"info\t\S+\t[a-z]{3} [0-9]{1,2}\t(%s)\t-?[0-9]{1,3}°" % FEEL)
bad = 0


def run(*args):
    return subprocess.run([a.weather, *args], capture_output=True, cwd=a.dir, timeout=20)


for i in range(a.rounds):
    shape, data = write_cache(r)
    shutil.rmtree(MENU, ignore_errors=True)
    os.makedirs(MENU)
    open(os.path.join(MENU, "answers"), "w").write("esc\n")
    now = good(data) if data is not None else None
    errs = []
    p = run()
    out = p.stdout.decode("utf-8", "replace")
    if p.returncode or p.stderr:
        errs.append("line: rc %d err %r" % (p.returncode, p.stderr[:300]))
    elif now is None and out != CITY + "\n":
        errs.append("line: no good forecast, yet %r" % out[:200])
    elif now is not None and now["weather_code"] in WMO and not LINE.fullmatch(out.rstrip("\n")):
        errs.append("line: %r" % out[:200])
    p = run("--bar")
    if p.returncode or p.stderr:
        errs.append("bar: rc %d err %r" % (p.returncode, p.stderr[:300]))
    else:
        try:
            b = json.loads(p.stdout)
            if not (re.search(r"(?:^|[^0-9-])-?[0-9]{1,3}°$|-°$", b["text"]) and "\n" not in b["tooltip"]
                    and len(b["tooltip"]) < 200 and isinstance(b["class"], list)):
                errs.append("bar: %r" % b)
        except (ValueError, KeyError, TypeError):
            errs.append("bar: no JSON %r" % p.stdout[:200])
    p = run("--menu")
    if p.returncode or p.stderr:
        errs.append("menu: rc %d err %r" % (p.returncode, p.stderr[:300]))
    else:
        try:
            rows = open(os.path.join(MENU, "rows.1"), encoding="utf-8", errors="replace").read().split("\n")[:-1]
        except OSError:
            rows = []
        if not rows or rows[0] != "part\t\t%s" % CITY.lower() and not re.fullmatch(r"part\t\S+\t%s" % CITY.lower(), rows[0]):   # (a menu: lower case)
            errs.append("menu: heading %r" % rows[:1])
        elif not (len(rows) == 2 and rows[1].startswith("off\t") and len(rows[1]) < 100
                  or 2 <= len(rows) <= 8 and all(INFO.fullmatch(x) for x in rows[1:])):
            errs.append("menu: rows %r" % rows[1:])
    if errs:
        bad += 1
        if bad <= 5:
            print("seed %d round %d: %s %r\n  %s" % (seed, i, shape, (data or b"")[:300], "\n  ".join(e[:400] for e in errs)))
if os.path.exists(os.path.join(a.dir, "x")):
    print("seed %d: a cache ran a command" % seed)
    bad += 1
print("weather_cache_fuzz: seed %d, %d rounds, %d failed" % (seed, a.rounds, bad))
sys.exit(1 if bad else 0)
