#!/usr/bin/env bash
# tests/static/test_keycaps.sh — every keycap's ink centred in its frame (S246.2): the writers' tiles for every key the desktop
# names, measured pixel by pixel (tools/keycap-centre.py): left and right equal or the spare pixel on the right, above and
# below the same with the spare below; screen.sh's screen_tile and keytile.py make the same cells; the finder sees a
# tile drawn off centre.
. "$(dirname "$0")/../lib/harness.sh"
sandbox

case_ "the finder: a tile drawn off centre is a miss"
out=$(python3 -I "$REPO/tools/keycap-centre.py" --self 2>&1); rc=$?
eq "$rc" 0 "$out"
has "$out" "keycap-centre: 1 keycaps, 0 miss"

case_ "every key's tile: centred left-right and above-below, the same cells from bash and python"
out=$(python3 -I "$REPO/tools/keycap-centre.py" --corpus 2>&1); rc=$?
eq "$rc" 0 "$(grep MISS <<<"$out" | head -5)"
has "$out" " 0 miss(es)"

case_ "keytile.tsv is what tools/build-icons.py makes of Sumi UI and the panels' pictures"
cp "$REPO/configs/home/.config/fedokawaii/keytile.tsv" "$TMP/was"
python3 -I -c '
import importlib.util, sys, pathlib
spec = importlib.util.spec_from_file_location("bi", sys.argv[1]); bi = importlib.util.module_from_spec(spec); spec.loader.exec_module(bi)
bi.write_keytile(pathlib.Path(sys.argv[2]))' "$REPO/tools/build-icons.py" "$TMP/now"
cmp -s "$TMP/was" "$TMP/now" && _ok || _no "keytile.tsv is not what build-icons.py writes"
done_
