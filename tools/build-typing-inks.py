#!/usr/bin/env python3
"""tools/build-typing-inks.py — what the typing app draws from, written into its folder:

    inks.txt    token, dark, light: the palette's tokens the app paints with (tools/wada-palette.py, the one truth)
    glyphs.txt  Sumi UI's letters as bitmaps (7 × 14): a key's legend is the desktop's own face

    python3 -I tools/build-typing-inks.py [--out DIR]
Needs Pillow.
"""
import importlib.util
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'configs/home/.local/lib/fedokawaii/kawatype')
TOKENS = ('ground', 'surface', 'key', 'edge', 'edge2', 'hi', 'lo', 'faint', 'muted', 'text', 'strong', 'accent', 'accent_hi',
          'accent_lo', 'accent_text', 'text_on_accent', 'lacquer', 'text_on_lacquer', 'lit', 'lit_text', 'asagi', 'flame',
          'gold', 'yellow', 'teal', 'paper_mark', 'paper_folder', 'paper_git', 'paper_time',
          'dash_mark', 'dash_folder', 'dash_git', 'dash_time', 'dash_thumb')
# the board's finger dashes (B4 G3-02): a mark, so 3 : 1 on the ground (design-system §1). Dark: the finger's paper
# (6.9-12.2); light: the paper toward a deep Wada ink of its own hue, by the least step that reaches 3 : 1.
DASH = {'dash_mark': ('paper_mark', 'Grenadine Pink', 'Vandyke Red'), 'dash_folder': ('paper_folder', 'Cream Yellow', 'Orange Citrine'),
        'dash_git': ('paper_git', 'Turquoise Green', 'Diamine Green'), 'dash_time': ('paper_time', 'Calamine Blue', 'Helvetia Blue'),
        'dash_thumb': ('gold', 'Isabella Color', 'Deep Slate Green')}


def palette():
    spec = importlib.util.spec_from_file_location('wada', os.path.join(ROOT, 'tools/wada-palette.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    p = m.palette()[0]
    for mood in p:      # (the little finger's paper: Wada's combination #300 has four, the prompt now wears three)
        p[mood]['paper_mark'] = m.w('Grenadine Pink')
    for t, (paper, a, b) in DASH.items():
        p['dark'][t] = p['dark'][paper]
        p['light'][t] = next(h for i in range(1, 101) if m.contrast(h := m.mix(a, b, i / 100), p['light']['ground']) >= 3)
    return p


def write_inks():
    p = palette()
    with open(os.path.join(OUT, 'inks.txt'), 'w') as f:
        f.write('# written by tools/build-typing-inks.py from tools/wada-palette.py: token dark light\n')
        for t in TOKENS:
            f.write(f'{t} {p["dark"][t]} {p["light"][t]}\n')
        f.write(f'paper_ink {p["dark"]["lo"]} {p["light"]["strong"]}\n')   # (the ink on the four papers: foot's colour 30)


def write_glyphs():
    font = ImageFont.truetype(os.path.join(ROOT, 'configs/setup/fonts/SumiUI.ttf'), 14)
    with open(os.path.join(OUT, 'glyphs.txt'), 'w') as f:
        f.write('# written by tools/build-typing-inks.py: Sumi UI at 14 px, ASCII; the code, then 14 rows of 7 bits in hex\n')
        for c in [*range(33, 127), ord('·'), ord('↵')]:
            im = Image.new('1', (7, 14), 0)
            ImageDraw.Draw(im).text((0, 0), chr(c), fill=1, font=font)
            f.write(f'{c} ' + ''.join(f'{sum(im.getpixel((x, y)) << (6 - x) for x in range(7)):02x}' for y in range(14)) + '\n')


def main():
    global OUT
    if '--out' in sys.argv:
        OUT = sys.argv[sys.argv.index('--out') + 1]
    write_inks()
    write_glyphs()
    return 0


if __name__ == '__main__':
    sys.exit(main())
