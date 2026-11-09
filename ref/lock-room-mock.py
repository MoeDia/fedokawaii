import math, random, sys, os
import numpy as np
from PIL import Image
from lock_koi_mock import lock_layer, B4
LW,LH=960,540
YY,XX=np.mgrid[0:LH,0:LW]; BAY=B4[YY%4,XX%4]
N=dict(
 wall=[(18,17,32),(24,22,42),(31,28,52),(40,35,63),(52,44,76)], floor=[(20,16,24),(28,22,32),(38,30,42),(50,40,52)],
 wood=[(34,24,28),(48,34,36),(64,46,44),(84,62,56)], frame=[(26,24,40),(38,35,56),(54,50,74)],
 sky=[(8,10,30),(13,15,42),(20,21,56),(30,28,72),(44,36,88)], city=[(12,12,28),(17,17,36),(24,22,46)],
 lit=[(255,196,110),(130,220,235),(255,130,160),(255,226,160)], moon=[(220,214,190),(250,246,226)],
 lamp=(255,178,102), cool=(110,128,196), fairy=[(255,214,140),(255,160,80),(255,236,190)],
 plant=[(16,36,34),(24,54,44),(36,76,56),(56,104,70)], pot=[(70,34,30),(98,50,40),(128,68,50)],
 rug=[(44,26,44),(58,34,56),(74,44,68)], cat=[(70,36,20),(120,64,30),(170,96,44),(210,134,70)],
 smoke=[(120,116,150),(160,156,186),(196,192,214)], paper=(214,200,176), ember=[(255,90,40),(255,170,80),(255,240,180)],
 books=[(120,40,44),(40,70,110),(150,120,60),(60,96,70),(110,70,120),(170,90,60)], shade=0.0)
D=dict(
 wall=[(196,176,160),(210,192,176),(222,206,190),(234,220,204),(244,234,220)], floor=[(142,104,80),(162,122,94),(180,140,108),(198,160,126)],
 wood=[(118,82,60),(140,100,74),(162,120,88),(184,142,106)], frame=[(214,206,196),(234,228,218),(248,244,238)],
 sky=[(132,182,222),(150,196,230),(172,210,236),(198,224,242),(222,236,246)], city=[(160,178,198),(176,192,210),(194,208,222)],
 lit=[(210,220,230),(196,210,222),(220,226,232),(230,234,238)], moon=[(255,236,180),(255,250,226)],
 lamp=(255,226,170), cool=(255,236,196), fairy=[(250,232,200),(240,214,170),(252,244,226)],
 plant=[(50,96,64),(70,124,80),(96,152,96),(132,182,114)], pot=[(150,76,54),(186,98,70),(214,128,92)],
 rug=[(170,112,104),(192,134,124),(212,158,146)], cat=[(120,64,30),(186,104,48),(226,146,80),(246,190,130)],
 smoke=[(170,168,176),(196,194,200),(222,220,224)], paper=(240,232,216), ember=[(240,90,40),(255,160,80),(255,230,170)],
 books=[(150,60,60),(70,100,140),(190,160,90),(90,130,96),(140,100,150),(200,120,80)], shade=0.0)
def ramp(arr,v,mask=None):
    idx=np.clip(np.floor(v+BAY-0.5),0,len(arr)-1).astype(int); return np.array(arr,float)[idx]
