import math, random
from PIL import Image
from lock_mock_hh import W,H,th,pick,mix,scene_1x,rr_inside,finish,GOLD,RED,INK
K={ # 7x7 katakana for the signs
'カ':["..#....","#######","..#...#","..#...#",".#....#",".#...#.","#..##.."],
'ラ':[".#####.",".......","#######","......#",".....#.","....#..","..##..."],
'オ':["....#..","#######","...##..","..#.#..",".#..#..","#...#..","..##..."],
'ケ':[".#.....",".######","#...#..","....#..","...#...","..#....",".#....."],
'ー':[".......",".......",".......","#######",".......",".......","......."],
'メ':[".....#.",".....#.",".#..#..","..##...","..##...",".#..#..","#......"],
'ン':["#......",".#....#","......#",".....#.","....#..","..##...","##....."],
'湯':["#.#####","..#...#","#.#####",".......","#######","#.#.#.#","..#.#.#"],
}
K['バ']=[".#..#.#",".#..#..",".#..#..","#....#.","#....#.","#.....#","......."]
A={'dark':dict(sky=[(6,6,16),(10,10,24),(16,14,32)],wallL=[(14,12,22),(20,17,30),(28,24,40),(38,32,52)],wallR=[(16,12,20),(22,17,28),(30,24,38),(40,32,50)],
         ground=[(8,8,14),(12,12,20),(18,18,28)],rain=(110,120,170),rain2=(70,76,120),win=(255,196,110),winoff=(30,28,44),
         neonA=(255,70,140),neonB=(80,220,255),neonC=(255,190,60),lantern=[(120,20,16),(200,44,30),(255,110,70),(255,200,150)],
         vend=[(30,40,60),(170,220,255),(240,250,255)],noren=(30,40,80),norenTxt=(240,236,220),wire=(4,4,8),glowk=0.9,cat=(6,6,10),cateye=(220,240,120),puddle=0.85),
   'light':dict(sky=[(150,160,174),(170,178,190),(190,196,204)],wallL=[(120,104,96),(146,128,116),(172,154,140),(196,180,164)],wallR=[(96,108,118),(118,130,140),(142,154,162),(168,178,184)],
         ground=[(84,88,98),(100,104,114),(120,124,132)],rain=(220,228,236),rain2=(176,184,196),win=(214,222,226),winoff=(88,96,108),
         neonA=(170,90,120),neonB=(90,140,160),neonC=(170,140,80),lantern=[(110,26,20),(170,46,32),(208,80,56),(236,150,120)],
         vend=[(60,74,96),(200,220,236),(236,244,250)],noren=(40,56,96),norenTxt=(236,232,220),wire=(40,42,50),glowk=0.25,cat=(30,30,36),cateye=(200,210,120),puddle=0.6)}
