#!/usr/bin/env python3
"""tools/build-chess-men.py — the chess men from their silhouettes (art/chess-men.txt, 20 × 20): a 1 px outline
round each body (the air beside it, not across a corner: the corners come out round), the body's left edge
lit, its right edge and the base's last row shaded (no stair of shade on a slope), the rest its fill; every pixel doubled into the board's 40 × 40 grid.
Writes configs/home/.local/share/fedokawaii/chess/pieces.txt (o outline, f fill, l light, d shade: inks.txt w_X b_X).

  python3 -I tools/build-chess-men.py [OUT]
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
N = 20


def read(path):
    out, cur = {}, None
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("@"):
            cur = out.setdefault(line[1:].strip(), [])
        elif line.startswith("#") or not line or cur is None:
            continue
        else:
            cur.append(line)
    for k, rows in out.items():
        if len(rows) != N or any(len(r) != N for r in rows):
            raise SystemExit(f"chess-men.txt: {k} is not {N} × {N}")
    return out


def tones(rows):
    body = {(x, y) for y in range(N) for x in range(N) if rows[y][x] == "#"}
    line = {(x, y) for y in range(N) for x in range(N) if rows[y][x] == "o"}
    solid = body | line
    foot = max(y for _, y in body)
    out = [["."] * N for _ in range(N)]
    for y in range(N):
        for x in range(N):
            if (x, y) in line:
                out[y][x] = "o"
            elif (x, y) in body:
                if (x + 1, y) not in body or y == foot:
                    out[y][x] = "d"
                elif (x - 1, y) not in body:
                    out[y][x] = "l"
                else:
                    out[y][x] = "f"
            elif any((x + dx, y + dy) in solid for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out[y][x] = "o"
    return ["".join(r) for r in out]


def main(argv):
    out = pathlib.Path(argv[1]) if len(argv) > 1 else ROOT / "configs/home/.local/share/fedokawaii/chess/pieces.txt"
    men = read(ROOT / "art/chess-men.txt")
    lines = ["# the chess men, on a 40 x 40 grid: o outline, f fill, l its light, d its shade (inks.txt: w_X, b_X)."
             " tools/build-chess-men.py writes this from art/chess-men.txt (20 x 20, every pixel doubled); drawn at x1, x2, x3 only"]
    for k in "pnbrqk":
        lines.append(f"@{k}")
        for r in tones(men[k]):
            wide = "".join(c * 2 for c in r)
            lines += [wide, wide]
        lines.append("")
    out.write_text("\n".join(lines), encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
