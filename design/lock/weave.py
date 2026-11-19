import random
from PIL import Image, ImageDraw
import marks as M
import barfinal as bf
from barfinal import DK, LT, OUT
def weave(dark,seed=2,w=640,h=360):
    """one even texture, a fine weave: each thread a hair lighter or darker, warp and weft alternating"""
    rs=random.Random(seed); base=(18,16,15) if dark else (241,235,215); k=1 if dark else -1
    row=[rs.choice((0,0,1,2,3))*k for _ in range(h)]; col=[rs.choice((0,0,1,2,3))*k for _ in range(w)]
    im=Image.new('RGB',(w,h)); px=im.load()
    for y in range(h):
        for x in range(w):
            a=row[y] if (x+y)%2==0 else col[x]
            px[x,y]=tuple(max(0,min(255,v+a)) for v in base)
    return im.resize((1920,1080),Image.NEAREST)
M.W2.paper=lambda dark: weave(dark)
for th,n in ((DK,'dark'),(LT,'light')):
    im=M.lock(th,'petal',6); im.save(OUT+f'LOCK4-{n}.png'); im.crop((660,400,1260,700)).resize((1800,900),Image.NEAREST).save(OUT+f'LOCK4-{n}-zoom.png')