def alley(mode):
    p=A[mode]; im=Image.new('RGB',(W,H)); px=im.load(); rnd=random.Random(21)
    def put(x,y,c):
        if 0<=x<W and 0<=y<H: px[x,y]=c
    def rect(x0,y0,x1,y1,c):
        for y in range(max(0,y0),min(H,y1)):
            for x in range(max(0,x0),min(W,x1)): px[x,y]=c
    def glow(cx,cy,rad,col,k):
        for y in range(cy-rad,cy+rad+1):
            for x in range(cx-rad,cx+rad+1):
                d=math.hypot(x-cx,y-cy)/rad
                if d<1 and 0<=x<W and 0<=y<H and th(x,y)<(1-d)*k: px[x,y]=mix(px[x,y],col,0.35)
    # sky slot and the two facades
    for y in range(H):
        for x in range(W): px[x,y]=pick(p['sky'],y/60*2,x,y)
    GY=292                                             # where the walls meet the wet street
    for y in range(0,GY):
        for x in range(0,226):
            v=1.6+((x%40)<1)*-1+((y%22)<1)*-0.6-(x/226)*0.6
            px[x,y]=pick(p['wallL'],v,x,y)
        for x in range(414,W):
            v=1.6+(((x-414)%38)<1)*-1+((y%24)<1)*-0.6-((W-x)/226)*0.5
            px[x,y]=pick(p['wallR'],v,x,y)
    for x in range(226,414):                          # far end of the alley (mostly behind the device)
        for y in range(40,GY): px[x,y]=pick(p['wallL'],0.6+(y%9==0)*0.4,x,y)
    # windows: some lit, some dark, with blinds
    for (x0,y0) in [(14,30),(60,30),(106,30),(14,92),(106,92),(436,26),(486,26),(536,26),(586,26),(486,86),(586,86)]:
        lit=rnd.random()<0.6 if mode=='dark' else True
        rect(x0,y0,x0+30,y0+36,p['win'] if lit else p['winoff'])
        for k in range(4): rect(x0,y0+3+k*9,x0+30,y0+4+k*9,mix(p['win'] if lit else p['winoff'],(0,0,0),0.35))
        rect(x0-2,y0+36,x0+32,y0+38,p['wallL'][3] if x0<300 else p['wallR'][3])
        if lit and mode=='dark': glow(x0+15,y0+18,30,p['win'],0.25)
    # left: a vertical neon karaoke sign, an AC unit, pipes, a vending machine
    sx,sy=168,40
    rect(sx-3,sy-3,sx+15,sy+4*10+6,(10,8,14) if mode=='dark' else (60,60,70))
    if mode=='dark': glow(sx+6,sy+22,46,p['neonA'],0.6)
    for i,ch in enumerate("カラオケ"):
        for j,row in enumerate(K[ch]):
            for k_,b in enumerate(row):
                if b=='#': put(sx+k_,sy+i*10+j,p['neonA'] if mode=='dark' else mix(p['neonA'],(255,255,255),0.2))
    rect(150,128,186,150,p['wallL'][3]); 
    for k in range(8): rect(152+k*4,131,154+k*4,147,p['wallL'][1])
    for y in range(0,GY): put(196,y,p['wallL'][0]); put(197,y,p['wallL'][3])
    vx,vy=40,212                                         # vending machine
    rect(vx-2,vy-2,vx+52,GY,p['vend'][0])
    rect(vx+4,vy+6,vx+46,vy+40,p['vend'][1])
    for r_ in range(3):
        for c_ in range(5):
            col=[p['neonA'],p['neonB'],p['neonC'],(120,220,120),(240,240,240)][(r_+c_)%5]
            rect(vx+7+c_*8,vy+9+r_*10,vx+12+c_*8,vy+16+r_*10,col)
    rect(vx+4,vy+48,vx+30,vy+56,p['vend'][2]); rect(vx+36,vy+48,vx+46,vy+70,(20,20,26))
    if mode=='dark': glow(vx+25,vy+30,60,p['vend'][1],0.45)
    # right: a ramen shop with a noren curtain, a lit sign and a pair of red lanterns
    rx=468; rect(rx,186,rx+120,192,(20,14,12) if mode=='dark' else (70,60,56))
    rect(rx+4,150,rx+116,184,(26,18,14) if mode=='dark' else (90,74,64))
    for i,ch in enumerate("ラーメン"):
        for j,row in enumerate(K[ch]):
            for k_,b in enumerate(row):
                if b=='#':
                    for a in range(2):
                        for bb in range(2): put(rx+14+i*24+k_*2+a,156+j*2+bb,p['neonC'] if mode=='dark' else (240,226,180))
    if mode=='dark': glow(rx+60,166,64,p['neonC'],0.5)
    for k in range(5):                                  # noren panels with a split between each
        x0=rx+6+k*22
        for y in range(192,232):
            for x in range(x0,x0+20): px[x,y]=pick([mix(p['noren'],(0,0,0),0.3),p['noren']],1.2-(y-192)/60+(0.4 if x==x0 else 0),x,y)
    for j,row in enumerate(K['湯']):
        for k_,b in enumerate(row):
            if b=='#': put(rx+53+k_,206+j,p['norenTxt'])
    rect(rx+4,232,rx+116,GY,(10,8,8) if mode=='dark' else (60,52,48))
    if mode=='dark':
        for y in range(234,GY):
            for x in range(rx+8,rx+112):
                if th(x,y)<0.35: px[x,y]=mix(px[x,y],(255,170,90),0.35)
    def lantern(cx,cy):
        put(cx,cy-12,p['wire']); put(cx,cy-11,p['wire'])
        for yy in range(-9,10):
            w_=int(7*math.sqrt(max(0,1-(yy/10)**2)))
            for xx in range(-w_,w_+1):
                v=2.6-abs(xx)/7*1.6-(0.6 if yy%4==0 else 0)
                put(cx+xx,cy+yy,pick(p['lantern'],v,cx+xx,cy+yy))
        for xx in range(-4,5): put(cx+xx,cy-10,(10,8,8)); put(cx+xx,cy+10,(10,8,8))
        if mode=='dark': glow(cx,cy,26,p['lantern'][2],0.5)
    for cx in (rx-14,rx+134): lantern(cx,170)

    # a cyan bar sign high on the right, balconies on the left, a fan unit, pipes, laundry, plants, steam
    bx_,by_=618,30
    rect(bx_-3,by_-3,bx_+11,by_+26,(8,10,16) if mode=='dark' else (64,70,80))
    if mode=='dark': glow(bx_+4,by_+10,36,p['neonB'],0.55)
    for i,ch in enumerate("バー"):
        for j,row in enumerate(K[ch]):
            for k_,b in enumerate(row):
                if b=='#': put(bx_+k_,by_+i*11+j,p['neonB'] if mode=='dark' else mix(p['neonB'],(255,255,255),0.3))
    for (x0,y0) in [(10,74),(56,74),(102,74),(10,136),(102,136)]:     # balconies with railings
        rect(x0-4,y0,x0+38,y0+2,p['wallL'][0])
        for k in range(0,42,4): rect(x0-4+k,y0-10,x0-3+k,y0,p['wallL'][0])
        rect(x0-4,y0-11,x0+38,y0-10,p['wallL'][0])
    ux,uy=520,118                                                       # outdoor fan unit
    rect(ux,uy,ux+30,uy+22,p['wallR'][3]); rect(ux+1,uy+1,ux+29,uy+2,mix(p['wallR'][3],(255,255,255),0.3))
    for yy in range(-8,9):
        for xx in range(-8,9):
            if xx*xx+yy*yy<=64: put(ux+11+xx,uy+11+yy,p['wallR'][0] if (xx*xx+yy*yy>36 or (xx+yy)%3==0) else p['wallR'][2])
    for x in (ux+24,ux+26): rect(x,uy+4,x+1,uy+18,p['wallR'][1])
    for y in range(uy+22,GY): put(ux+6,y,p['wallR'][0]); put(ux+7,y,p['wallR'][2])
    for x in range(0,226,1):                                             # a laundry line between the buildings
        y=int(58+6*(1-((x-113)/113)**2)); put(x,y,p['wire'])
    for (lx_,col) in [(40,(200,70,60)),(76,(230,230,220)),(150,(70,110,170))]:
        y=int(58+6*(1-((lx_-113)/113)**2))+1
        rect(lx_,y,lx_+14,y+12,mix(col,(0,0,0),0.55) if mode=='dark' else col); rect(lx_-3,y,lx_+17,y+4,mix(col,(0,0,0),0.55) if mode=='dark' else col)
    for (px_,py_) in [(rx-6,GY-10),(rx+116,GY-12)]:                      # potted plants by the shop door
        rect(px_,py_+6,px_+10,py_+12,(120,60,40) if mode=='light' else (50,26,20))
        for yy in range(-6,7):
            for xx in range(-7,8):
                if xx*xx/49+yy*yy/36<=1 and th(px_+5+xx,py_+yy)<0.8: put(px_+5+xx,py_+yy,pick([(20,60,30),(40,100,50),(70,140,70)],1.6-yy/6,px_+5+xx,py_+yy) if mode=='light' else pick([(10,26,16),(18,44,26),(30,64,40)],1.4-yy/6,px_+5+xx,py_+yy))
    for k in range(26):                                                  # steam from the shop's vent
        x=rx+100+int(4*math.sin(k*0.5)); y=148-k*2
        if th(x,y)<0.6: put(x,y,(150,150,170) if mode=='dark' else (236,236,240)); put(x+1,y-1,(120,120,140) if mode=='dark' else (220,222,228))
    # overhead: power lines and a string of small lanterns across the alley
    for (y0,sag) in [(14,10),(20,14),(9,6)]:
        for x in range(W):
            y=int(y0+sag*(1-((x-320)/320)**2)); put(x,y,p['wire'])
    for k in range(9):
        x=36+k*70; y=int(30+10*(1-((x-320)/320)**2))
        for yy in range(4):
            for xx in range(-2,3): put(x+xx,y+yy,p['lantern'][2] if yy in (1,2) else p['lantern'][1])
        if mode=='dark': glow(x,y+2,10,p['lantern'][2],0.5)
    # a crow on the wire, a cat on the step by the ramen shop
    for (a,b) in [(0,0),(1,0),(2,0),(1,-1),(2,-1),(3,-1),(3,0),(4,1),(-1,1)]: put(560+a,21+b,p['wire'])
    cx,cy=rx+128,GY-6
    for (a,b) in [(0,0),(1,0),(2,0),(3,0),(0,-1),(1,-1),(2,-1),(3,-1),(0,-2),(1,-2),(2,-2),(3,-2),(1,-3),(2,-3),(0,-4),(3,-4),(4,0),(5,-1),(6,-2),(6,-3)]: put(cx+a,cy+b,p['cat'])
    put(cx+1,cy-3,p['cateye']); put(cx+2,cy-3,p['cateye'])
    # the wet street: reflections of everything above, broken by ripples, and puddles that mirror sharply
    for y in range(GY,H):
        d=y-GY
        for x in range(W):
            base=pick(p['ground'],1.2-(d/60)+(0.5 if (x+3*y)%23==0 else 0),x,y)
            src_y=GY-1-int(d*1.4)-int(2*math.sin(x*0.7+y*0.9))
            if 0<=src_y<GY:
                refl=px[x,src_y]; k=p['puddle']*(0.5 if th(x,y)<0.5 else 0.25)
                inpud=((x-110)/70)**2+((y-330)/14)**2<1 or ((x-530)/80)**2+((y-322)/12)**2<1
                if inpud: k=p['puddle']
                px[x,y]=mix(base,refl,k)
            else: px[x,y]=base
    # rain: long faint streaks behind, short bright ones in front, splashes on the street
    for _ in range(420):
        x,y=rnd.randrange(W),rnd.randrange(H); L=rnd.choice([3,4,5]); c=p['rain'] if rnd.random()<0.25 else p['rain2']
        for k in range(L): put(x-k//3,y+k,c)
    for (cx_,cy_) in [(96,330),(132,334),(512,320),(556,326),(590,318)]:
        for a in range(0,360,30): put(cx_+int(4*math.cos(math.radians(a))),cy_+int(1.5*math.sin(math.radians(a))),p['rain'])
    for _ in range(80):
        x,y=rnd.randrange(W),rnd.randrange(GY+2,H); put(x-1,y,p['rain']); put(x+1,y,p['rain']); put(x,y-1,p['rain2'])
    return im
def clear_device(im,mode,scr):
    """An original handheld in see-through 90s plastic: the board, chips, screws and cables show through."""
    px=im.load(); DW,DH=216,322; X0=(W-DW)//2; Y0=(H-DH)//2; X1,Y1=X0+DW,Y0+DH; R=10
    tint=(30,26,40) if mode=='dark' else (196,224,238); alpha=0.34 if mode=='dark' else 0.38
    rim=(255,120,190) if mode=='dark' else (240,252,255)
    # drop shadow
    for y in range(Y0,Y1+14):
        for x in range(X0,X1+12):
            for (ox,oy,a) in [(4,6,1.0),(8,10,0.66),(11,13,0.33)]:
                if rr_inside(x-ox,y-oy,X0,Y0,X1,Y1,R) and not rr_inside(x,y,X0,Y0,X1,Y1,R):
                    if th(x,y)<a: px[x,y]=mix(px[x,y],(0,0,0),0.5)
                    break
    inside=Image.new('RGB',(DW,DH),(0,0,0)); ip=inside.load(); rnd0=random.Random(4)
    def irect(x0,y0,x1,y1,c):
        for y in range(max(0,y0),min(DH,y1)):
            for x in range(max(0,x0),min(DW,x1)): ip[x,y]=c
    # what is inside: a dark chassis, the green board with copper traces, chips, caps, the speaker, screws, cables
    for y in range(DH):
        for x in range(DW): ip[x,y]=(26,24,30) if mode=='dark' else (70,74,86)
    irect(10,206,DW-10,DH-10,(20,98,58))
    for k in range(40): ip[rnd0.randrange(14,DW-14),rnd0.randrange(212,DH-14)]=(230,236,232)   # silkscreen dots
    rnd=random.Random(9)
    for k in range(60):                                    # traces
        x,y=rnd.randrange(14,DW-14),rnd.randrange(210,DH-14); L=rnd.randrange(8,40); hor=rnd.random()<0.6
        for t in range(L):
            xx,yy=(x+t,y) if hor else (x,y+t)
            if 12<xx<DW-12 and 208<yy<DH-12: ip[xx,yy]=(52,140,76)
        ip[x,y]=(214,176,90)
    def chip(x0,y0,w_,h_,legs=True):
        irect(x0,y0,x0+w_,y0+h_,(16,16,18)); irect(x0+1,y0+1,x0+w_-1,y0+2,(44,44,50))
        ip[x0+2,y0+h_-3]=(90,90,96)
        if legs:
            for k in range(1,w_,2): ip[x0+k,y0-1]=(190,190,196); ip[x0+k,y0+h_]=(190,190,196)
            for k in range(1,h_,2): ip[x0-1,y0+k]=(190,190,196); ip[x0+w_,y0+k]=(190,190,196)
    chip(90,232,30,30); chip(132,236,18,14); chip(132,256,18,10)
    irect(70,276,84,281,(200,200,206)); irect(71,277,83,280,(150,150,158))                 # crystal
    for (x,y,c) in [(64,232,(40,60,140)),(70,232,(40,60,140)),(160,280,(20,20,24)),(166,280,(20,20,24)),(104,272,(40,60,140))]:
        irect(x,y,x+5,y+5,c); ip[x+1,y+1]=(220,220,230)
    for (cx,cy) in [(50,250)]:                              # D-pad contact pads under the pad
        for (a,b) in [(0,-16),(0,16),(-16,0),(16,0)]:
            for yy in range(-4,5):
                for xx in range(-4,5):
                    if xx*xx+yy*yy<=16: ip[cx+a+xx,cy+b+yy]=(206,170,84) if (xx+yy)%3 else (240,210,130)
    for (cx,cy) in [(DW-74,244),(DW-38,244)]:              # button contacts
        for yy in range(-7,8):
            for xx in range(-7,8):
                if xx*xx+yy*yy<=49 and (xx*xx+yy*yy>25 or (xx+yy)%2==0): ip[cx+xx,cy+yy]=(206,170,84)
    scx,scy=DW-46,DH-40                                     # the speaker behind the holes
    for yy in range(-17,18):
        for xx in range(-17,18):
            d=math.hypot(xx,yy)
            if d<=17: ip[scx+xx,scy+yy]=(170,170,178) if d>14 else (40,40,46) if d>6 else (110,110,118)
    for x in range(30,DW-30,3):                             # cartridge connector pins along the top
        irect(x,4,x+2,12,(214,176,90))
    irect(DW//2-20,196,DW//2+20,214,(198,110,40))           # the LCD's orange ribbon cable
    for x in range(DW//2-18,DW//2+18,3): irect(x,198,x+1,214,(230,150,70))
    irect(16,286,46,306,(40,40,44)); irect(17,287,45,289,(80,80,86))                          # the link port block
    # put it all together: the inside through tinted plastic, thick bright edges, gloss, opaque parts on top
    for y in range(DH):
        for x in range(DW):
            X,Y=X0+x,Y0+y
            if not rr_inside(X,Y,X0,Y0,X1,Y1,R): continue
            c=mix(ip[x,y],tint,alpha)
            edge=min(x,y,DW-1-x,DH-1-y)
            if edge==0: c=mix(tint,(0,0,0),0.5)
            elif edge<=2: c=mix(c,(rim if x<DW//2 else ((255,190,90) if mode=='dark' else rim)),0.5 if (x<=2 or y<=2 or x>=DW-3) else 0.2)
            elif edge<=5 and th(X,Y)<0.4: c=mix(c,tint,0.5)
            v=(x+y*0.5)
            if 40<v<58 or 300<v<312:
                if th(X,Y)<0.5: c=mix(c,(255,255,255),0.18)
            px[X,Y]=c
    for (sx_,sy_) in [(12,14),(DW-13,14),(12,DH-14),(DW-13,DH-14),(DW//2,DH-16),(DW//2,200)]:   # screws
        X,Y=X0+sx_,Y0+sy_
        for yy in range(-3,4):
            for xx in range(-3,4):
                if xx*xx+yy*yy<=10: px[X+xx,Y+yy]=pick([(90,90,98),(150,150,158),(200,200,208),(236,236,242)],2.4-(xx+yy)/4,X+xx,Y+yy)
        for k in (-2,-1,0,1,2): px[X+k,Y]=(60,60,66); px[X,Y+k]=(60,60,66)
    # the bezel (opaque smoked glass) with the gold line, the LCD, the label
    bx0,by0,bx1,by1=X0+15,Y0+18,X1-15,Y0+18+184
    for y in range(by0,by1):
        for x in range(bx0,bx1):
            if rr_inside(x,y,bx0,by0,bx1,by1,6):
                v=2.0-((y-by0)/(by1-by0))*0.8+(1.2 if (y-by0<=1 or x-bx0<=1) else 0)-(1.0 if (by1-1-y<=1 or bx1-1-x<=1) else 0)
                px[x,y]=pick(INK,v,x,y)
    sx0,sy0=X0+(DW-160)//2,by0+13
    for x in range(sx0-5,sx0+165):
        px[x,sy0-5]=GOLD[3]; px[x,sy0+148]=GOLD[2]
    for y in range(sy0-5,sy0+149): px[sx0-5,y]=GOLD[3]; px[sx0+164,y]=GOLD[2]
    for y in range(sy0-2,sy0+146):
        for x in range(sx0-2,sx0+162): px[x,y]=INK[0]
    im.paste(scr,(sx0,sy0))
    F={'E':["111","100","110","100","111"],'N':["101","111","111","111","101"]}
    x=sx0+1
    for ch in "EN":
        for j,row in enumerate(F[ch]):
            for i,b in enumerate(row):
                if b=='1': px[x+i,sy0+152+j]=INK[4]
        x+=4
    s0x,s0y=sx0+152,sy0+151
    for yy in range(7):
        for xx in range(8): px[s0x+xx,s0y+yy]=RED[3]
    for (a,b) in [(1,1),(2,1),(3,1),(4,1),(5,1),(6,1),(2,3),(3,3),(4,3),(5,3),(2,4),(2,5),(5,4),(5,5),(0,0),(7,0)]: px[s0x+a,s0y+b]=(250,236,214)
    # opaque controls: black D-pad, red buttons (also see-through, a little), grey rubber keys, the lamp
    cy=by1+46; dx,dy=X0+50,cy-2; A_,L_=7,21
    for yy in range(-L_,L_+1):
        for xx in range(-L_,L_+1):
            if (abs(xx)<=A_ and abs(yy)<=L_) or (abs(yy)<=A_ and abs(xx)<=L_):
                px[dx+xx+1,dy+yy+2]=mix(px[dx+xx+1,dy+yy+2],(0,0,0),0.6)
    for yy in range(-L_,L_+1):
        for xx in range(-L_,L_+1):
            if (abs(xx)<=A_ and abs(yy)<=L_) or (abs(yy)<=A_ and abs(xx)<=L_):
                edge=(abs(xx)==A_ and abs(yy)>A_) or (abs(yy)==A_ and abs(xx)>A_) or abs(xx)==L_ or abs(yy)==L_
                v=2.0-(xx+yy)/(2*L_)*1.2
                if edge: v=0.6 if (xx>0 or yy>0) else 3.4
                if math.hypot(xx,yy)<5: v=1.4+(xx+yy)/10
                px[dx+xx,dy+yy]=pick(INK,v,dx+xx,dy+yy)
    for (ax,ay) in [(0,-1),(0,1),(-1,0),(1,0)]:
        for k in range(3):
            for w_ in range(-k,k+1):
                px[dx+ax*(L_-4-k)+(w_ if ax==0 else 0),dy+ay*(L_-4-k)+(w_ if ay==0 else 0)]=INK[3]
    for bxx in [X1-74,X1-38]:
        byy=cy-8
        for yy in range(-13,14):
            for xx in range(-13,14):
                d=math.hypot(xx,yy)
                if d<=12.6:
                    v=3.2-math.hypot(xx+4,yy+5)/13*2.6
                    if d>11.4: v=0.4 if xx+yy>0 else 1.8
                    px[bxx+xx,byy+yy]=pick(RED,v,bxx+xx,byy+yy)
        for (a,b) in [(-5,-7),(-4,-7),(-6,-6),(-5,-6),(-6,-5)]: px[bxx+a,byy+b]=RED[5]
    for kx in [X0+86,X0+116]:
        ky=Y1-46
        for yy in range(-3,4):
            for xx in range(-11,12):
                if abs(xx)<=8 or (abs(xx)-8)**2+yy*yy<=9: px[kx+xx,ky+yy]=pick([(60,60,66),(96,96,104),(130,130,140)],2.0-yy/3,kx+xx,ky+yy)
    spx,spy=X1-46,Y1-40
    holes=[(0,0)]
    for k in range(5):
        a=-math.pi/2+k*2*math.pi/5
        for rr in (6,11,15): holes.append((round(math.cos(a)*rr),round(math.sin(a)*rr)))
        b=a+math.pi/5; holes.append((round(math.cos(b)*8),round(math.sin(b)*8)))
    for (a,b) in holes:
        for (u,v_) in [(0,0),(1,0),(0,1),(1,1)]: px[spx+a+u,spy+b+v_]=(10,10,12)
    lx,ly=X1-34,Y0+14
    for (a,b,c) in [(0,0,RED[5]),(1,0,RED[3]),(0,1,RED[3]),(1,1,RED[2]),(-1,0,RED[1]),(2,0,RED[1]),(0,-1,RED[1]),(0,2,RED[1])]: px[lx+a,ly+b]=c
    return sx0,sy0,bx0,by0,bx1,by1
def render(mode,src,out):
    im=alley(mode); g=clear_device(im,mode,scene_1x(src))
    big=im.resize((1920,1080),Image.NEAREST); finish(big,*g); big.save(out)
if __name__=='__main__':
    render('dark','../final/media/LK2-dark.png','al-dark.png'); render('light','../final/media/LK2-light.png','al-light.png')
