import math, random
from PIL import Image
W,H=640,360            # logical pixels; every one is 3x3 on a 1920x1080 screen
B4=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
def th(x,y): return (B4[y%4][x%4]+0.5)/16
def pick(ramp,v,x,y):
    i=int(math.floor(v+th(x,y)-0.5)); return ramp[max(0,min(len(ramp)-1,i))]
def mix(a,b,t): return tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))
GREEN=[(15,56,15),(48,98,48),(139,172,15),(155,188,15)]
def lum(c): return 0.299*c[0]+0.587*c[1]+0.114*c[2]
def scene_1x(src):
    s=Image.open(src).convert('RGB').crop((425,207,855,593)); out=Image.new('RGB',(160,144))
    for j in range(144):
        for i in range(160):
            L=lum(s.getpixel((min(429,int((i+0.5)*430/160)),min(385,int((j+0.5)*386/144)))))
            out.putpixel((i,j),GREEN[0 if L<40 else 1 if L<100 else 2 if L<190 else 3])
    return out
# ---------------------------------------------------------------- palettes
PAL={
'dark':dict(
  sky=[(7,9,24),(10,14,34),(15,20,46),(22,26,60),(32,32,74),(46,40,86)],
  star=[(120,130,180),(190,200,240),(244,246,255)],
  moon=[(96,96,104),(150,148,140),(204,200,176),(238,234,206),(254,252,236)], halo=(30,34,72),
  fuji=[(26,28,60),(34,36,74),(44,46,88)], snow=[(84,90,128),(124,130,170),(168,174,206)],
  far=[(20,22,50),(26,28,60)], mid=[(15,16,38),(20,22,48)], near=[(9,10,24),(13,14,32)],
  mist=(52,56,104), pine=(7,8,20), pagoda=(8,8,22), lit=(240,178,84), glow=(84,58,40),
  body=[(18,17,21),(28,27,32),(40,38,45),(54,52,60),(72,70,80),(98,96,108)], rim=(70,80,130),
  bezel=[(6,6,8),(12,12,15),(20,20,25),(32,32,40),(48,48,58)],
  shadow_k=0.45),
'light':dict(
  sky=[(150,190,220),(170,204,228),(190,216,232),(208,226,234),(224,232,234),(238,236,226)],
  star=None, sun=[(255,206,110),(255,226,150),(255,244,206),(255,252,236)], halo=(246,236,206),
  cloud=[(176,192,214),(204,216,232),(228,234,242),(248,250,252)],
  fuji=[(112,136,166),(128,152,180),(146,168,194)], snow=[(206,216,232),(232,238,246),(250,252,255)],
  far=[(132,156,172),(146,168,182)], mid=[(100,128,140),(114,140,150)], near=[(70,96,104),(82,108,116)],
  mist=(226,234,238), pine=(52,76,84), pagoda=(58,70,80), lit=(196,64,40), glow=None,
  body=[(132,124,108),(164,156,138),(196,189,170),(220,214,198),(236,232,220),(250,248,242)], rim=(255,236,200),
  bezel=[(22,22,26),(32,32,38),(44,44,52),(60,60,70),(80,80,92)],
  shadow_k=0.72),
}
GOLD=[(70,48,18),(112,78,30),(160,118,48),(206,162,76),(242,210,134)]
RED=[(70,12,10),(112,24,16),(160,40,28),(200,66,46),(232,114,88),(252,190,164)]
INK=[(6,6,8),(14,14,17),(24,24,29),(38,38,46),(58,58,70)]
# ---------------------------------------------------------------- background
def background(mode):
    p=PAL[mode]; im=Image.new('RGB',(W,H)); px=im.load(); rnd=random.Random(11)
    n=len(p['sky'])-1
    for y in range(H):
        for x in range(W): px[x,y]=pick(p['sky'],(y/(H*0.78))*n,x,y)
    def disc(cx,cy,R,fn):
        for yy in range(-R,R+1):
            for xx in range(-R,R+1):
                if xx*xx+yy*yy<=R*R: fn(cx+xx,cy+yy,xx,yy)
    if mode=='dark':
        for _ in range(260):                                # stars, three brightnesses, denser near the top
            x,y=rnd.randrange(W),int(rnd.random()**1.6*H*0.62); b=rnd.random()
            px[x,y]=p['star'][0 if b<0.6 else 1 if b<0.92 else 2]
            if b>0.97:                                     # a few bright ones get a cross glint
                for dx,dy in [(1,0),(-1,0),(0,1),(0,-1)]: px[x+dx,y+dy]=p['star'][0]
        for i in range(W):                                 # a faint milky band, dithered
            for j in range(-10,11):
                x=i; y=int(30+i*0.12+j+6*math.sin(i/40))
                if 0<=y<H and th(x,y)<0.10*(1-abs(j)/11): px[x,y]=mix(px[x,y],(60,64,112),0.45)
        cx,cy,R=520,62,17                                  # moon (here a waxing gibbous; the build uses tonight's real phase)
        disc(cx,cy,R+9,lambda x,y,a,b: px.__setitem__((x,y),mix(px[x,y],p['halo'],0.5)) if th(x,y)<0.5 else None)
        def moonpx(x,y,a,b):
            lit=(a+6)**2*0.55+b*b<= (R+2)**2 if a<-4 else True
            d=(-(a)*0.35-(b)*0.45)/R+2.6
            c=pick(p['moon'],d,x,y) if lit else p['moon'][0]
            px[x,y]=c
        disc(cx,cy,R,moonpx)
        for (a,b,rr) in [(-7,-2,4),(3,-9,2),(7,5,3),(-1,8,2),(10,-3,1),(-9,7,1)]:     # maria and craters, irregular
            disc(cx+a,cy+b,rr,lambda x,y,u,v: px.__setitem__((x,y),p['moon'][2] if u+v<0 else p['moon'][1]))
    else:
        cx,cy,R=512,58,15
        disc(cx,cy,R+14,lambda x,y,a,b: px.__setitem__((x,y),mix(px[x,y],p['halo'],0.55)) if th(x,y)<0.6-0.4*math.hypot(a,b)/(R+14) else None)
        disc(cx,cy,R,lambda x,y,a,b: px.__setitem__((x,y),pick(p['sun'],3.4-math.hypot(a+4,b+4)/R*2.2,x,y)))
        def cloud(x0,y0,blobs):
            for (a,b,rr) in blobs:
                for yy in range(-rr,rr+1):
                    for xx in range(-rr,rr+1):
                        if xx*xx+yy*yy<=rr*rr and y0+b+yy<y0+6:
                            x,y=x0+a+xx,y0+b+yy; v=3.2-(yy+rr)/(2*rr)*2.4-(0.4 if xx>0 else 0)
                            px[x,y]=pick(p['cloud'],v,x,y)
        cloud(70,70,[(0,0,10),(12,-6,13),(28,-2,11),(40,2,8),(-12,3,7)])
        cloud(150,40,[(0,0,6),(9,-4,8),(19,0,6)])
        cloud(560,104,[(0,0,8),(11,-5,10),(24,-1,8),(33,2,5)])
        for (bx,by) in [(118,92),(126,88),(133,95),(470,70)]:              # birds
            for k in range(3): px[bx-k,by-k//2]=p['pine']; px[bx+k,by-k//2]=p['pine']
    def ridge(base,amp,fr,ph,cols,soft=0):
        for x in range(W):
            top=int(base-amp*math.sin(x*fr+ph)-amp*0.45*math.sin(x*fr*2.3+ph*1.9)-amp*0.2*math.sin(x*fr*5.1+ph))
            for y in range(max(0,top),H): px[x,y]=pick(cols,1.0-(y-top)/40+(0.3 if (x+y)%7==0 else 0),x,y) if soft else cols[0]
        return lambda x: int(base-amp*math.sin(x*fr+ph)-amp*0.45*math.sin(x*fr*2.3+ph*1.9)-amp*0.2*math.sin(x*fr*5.1+ph))
    # Mount Fuji, far right, with a snow cap shaded from the light side
    fx,ftop=520,150
    for y in range(ftop,H):
        half=int((y-ftop)*1.9+6)
        for x in range(fx-half,fx+half+1):
            if 0<=x<W:
                if y<ftop+22+3*math.sin(x/3):
                    px[x,y]=pick(p['snow'],2.4 if x<fx else 1.0+(fx+half-x)/half*0.6,x,y)
                else: px[x,y]=pick(p['fuji'],1.6 if x<fx else 0.6,x,y)
    def mist(y0,y1,k):
        for y in range(y0,y1):
            for x in range(W):
                if th(x,y)<k*(1-abs((y-(y0+y1)/2)/((y1-y0)/2))): px[x,y]=mix(px[x,y],p['mist'],0.55)
    mist(205,235,0.55)
    fr_far=ridge(236,14,0.02,0.7,p['far'])
    mist(240,262,0.45)
    fr_mid=ridge(262,12,0.03,2.1,p['mid'])
    # a pagoda on the left hill, a lantern lit at night
    gx=118; gy=fr_mid(gx)-2
    for t,(w_,h_) in enumerate([(30,8),(24,8),(18,8)]):
        y0=gy-12-t*13
        for x in range(gx-w_//2,gx+w_//2+1): px[x,y0]=p['pagoda']; px[x,y0+1]=p['pagoda']
        px[gx-w_//2-1,y0-1]=p['pagoda']; px[gx+w_//2+1,y0-1]=p['pagoda']   # upturned eaves
        for y in range(y0+2,y0+12):
            for x in range(gx-w_//2+5,gx+w_//2-4): px[x,y]=p['pagoda']
        if mode=='dark':
            for x in range(gx-3,gx+4,3): px[x,y0+6]=p['lit']
    for y in range(gy-58,gy-48): px[gx,y]=p['pagoda']
    def pine(x,base,h_,col):
        for k in range(h_):
            w_=max(0,int((k%6)*0.6+k*0.25))
            for xx in range(x-w_,x+w_+1):
                if 0<=xx<W and 0<=base-h_+k<H: px[xx,base-h_+k]=col
        if 0<=x<W and 0<=base<H: px[x,base]=col
    for x in range(8,214,7):
        if abs(x-gx)>22: pine(x,fr_mid(x)+2,12+int(6*math.sin(x*1.7)),p['pine'])
    for x in range(430,636,8): pine(x,fr_mid(x)+2,10+int(6*math.sin(x*2.3)),p['pine'])
    mist(268,290,0.35)
    fr_near=ridge(300,10,0.05,4.0,p['near'])
    for x in range(2,640,5): pine(x,fr_near(x)+4,16+int(8*math.sin(x*0.9)),p['pine'] if mode=='light' else (4,5,12))
    if mode=='dark':                                         # a few fireflies over the near hill
        for (x,y) in [(60,286),(96,292),(150,282),(520,288),(580,280),(604,294)]: px[x,y]=(214,226,120)
    return im
# ---------------------------------------------------------------- the handheld
def rr_inside(x,y,x0,y0,x1,y1,R):
    if x<x0 or x>=x1 or y<y0 or y>=y1: return False
    cx=min(max(x,x0+R),x1-1-R); cy=min(max(y,y0+R),y1-1-R)
    return (x-cx)**2+(y-cy)**2<=R*R+R*0.6
def device(im,mode,scr):
    p=PAL[mode]; px=im.load()
    DW,DH=216,322; X0=(W-DW)//2; Y0=(H-DH)//2; X1,Y1=X0+DW,Y0+DH; R=9
    # soft drop shadow, three steps, down and right
    for y in range(Y0,Y1+14):
        for x in range(X0,X1+12):
            for k,(ox,oy,a) in enumerate([(4,6,1.0),(8,10,0.66),(11,13,0.33)]):
                if rr_inside(x-ox,y-oy,X0,Y0,X1,Y1,R) and not rr_inside(x,y,X0,Y0,X1,Y1,R):
                    if th(x,y)<a: px[x,y]=mix(px[x,y],(0,0,0),1-p['shadow_k'])
                    break
    ramp=p['body']
    rnd=random.Random(5)
    for y in range(Y0,Y1):
        for x in range(X0,X1):
            if not rr_inside(x,y,X0,Y0,X1,Y1,R): continue
            # light from the top left, a soft vertical falloff, bevels on every edge
            v=3.0-((x-X0)/DW)*0.7-((y-Y0)/DH)*0.9
            dl=x-X0; dt=y-Y0; dr=X1-1-x; db=Y1-1-y
            if min(dl,dt,dr,db)==0: v=-1
            elif dt<=2 or dl<=2: v+=1.4
            elif dr<=2 or db<=2: v-=1.3
            if rnd.random()<0.04: v+=rnd.choice([-0.5,0.5])          # moulded-plastic speckle
            px[x,y]=pick(ramp,v,x,y)
            if dr==3 and mode=='dark' and th(x,y)<0.5: px[x,y]=mix(px[x,y],p['rim'],0.35)   # sky rim light
    # parting seam, inset all round
    for x in range(X0+R,X1-R): px[x,Y0+7]=ramp[1]; px[x,Y0+8]=ramp[4]
    # gold kanagu corner fittings with rivets
    for (cx,cy,sx,sy) in [(X0,Y0,1,1),(X1-1,Y0,-1,1),(X0,Y1-1,1,-1),(X1-1,Y1-1,-1,-1)]:
        for i in range(3,17):
            for j in range(3,6):
                for (a,b) in [(i,j),(j,i)]:
                    x,y=cx+sx*a,cy+sy*b; v=3.2 if (b==3 or a==3) else 2.0 if (b==5 or a==5) else 2.6
                    px[x,y]=pick(GOLD,v-(0.0 if sx>0 and sy>0 else 0.6),x,y)
        for (a,b) in [(4,4),(14,4),(4,14)]:
            x,y=cx+sx*a,cy+sy*b; px[x,y]=GOLD[4]; px[x+sx,y+sy]=GOLD[1]
    # power slider on the top edge, and the lamp
    for x in range(X0+30,X0+52):
        px[x,Y0-2]=INK[1]; px[x,Y0-1]=INK[2]
    for x in range(X0+34,X0+40): px[x,Y0-3]=INK[3]; px[x,Y0-2]=INK[3]
    lx,ly=X1-34,Y0+14
    for (a,b,c) in [(0,0,RED[4]),(1,0,RED[3]),(0,1,RED[3]),(1,1,RED[2]),(-1,0,RED[1]),(2,0,RED[1]),(0,-1,RED[1]),(0,2,RED[1])]: px[lx+a,ly+b]=c
    px[lx,ly]=RED[5]
    # side volume wheel on the right edge
    for y in range(Y0+120,Y0+150):
        px[X1,y]=INK[2 if y%2 else 3]; px[X1+1,y]=INK[1 if y%2 else 2]
    # bezel: near-black glass frame, bevelled, a fine gold maki-e inlay round the screen
    bx0,by0,bx1,by1=X0+15,Y0+18,X1-15,Y0+18+184
    for y in range(by0,by1):
        for x in range(bx0,bx1):
            if not rr_inside(x,y,bx0,by0,bx1,by1,6): continue
            v=2.0-((y-by0)/(by1-by0))*0.8
            if y-by0<=1 or x-bx0<=1: v+=1.2
            if by1-1-y<=1 or bx1-1-x<=1: v-=1.0
            px[x,y]=pick(p['bezel'],v,x,y)
    sx0,sy0=X0+(DW-160)//2,by0+13
    for x in range(sx0-6,sx0+166):
        for y in (sy0-6,sy0+149):
            px[x,y]=pick(GOLD,2.6 if y<sy0 else 1.8,x,y)
    for y in range(sy0-6,sy0+150):
        for x in (sx0-6,sx0+165): px[x,y]=pick(GOLD,2.6 if x<sx0 else 1.8,x,y)
    for (cx,cy) in [(sx0-6,sy0-6),(sx0+165,sy0-6),(sx0-6,sy0+149),(sx0+165,sy0+149)]:    # little inlay flourishes
        for (a,b) in [(-1,-1),(1,1),(-1,1),(1,-1)]: px[cx+a,cy+b]=GOLD[3]
    for y in range(sy0-2,sy0+146):                              # the recess round the LCD
        for x in range(sx0-2,sx0+162): px[x,y]=INK[0]
    im.paste(scr,(sx0,sy0))
    # under the screen: keyboard layout (EN) and the torii seal
    F={'E':["111","100","110","100","111"],'N':["101","111","111","111","101"]}
    x=sx0+1; y=sy0+152
    for ch in "EN":
        for j,row in enumerate(F[ch]):
            for i,b in enumerate(row):
                if b=='1': px[x+i,y+j]=p['bezel'][4] if mode=='dark' else (150,150,162)
        x+=4
    s0x,s0y=sx0+152,sy0+151
    for yy in range(7):
        for xx in range(8): px[s0x+xx,s0y+yy]=RED[3]
    for (a,b) in [(1,1),(2,1),(3,1),(4,1),(5,1),(6,1),(2,3),(3,3),(4,3),(5,3),(2,4),(2,5),(5,4),(5,5),(0,0),(7,0)]: px[s0x+a,s0y+b]=(250,236,214)
    for x in range(X0+12,X1-12): px[x,by1+10]=ramp[1]; px[x,by1+11]=ramp[4]
    # controls
    cy=Y0+18+184+46
    def well(cx,cy,R_,deep):
        for yy in range(-R_,R_+1):
            for xx in range(-R_,R_+1):
                d=math.hypot(xx,yy)
                if d<=R_:
                    x,y=cx+xx,cy+yy; v=1.0-(0.6 if (xx+yy)<0 else -0.4)*(d/R_)
                    px[x,y]=pick(ramp,v+deep,x,y)
    # D-pad in its round well
    dx,dy=X0+50,cy; well(dx,dy,25,0.6)
    A,L=7,21
    for yy in range(-L,L+1):
        for xx in range(-L,L+1):
            if (abs(xx)<=A and abs(yy)<=L) or (abs(yy)<=A and abs(xx)<=L):
                x,y=dx+xx+1,dy+yy+2; px[x,y]=ramp[0]
    for yy in range(-L,L+1):
        for xx in range(-L,L+1):
            if (abs(xx)<=A and abs(yy)<=L) or (abs(yy)<=A and abs(xx)<=L):
                x,y=dx+xx,dy+yy
                edge = (abs(xx)==A and abs(yy)>A) or (abs(yy)==A and abs(xx)>A) or abs(xx)==L or abs(yy)==L
                v=2.0-(xx+yy)/(2*L)*1.2
                if edge: v=0.6 if (xx>0 or yy>0) else 3.4
                d=math.hypot(xx,yy)
                if d<5: v=1.4+(xx+yy)/10                        # the dished centre
                px[x,y]=pick(INK,v,x,y)
    for (ax,ay) in [(0,-1),(0,1),(-1,0),(1,0)]:               # raised arrows on each arm
        for k in range(3):
            for w_ in range(-k,k+1):
                x=dx+ax*(L-4-k)+(w_ if ax==0 else 0); y=dy+ay*(L-4-k)+(w_ if ay==0 else 0)
                px[x,y]=INK[3]
    # two round red buttons in wells, convex with a specular highlight
    for bxx in [X1-74,X1-38]:
        byy=cy-6; well(bxx,byy,15,0.4)
        for yy in range(-13,14):
            for xx in range(-13,14):
                d=math.hypot(xx,yy)
                if d<=12.6:
                    x,y=bxx+xx,byy+yy
                    v=3.2-math.hypot(xx+4,yy+5)/13*2.6
                    if d>11.4: v=0.4 if xx+yy>0 else 1.8
                    px[x,y]=pick(RED,v,x,y)
        for (a,b) in [(-5,-7),(-4,-7),(-6,-6),(-5,-6),(-6,-5)]: px[bxx+a,byy+b]=RED[5]
    # pill keys, rubber, in slots
    for kx in [X0+86,X0+116]:
        ky=Y1-46
        for yy in range(-4,5):
            for xx in range(-13,14):
                if abs(xx)<=10 or (abs(xx)-10)**2+yy*yy<=16:
                    x,y=kx+xx,ky+yy; px[x,y]=pick(ramp,0.6+(0.5 if yy<0 else 0),x,y)
        for yy in range(-2,3):
            for xx in range(-10,11):
                if abs(xx)<=8 or (abs(xx)-8)**2+yy*yy<=4:
                    x,y=kx+xx,ky+yy; px[x,y]=pick(INK,3.0 if yy<0 else 2.0,x,y)
    # sakura speaker: holes with depth
    spx,spy=X1-46,Y1-40
    holes=[(0,0)]
    for k in range(5):
        a=-math.pi/2+k*2*math.pi/5
        for rr in (6,11,15):
            holes.append((round(math.cos(a)*rr),round(math.sin(a)*rr)))
        b=a+math.pi/5; holes.append((round(math.cos(b)*8),round(math.sin(b)*8)))
    for (a,b) in holes:
        x,y=spx+a,spy+b
        px[x,y]=ramp[0]; px[x+1,y]=ramp[0]; px[x,y+1]=ramp[0]; px[x+1,y+1]=ramp[1]
        px[x+2,y+1]=ramp[4]; px[x+1,y+2]=ramp[4]
    # headphone jack and a lanyard loop on the bottom edge
    for x in range(X0+40,X0+48): px[x,Y1-1]=INK[0]; px[x,Y1-2]=INK[1]
    for x in range(X1-28,X1-16): px[x,Y1]=ramp[1]; px[x,Y1+1]=ramp[0]
    return sx0,sy0,bx0,by0,bx1,by1
def finish(big,sx0,sy0,bx0,by0,bx1,by1):
    # at full size: the dot grid between the LCD's dots, and a faint glass reflection
    px=big.load(); S=3
    for y in range(sy0*S,(sy0+144)*S):
        for x in range(sx0*S,(sx0+160)*S):
            k=0.84 if ((x%3)==2 or (y%3)==2) else 1.0
            dy=y-sy0*S; dx=x-sx0*S
            if dy<9: k*=0.72+dy*0.03
            if dx<9: k*=0.76+dx*0.026
            if k<1: c=px[x,y]; px[x,y]=(int(c[0]*k),int(c[1]*k),int(c[2]*k))
    for y in range(by0*S+6,by1*S-6):
        for x in range(bx0*S+6,bx1*S-6):
            v=(x-bx0*S)*0.8+(y-by0*S)
            if 120<v<190 or 215<v<232:
                if ((x//3)+(y//3))%2==0: c=px[x,y]; px[x,y]=mix(c,(255,255,255),0.09)
def render(mode,src,out):
    im=background(mode); g=device(im,mode,scene_1x(src))
    big=im.resize((1920,1080),Image.NEAREST); finish(big,*g); big.save(out)
if __name__=='__main__':
    render('dark','../final/media/LK2-dark.png','lk6-dark.png')
    render('light','../final/media/LK2-light.png','lk6-light.png')
