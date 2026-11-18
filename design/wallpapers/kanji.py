"""One kanji, 灯 (a lamp, a light), as the wallpaper: the 16 px dot-font glyph, each dot a 24 px square, centred."""
import sys
from PIL import Image, ImageDraw, ImageFont
font,out=sys.argv[1],sys.argv[2]; CH="灯"; S=24
f=ImageFont.truetype(font,16); g=Image.new('1',(24,28),0); d=ImageDraw.Draw(g); d.fontmode='1'; d.text((4,4),CH,font=f,fill=1)
bb=g.getbbox(); g=g.crop(bb); print(bb, [''.join('#' if g.getpixel((x,y)) else '.' for x in range(g.width)) for y in range(g.height)])
for name,bg,ink in (('day',(241,235,215),(200,64,28)),('night',(16,14,13),(231,207,161))):
    im=Image.new('RGB',(1920,1080),bg); dr=ImageDraw.Draw(im); x0=(1920-g.width*S)//2; y0=(1080-g.height*S)//2
    for y in range(g.height):
        for x in range(g.width):
            if g.getpixel((x,y)): dr.rectangle([x0+x*S,y0+y*S,x0+x*S+S-1,y0+y*S+S-1],fill=ink)
    im.save(f'{out}/kanji-{name}.png')
a=Image.open(f'{out}/kanji-day.png'); b=Image.open(f'{out}/kanji-night.png'); s=Image.new('RGB',(1920,540)); s.paste(a.resize((960,540)),(0,0)); s.paste(b.resize((960,540)),(960,0)); s.save(f'{out}/chk3.png')
