#!/usr/bin/env python3
"""make-books.py DIR — four small PDFs with a drawn cover and twelve ruled pages (the books figure's stand-ins)."""
import glob
import sys

from PIL import Image, ImageDraw, ImageFont

out = sys.argv[1]
f = glob.glob('/usr/share/fonts/**/DejaVuSans-Bold.ttf', recursive=True)[0]
ft, fs = ImageFont.truetype(f, 44), ImageFont.truetype(f, 26)
books = [("Pragmatic\nProgrammer", (40, 60, 90)), ("Hagakure", (110, 30, 30)), ("Haskell\nBook", (60, 40, 90)), ("Hokusai\nPrints", (30, 80, 90))]
for t, c in books:
    pages = []
    for i in range(12):
        im = Image.new('RGB', (600, 800), c if i == 0 else (245, 240, 225))
        d = ImageDraw.Draw(im)
        if i == 0:
            d.rectangle((30, 30, 570, 770), outline=(230, 200, 120), width=4)
            d.multiline_text((300, 330), t, font=ft, fill=(240, 225, 170), anchor='mm', align='center')
            d.text((300, 700), "fedokawaii library", font=fs, fill=(240, 225, 170), anchor='mm')
        else:
            for y in range(80, 720, 28):
                d.line((60, y, 540, y), fill=(60, 60, 60), width=3)
            d.text((300, 770), str(i), font=fs, fill=(60, 60, 60), anchor='mm')
        pages.append(im)
    pages[0].save(f"{out}/{t.replace(chr(10), '-')}.pdf", save_all=True, append_images=pages[1:])