def static(mode):
    p=N if mode=='dark' else D; img=np.zeros((LH,LW,3)); rnd=random.Random(3)
    def fill(m,c): img[m]=c
    def box(x0,y0,x1,y1): return (XX>=x0)&(XX<x1)&(YY>=y0)&(YY<y1)
    def ell(cx,cy,rx,ry): return ((XX-cx)/rx)**2+((YY-cy)/ry)**2<=1
    # wall with a faint plaster texture, floorboards
    v=2.2-YY/400*0.6+0.25*(np.sin(XX*0.9+YY*1.7)>0.97)
    wall=box(0,0,LW,400); img[wall]=ramp(p['wall'],v)[wall]
    fl=box(0,404,LW,LH); vv=1.6+((YY-404)/136)*0.8-(((XX+ (YY//14)*57)%150)<2)*1.2-((YY%14)==0)*0.9
    img[fl]=ramp(p['floor'],vv)[fl]
    img[box(0,396,LW,404)]=ramp(p['wood'],2.4-(YY-396)/4)[box(0,396,LW,404)]          # skirting board
    # the window: view, frame, mullions, sill
    wx0,wy0,wx1,wy1=40,44,270,328
    view=box(wx0+8,wy0+8,wx1-8,wy1-8)
    img[view]=ramp(p['sky'],(YY-wy0)/(wy1-wy0)*4.2)[view]
    if mode=='dark':
        for _ in range(60):
            x,y=rnd.randrange(wx0+10,wx1-10),rnd.randrange(wy0+10,wy0+150); img[y,x]=(200,206,240)
        cx,cy=210,92
        m=ell(cx,cy,13,13)&~ell(cx-6,cy-3,12,12); img[m]=p['moon'][1]; img[ell(cx,cy,13,13)&~m&view]=img[ell(cx,cy,13,13)&~m&view]*0.9+np.array((40,40,80))*0.1
    else:
        for (cx,cy,s) in [(100,90,1.0),(200,130,0.7)]:
            for (a,b,r) in [(0,0,12),(14,-6,15),(30,0,12),(-13,3,8)]:
                m=ell(cx+a*s,cy+b*s,r*s,r*s*0.8)&view&(YY<cy+6); img[m]=ramp([(214,226,238),(236,242,248),(252,252,252)],2.2-(YY-cy+12)/20)[m]
    # the city: two rows of blocks with windows
    for row,(base,col) in enumerate([(250,p['city'][2]),(286,p['city'][0])]):
        x=wx0+8
        while x<wx1-8:
            w=rnd.randrange(14,30); h=rnd.randrange(30,80) if row==0 else rnd.randrange(20,60)
            m=box(x,base-h+40,min(x+w,wx1-8),wy1-8); img[m]=col
            for yy in range(base-h+46,wy1-14,7):
                for xx in range(x+3,min(x+w,wx1-8)-3,5):
                    if rnd.random()<(0.35 if mode=='dark' else 0.5):
                        img[yy:yy+3,xx:xx+2]=p['lit'][rnd.randrange(4)] if mode=='dark' else p['lit'][rnd.randrange(4)]
            x+=w+rnd.randrange(0,4)
    fr=box(wx0,wy0,wx1,wy1)&~view
    img[fr]=ramp(p['frame'],1.6+((XX-wx0)<4)*0.8-((wy1-YY)<4)*0.8)[fr]
    for m in [box((wx0+wx1)//2-3,wy0,(wx0+wx1)//2+3,wy1),box(wx0,(wy0+wy1)//2-3,wx1,(wy0+wy1)//2+3)]: img[m]=ramp(p['frame'],1.8)[m]
    sill=box(wx0-12,wy1,wx1+12,wy1+10); img[sill]=ramp(p['wood'],3.0-(YY-wy1)/5)[sill]
    img[box(wx0-10,wy1+10,wx1+10,wy1+14)]=np.array(p['wall'][0])
    # a plant on the sill: pot and big leaves
    px_,py_=232,wy1
    pot=box(px_-14,py_-26,px_+14,py_)&(np.abs(XX-px_)<14-(py_-YY)*0.0+((YY-(py_-26))*0.12)); img[pot]=ramp(p['pot'],2.2-(XX-px_)/12)[pot]
    img[box(px_-16,py_-30,px_+16,py_-25)]=np.array(p['pot'][2])
    for (a,b,r,ang) in [(-18,-52,16,-0.6),(10,-64,18,0.2),(22,-40,13,0.9),(-4,-82,12,-0.1),(-26,-30,10,-1.1)]:
        m=ell(px_+a,py_+b,r,r*0.55)
        cx,cy=px_+a,py_+b; rot=((XX-cx)*math.cos(ang)+(YY-cy)*math.sin(ang))**2/(r*r)+((-(XX-cx)*math.sin(ang)+(YY-cy)*math.cos(ang))**2)/((r*0.5)**2)<=1
        img[rot]=ramp(p['plant'],2.2-((YY-cy)+(XX-cx))/(r*1.2))[rot]
        vein=rot&(np.abs(-(XX-cx)*math.sin(ang)+(YY-cy)*math.cos(ang))<0.6); img[vein]=np.array(p['plant'][3])
        st=(np.abs((XX-px_)-(a*(YY-py_+26)/(b+26+1e-6)))<0.8)&(YY<py_-26)&(YY>py_+b); img[st]=np.array(p['plant'][1])
    # a shelf on the right wall: books, a little cassette player, a framed print
    sx0,sx1,sy=700,940,128
    img[box(sx0,sy,sx1,sy+6)]=ramp(p['wood'],3.0-(YY-sy)/3)[box(sx0,sy,sx1,sy+6)]
    img[box(sx0+6,sy+6,sx0+10,sy+18)]=np.array(p['wood'][0]); img[box(sx1-10,sy+6,sx1-6,sy+18)]=np.array(p['wood'][0])
    x=sx0+8
    for k in range(11):
        w=rnd.randrange(6,11); h=rnd.randrange(30,46); c=np.array(p['books'][k%6],float)
        m=box(x,sy-h,x+w,sy); img[m]=c*np.where(XX[m]-x<2,1.15,np.where(x+w-XX[m]<2,0.75,1.0))[:,None]
        img[box(x+1,sy-h+5,x+w-1,sy-h+7)]=c*0.7+80
        x+=w+(1 if k!=6 else 20)
    pr=box(828,40,912,112); img[pr]=np.array(p['wood'][1])                               # the print: a big sun over waves
    inner=box(834,46,906,106); img[inner]=ramp([(60,40,70),(120,60,80),(220,120,90),(250,190,120)],(106-YY)/60*3.5)[inner] if mode=='dark' else ramp([(190,120,110),(230,160,120),(250,206,150),(252,234,200)],(106-YY)/60*3.5)[inner]
    sun=ell(870,86,16,16)&inner&(YY<92); img[sun]=np.array((255,214,140) if mode=='dark' else (255,236,190))
    for k in range(4): img[(np.abs(YY-(92+k*4)-2*np.sin(XX*0.35+k))<1)&inner]=np.array((40,30,60) if mode=='dark' else (120,150,180))
    # the desk with drawers, the lamp, the ashtray, the mug, a stack of books
    dx0,dy=690,372
    top=box(dx0,dy,LW,dy+10); img[top]=ramp(p['wood'],3.2-(YY-dy)/4)[top]
    body=box(dx0+10,dy+10,LW,dy+64); img[body]=ramp(p['wood'],1.6-(XX-dx0)/400)[body]
    for k in range(2):
        d=box(dx0+20,dy+16+k*24,dx0+120,dy+36+k*24); img[d]=ramp(p['wood'],2.0)[d]; img[box(dx0+62,dy+24+k*24,dx0+78,dy+27+k*24)]=np.array(p['wood'][3])
    img[box(dx0+12,dy+64,dx0+20,dy+120)]=np.array(p['wood'][0]); img[box(LW-14,dy+64,LW-6,dy+120)]=np.array(p['wood'][0])
    for k,(w,h,c) in enumerate([(40,7,0),(36,6,3),(42,7,1)]):                                  # a stack of books
        y0=dy-7*(k+1); m=box(dx0+130-w//2,y0,dx0+130+w//2,y0+h); img[m]=np.array(p['books'][c]); img[box(dx0+130-w//2,y0,dx0+130+w//2,y0+1)]=np.array(p['paper'])
    lx=920                                                                                 # the lamp: base, arm, shade
    img[box(lx-16,dy-5,lx+16,dy)]=np.array(p['wood'][0])
    for t_ in np.linspace(0,1,60):
        x=int(lx-2-30*t_); y=int(dy-5-70*t_+8*math.sin(t_*3.14)); img[y-1:y+2,x-1:x+2]=np.array(p['frame'][0])
    sh_=(YY>=dy-96)&(YY<dy-74)&(np.abs(XX-(lx-36))<(8+(YY-(dy-96))*0.7)); img[sh_]=ramp([(60,40,40),(110,70,50),(170,110,70)] if mode=='dark' else [(120,90,70),(170,130,100),(210,170,130)],2.4-(XX-(lx-50))/40)[sh_]
    img[box(lx-52,dy-75,lx-20,dy-73)]=np.array(p['lamp'])
    mx=860; mug=box(mx-9,dy-20,mx+9,dy); img[mug]=ramp([(140,60,50),(190,90,70),(220,130,100)] if mode=='dark' else [(170,80,70),(210,110,90),(236,150,120)],2.0-(XX-mx)/9)[mug]
    handle=ell(mx+11,dy-10,5,6)&~ell(mx+11,dy-10,3,4)&(XX>mx+9); img[handle]=np.array((150,64,52) if mode=='dark' else (190,96,80))
    img[box(mx-8,dy-20,mx+8,dy-18)]=np.array((40,24,20))
    ax_=790; ash=ell(ax_,dy-3,16,5); img[ash]=ramp([(60,60,70),(90,90,104),(130,130,146)],2.0-(YY-dy+5)/4)[ash]; img[ell(ax_,dy-4,11,3)]=np.array((34,32,40))
    cig=box(ax_+4,dy-9,ax_+30,dy-6); img[cig]=np.array(p['paper']); img[box(ax_+22,dy-9,ax_+30,dy-6)]=np.array((200,140,80))   # filter
    # string lights along the top
    pts=[]
    for x in range(0,LW,2):
        y=int(18+16*abs(math.sin(x/LW*math.pi*3))); img[y,x]=np.array((20,18,26) if mode=='dark' else (90,80,80)); pts.append((x,y))
    # a rug, a cushion, a sleeping cat; records leaning by the wall on the left
    rug=ell(480,500,230,30); img[rug]=ramp(p['rug'],1.6+0.8*((np.sin(XX*0.12)>0.6)&(np.abs(YY-500)<18)))[rug]
    img[rug&~ell(480,500,222,26)]=np.array(p['rug'][2])
    cu=ell(612,502,52,15); img[cu]=ramp([(70,60,110),(96,84,140),(124,112,170)] if mode=='dark' else [(120,140,180),(146,166,204),(176,194,226)],2.2-(YY-492)/8)[cu]
    for k in range(5):
        x0=40+k*16; m=box(x0,430-k*2,x0+70,500)&(XX-x0<70-(500-YY)*0.0)
        rec=box(x0,432,x0+64,498); img[rec]=np.array(p['books'][k])*np.where((XX[rec]-x0)<3,1.2,1.0)[:,None]
        img[ell(x0+32,465,18,18)&rec]=np.array(p['books'][(k+2)%6])*0.8+30
    return img,pts
def lighting(mode,img,t):
    out=img.copy(); dy_l=372
    if mode=='dark':
        # warm pool from the desk lamp, cool moonlight through the window onto the floor
        d=np.hypot(XX-884,(YY-300)*1.2); k=np.clip(1-d/300,0,1)**2*0.75
        out=out*(1+k[...,None]*0.0)+(np.array(N['lamp'])*k[...,None])*0.35
        cone=(YY>dy_l-74)&(YY<dy_l)&(np.abs(XX-884)<(YY-(dy_l-74))*0.75+16)
        out[cone&(BAY<0.5)]=out[cone&(BAY<0.5)]*0.8+np.array(N['lamp'])*0.2
        halo=np.hypot(XX-884,(YY-(dy_l-90))*1.4)<60; out[halo&(BAY<0.3)]=out[halo&(BAY<0.3)]*0.85+np.array(N['lamp'])*0.15
        shaft=(YY>330)&(XX>40+(YY-330)*0.9)&(XX<270+(YY-330)*1.3)&(YY<540)
        out[shaft&(BAY<0.35)]=out[shaft&(BAY<0.35)]*0.8+np.array(N['cool'])*0.2
        vign=np.clip(1-0.45*(np.hypot((XX-480)/480,(YY-270)/270)**2),0.45,1)
        out*=vign[...,None]
    else:
        shaft=(YY>120)&(XX>120+(YY-120)*0.95)&(XX<330+(YY-120)*1.25)
        out[shaft&(BAY<0.6)]=out[shaft&(BAY<0.6)]*0.82+np.array(D['lamp'])*0.18
        vign=np.clip(1-0.18*(np.hypot((XX-480)/480,(YY-270)/270)**2),0.8,1); out*=vign[...,None]
    return out
def dynamic(mode,img,t,pts):
    p=N if mode=='dark' else D; rnd=random.Random(1)
    # rain on the glass at night, clouds drift by day (inside the window view only)
    if mode=='dark':
        for k in range(36):
            x=48+(k*37)%214; sp=40+(k*13)%50; y=int(52+((t*sp+k*29)%268))
            for q in range(4):
                if 52<=y-q<320: img[y-q,x]=img[y-q,x]*0.5+np.array((150,170,220))*0.5
        for k in range(50):
            x=50+(k*53)%210; y=56+(k*31)%260; img[y,x]=img[y,x]*0.5+np.array((170,190,230))*0.5
        # city windows switching on and off now and then
        r2=random.Random(int(t*0.5))
        for _ in range(4):
            x,y=r2.randrange(56,256),r2.randrange(240,316)
            if (img[y,x]>150).any(): img[y:y+3,x:x+2]=np.array(N['city'][1])
    # the cigarette's ember and its smoke: a single curling ribbon that widens and fades as it rises
    ex,ey=794,368
    fl=0.5+0.5*math.sin(t*5.0)*math.sin(t*1.7+1)
    img[ey-1:ey+2,ex-2:ex+2]=np.array(p['ember'][1 if fl<0.6 else 2])
    if mode=='dark':
        g=np.hypot(XX-ex,YY-ey)<9; img[g&(BAY<0.4)]=img[g&(BAY<0.4)]*0.7+np.array(p['ember'][0])*0.3
    dens=np.zeros((LH,LW))
    for i in range(320):
        life=7.0; age=((t*0.9+i*life/320)%life); f=age/life
        x=ex+math.sin(age*1.1-t*0.7)*(1+16*f)+math.sin(age*0.45+t*0.2+2)*14*f+10*f
        y=ey-4-age*24
        r=1.2+8*f; a=(1-f)**1.5*0.22
        if y<30: continue
        x0,x1,y0,y1=max(0,int(x-r-1)),min(LW,int(x+r+2)),max(0,int(y-r-1)),min(LH,int(y+r+2))
        d2=((XX[y0:y1,x0:x1]-x)**2+(YY[y0:y1,x0:x1]-y)**2)/(r*r)
        dens[y0:y1,x0:x1]+=np.clip(1-d2,0,1)*a
    dens=np.clip(dens,0,0.9)
    lvl=np.floor(dens*3+BAY-0.5).clip(0,3)/3*0.75
    sc=np.array(p['smoke'][1],float)
    m=lvl>0; img[m]=img[m]*(1-lvl[m][:,None])+sc*lvl[m][:,None]
    # steam from the mug
    for i in range(30):
        life=2.5; age=((t+i*life/30)%life); f=age/life
        x=860+math.sin(age*3+i)*3*f; y=346-age*16
        if BAY[int(y)%LH,int(x)%LW]<(1-f)*0.7: img[int(y),int(x)]=img[int(y),int(x)]*0.4+np.array(p['smoke'][2])*0.6
    # string lights: warm bulbs, each twinkling on its own beat
    for k,(x,y) in enumerate(pts[::15]):
        on=0.6+0.4*math.sin(t*(1.3+(k%5)*0.37)+k)
        c=np.array(p['fairy'][k%3])*(0.55+0.45*on)
        img[y+1:y+4,x-1:x+2]=c
        if mode=='dark':
            g=(np.abs(XX-x)<7)&(np.abs(YY-(y+2))<7)&(BAY<0.25*on); img[g]=img[g]*0.7+np.array(p['fairy'][0])*0.3
    # the cat on its cushion: breathing, and its tail flicks now and then
    br=1+0.04*math.sin(t*2.2)
    cx,cy=610,488
    body=((XX-cx)/(34*br))**2+((YY-cy)/(14*br))**2<=1
    img[body]=ramp(p['cat'],2.6-(YY-cy+11)/9-(XX-cx)/40)[body]
    head=((XX-(cx-32))/13)**2+((YY-(cy-5))/10)**2<=1; img[head]=ramp(p['cat'],2.8-(YY-cy+12)/8)[head]
    for s in (-1,1):
        ear=(YY<cy-11)&(YY>cy-20)&(np.abs(XX-(cx-32+s*7))<(YY-(cy-20))*0.6); img[ear]=np.array(p['cat'][1])
    img[cy-5,cx-38:cx-34]=np.array(p['cat'][0]); img[cy-5,cx-29:cx-25]=np.array(p['cat'][0]); img[cy-1,cx-33:cx-31]=np.array((200,110,110))       # closed eyes
    for k in range(3): img[cy-6+k*4:cy-5+k*4,cx-6+k*10:cx+k*10]=np.array(p['cat'][1])                 # stripes
    flick=max(0,math.sin(t*0.9))**8
    for q in range(32):
        a=q/31; x=int(cx+32+q*0.9); y=int(cy+6-10*a*a-flick*8*math.sin(a*3.1))
        img[y:y+3,x:x+2]=np.array(p['cat'][2 if q<20 else 3])
    # dust in the light: sun motes by day, a few drifting specks in the lamp light by night
    for k in range(40):
        x=(150+k*47+math.sin(t*0.3+k)*14+t*3)%LW; y=(140+k*29+math.sin(t*0.4+k*2)*10-t*2)%LH
        x,y=int(x),int(y)
        ins=(x>120+(y-120)*0.95 and x<330+(y-120)*1.25) if mode=='light' else (math.hypot(x-884,y-300)<200)
        if ins and (math.sin(t*2+k)>-0.2): img[y,x]=img[y,x]*0.4+np.array((255,240,210))*0.6
    # the curtain at the window's left, swaying gently
    yy=YY.astype(float); sway=3*np.sin(t*0.6+yy*0.02)*(yy-36)/300
    x0=18+sway; x1=56+sway*1.4+(yy-36)*0.04
    cur=(YY>=36)&(YY<336)&(XX>=x0)&(XX<x1)
    v=1.6+np.sin((XX-x0)*0.55)*0.9
    cols=[(60,40,70),(84,56,92),(110,76,118),(140,100,146)] if mode=='dark' else [(176,150,140),(204,180,168),(226,206,194),(244,232,222)]
    img[cur]=ramp(cols,v)[cur]
    return img
if __name__=='__main__':
    mode=sys.argv[1]; n=int(sys.argv[2]); fps=12
    src={'dark':'../final/media/LK2-dark.png','light':'../final/media/LK2-light.png'}[mode]
    lock,mask=lock_layer(mode,src); base,pts=static(mode)
    os.makedirs(f'fr-{mode}',exist_ok=True)
    for i in range(n):
        t=i/fps+2.0
        img=dynamic(mode,lighting(mode,base,t),t,pts)
        big=Image.fromarray(np.clip(img,0,255).astype(np.uint8)).resize((1920,1080),Image.NEAREST)
        fw,fh=lock.size; X=(1920-fw)//2; Y=(1080-fh)//2-40
        b=np.array(big).astype(float); sh=np.zeros((1080,1920),bool); sh[Y+20:Y+20+fh,X+16:X+16+fw]=mask
        by,bx=np.mgrid[0:1080,0:1920]; dith=B4[(by//2)%4,(bx//2)%4]; b[sh&(dith<0.7)]*=0.6 if mode=='dark' else 0.8
        big=Image.fromarray(b.astype(np.uint8)); big.paste(lock,(X,Y),lock); big.save(f'fr-{mode}/{i:04d}.png')
