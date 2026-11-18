"""Two wallpapers, one picture: a disc over still water. 320 x 180 art pixels, shown 6x."""
import random, sys
from PIL import Image
W,H,S=320,180,6; HOR=116; CX,CY,R=160,70,26
PAL=dict(day=dict(sky=(241,235,215),disc=(206,72,30),water=(18,38,37),refl=(206,72,30),line=(18,38,37),star=None),
         night=dict(sky=(12,18,24),disc=(231,207,161),water=(6,9,12),refl=(231,207,161),line=(6,9,12),star=(74,96,100)))
def make(k):
    P=PAL[k]; im=Image.new('RGB',(W,H),P['sky']); px=im.load(); rs=random.Random(5)
    if P['star']:
        n=0
        while n<16:
            x,y=rs.randrange(6,W-6),rs.randrange(8,HOR-14)
            if (x-CX)**2+(y-CY)**2<(R+12)**2: continue
            px[x,y]=P['star']; n+=1
    for y in range(CY-R,CY+R+1):
        for x in range(CX-R,CX+R+1):
            if (x-CX)**2+(y-CY)**2<=R*R+R*0.8: px[x,y]=P['disc']
    for y in range(HOR,H):
        for x in range(W): px[x,y]=P['water']
    # the disc's mirror: whole strokes that shorten and thin out with distance
    d=2; rows=[]
    for on,off in ((3,1),(3,1),(2,1),(2,2),(2,2),(1,2),(1,3),(1,3),(1,4),(1,5),(1,6),(1,7)):
        rows+=[(q,on) for q in range(d,d+on)]; d+=on+off
    for q,_ in rows:
        y=HOR+q
        if y>=H: break
        half=round(R*(1-q/74)); off=((q*7)%5)-2
        for x in range(CX-half+off,CX+half+off+1): px[x,y]=P['refl']
    return im
out=sys.argv[1]
for k in ('day','night'):
    im=make(k); im.save(f'{out}/still-water-{k}-320x180.png'); im.resize((W*S,H*S),Image.NEAREST).save(f'{out}/still-water-{k}.png')
a=Image.open(f'{out}/still-water-day.png'); b=Image.open(f'{out}/still-water-night.png'); s=Image.new('RGB',(1920,540)); s.paste(a.resize((960,540)),(0,0)); s.paste(b.resize((960,540)),(960,0)); s.save(f'{out}/chk2.png')
