"""The lock's lo-fi room, in the reference's flat outlined style, our colours, pixel-art drama (think Blasphemous)."""
import math, random, sys, os
import numpy as np
from PIL import Image
from lock_koi_mock import lock_layer, B4
LW,LH=960,540
YY,XX=np.mgrid[0:LH,0:LW]; BAY=B4[YY%4,XX%4]
INK_N=(14,9,16); INK_D=(38,36,58)
PAL={
'dark':dict(ink=INK_N,
  wall=[(30,24,52),(40,32,68),(52,42,86)], floor=[(26,18,30),(38,26,40),(52,36,52)], wood=[(46,26,26),(70,40,34),(98,58,44)],
  sky=[(34,30,86),(46,40,108),(62,52,132)], star=(236,228,255), moon=[(240,226,200),(255,248,232)],
  roof=[(56,44,96),(78,62,122),(104,86,150)], brick=[(70,46,92),(92,62,116),(118,82,140)],
  frame=[(28,20,30),(44,32,44),(64,48,60)], gold=[(120,78,28),(186,130,48),(236,190,96),(255,236,170)],
  crimson=[(70,10,20),(112,20,30),(160,34,40),(206,62,56)], verm=(222,70,46),
  lamp=(255,184,96), cool=(130,150,240), plant=[(18,40,40),(30,64,52),(50,94,66)], pot=[(80,34,26),(120,56,38),(160,80,52)],
  cream=[(150,130,140),(196,180,184),(232,220,214)], books=[(120,30,40),(46,62,120),(170,130,60),(50,96,76),(110,60,120),(190,90,56)],
  smoke=(176,168,206), ember=[(255,90,40),(255,180,90),(255,244,200)], cat=[(84,40,20),(150,80,34),(206,124,58),(240,170,100)],
  laundry=[(160,34,40),(232,220,214),(236,190,96)], fairy=[(255,206,120),(255,150,70),(255,236,180)]),
'light':dict(ink=INK_D,
  wall=[(206,188,170),(224,208,190),(238,226,210)], floor=[(150,108,82),(176,132,100),(198,156,120)], wood=[(110,72,52),(142,98,70),(172,126,92)],
  sky=[(150,188,224),(176,206,234),(206,226,242)], star=(255,255,255), moon=[(255,232,170),(255,248,220)],
  roof=[(150,140,170),(176,166,194),(202,194,216)], brick=[(176,120,110),(200,146,132),(222,176,160)],
  frame=[(70,60,76),(100,88,104),(130,118,132)], gold=[(140,96,36),(196,146,60),(236,196,110),(255,236,180)],
  crimson=[(110,24,30),(150,38,42),(190,62,58),(224,100,86)], verm=(214,70,46),
  lamp=(255,226,160), cool=(255,240,200), plant=[(46,90,60),(70,124,80),(104,160,100)], pot=[(150,76,54),(186,100,70),(214,132,94)],
  cream=[(200,190,190),(230,222,218),(250,246,240)], books=[(150,50,56),(70,92,150),(196,160,88),(80,130,100),(140,96,150),(210,120,80)],
  smoke=(200,196,210), ember=[(240,90,40),(255,160,80),(255,236,180)], cat=[(120,64,30),(190,108,50),(230,150,84),(250,196,136)],
  laundry=[(190,62,58),(250,246,240),(236,196,110)], fairy=[(252,232,196),(242,210,160),(255,248,230)])}
def tone(arr,v):                                                                               # flat cel bands, no dither
    v=np.asarray(v,float)
    if v.ndim==0: v=np.full((LH,LW),float(v))
    return np.array(arr,float)[np.clip(np.floor(v),0,len(arr)-1).astype(int)]
def outline(img,thr=34,ink=(0,0,0)):
    L=img@np.array([0.299,0.587,0.114]); out=img.copy()
    dx=np.abs(np.diff(L,axis=1))>thr; dy=np.abs(np.diff(L,axis=0))>thr
    brightR=L[:,1:]>L[:,:-1]; brightD=L[1:,:]>L[:-1,:]
    m=np.zeros(L.shape,bool)
    m[:,1:]|=dx&brightR; m[:,:-1]|=dx&~brightR; m[1:,:]|=dy&brightD; m[:-1,:]|=dy&~brightD
    out[m]=ink; return out
def ring(m):
    d=m.copy(); d[1:]|=m[:-1]; d[:-1]|=m[1:]; d[:,1:]|=m[:,:-1]; d[:,:-1]|=m[:,1:]; return d&~m
def box(x0,y0,x1,y1): return (XX>=x0)&(XX<x1)&(YY>=y0)&(YY<y1)
def ell(cx,cy,rx,ry): return ((XX-cx)/rx)**2+((YY-cy)/ry)**2<=1
WX0,WY0,WX1,WY1=36,40,276,330; WCX=(WX0+WX1)/2; WR=(WX1-WX0)/2
def window_mask(inset=0):
    r=WR-inset; arch=(YY<WY0+WR)&(((XX-WCX)/r)**2+((YY-(WY0+WR))/r)**2<=1)
    return (arch|((YY>=WY0+WR)&(YY<WY1-inset)))&(np.abs(XX-WCX)<r)
def static(mode):
    p=PAL[mode]; img=np.zeros((LH,LW,3)); rnd=random.Random(3)
    img[:]=tone(p['wall'],1.5-(YY<70)*0.8)                                                  # wall, a darker band under the ceiling
    fl=YY>=404; img[fl]=tone(p['floor'],1.2+(YY-404)/80)[fl]
    for y in range(404,LH,16): img[y,:]=p['floor'][0]
    for k in range(40):
        y=404+16*(k%9); x=(k*173)%LW; img[y:y+16,x]=p['floor'][0]
    img[box(0,394,LW,404)]=tone(p['wood'],1.6)[box(0,394,LW,404)]
    # the arched window: sky, rooftops with tiles, an antenna and wires (laundry is animated)
    view=window_mask(9)
    img[view]=tone(p['sky'],(YY-WY0)/(WY1-WY0)*3)[view]
    edge=WY1-112+(XX-WX0)*0.30                                            # a tiled roof sloping across the view
    roof=view&(YY>edge)
    row=np.floor((YY-edge)/9); u=(YY-edge)-row*9
    joint=((XX+(row%2)*7)%14)<1
    img[roof]=tone(p['roof'],1.2+(u<2.5)*1.2-(u>7.5)*0.6)[roof]
    img[roof&joint&(u>2)]=p['roof'][0]
    img[view&(np.abs(YY-edge)<1.2)]=p['roof'][2]
    chim=view&box(74,150,104,WY1)&(YY<edge+40); img[chim]=tone(p['brick'],1.4)[chim]
    bj=chim&(((YY-150)%8==0)|((XX+((YY-150)//8%2)*7)%14==0)); img[bj]=p['brick'][0]
    img[view&box(70,146,108,152)]=p['brick'][2]
    mast=view&box(196,96,199,250); img[mast]=p['frame'][2]
    for (x1,y1) in [(WX0+10,170),(WX1-6,140),(WX0+20,250)]:
        for t_ in np.linspace(0,1,200):
            x=int(197+(x1-197)*t_); y=int(100+(y1-100)*t_+12*math.sin(t_*math.pi))
            if view[y,x]: img[y,x]=p['ink']
    frame=window_mask(0)&~view; img[frame]=tone(p['frame'],1.4+(XX<WCX)*0.6)[frame]
    for m in [box(int(WCX)-3,WY0+40,int(WCX)+3,WY1),box(WX0,WY0+WR+30,WX1,WY0+WR+36)]: img[m&window_mask(0)]=tone(p['frame'],1.5)[m&window_mask(0)]
    tr=window_mask(0)&(YY<WY0+WR)&(np.abs(np.hypot(XX-WCX,YY-(WY0+WR))-(WR-26))<3); img[tr]=tone(p['frame'],1.6)[tr]          # gothic tracery
    for a in (-0.6,0,0.6):
        cx=WCX+math.sin(a)*(WR-48); cy=WY0+WR-math.cos(a)*(WR-48)
        q=np.abs(np.hypot(XX-cx,YY-cy)-10)<2; img[q]=tone(p['frame'],1.6)[q]
    sill=box(WX0-14,WY1,WX1+14,WY1+12); img[sill]=tone(p['wood'],2.2-(YY-WY1)/6)[sill]
    # the plant on the sill
    px_,py_=246,WY1
    pot=box(px_-14,py_-26,px_+14,py_); img[pot]=tone(p['pot'],1.6-(XX-px_)/10)[pot]; img[box(px_-16,py_-30,px_+16,py_-25)]=p['pot'][2]
    for (a,b,r,ang) in [(-18,-50,16,-0.6),(10,-62,18,0.2),(22,-40,13,0.9),(-4,-80,12,-0.1),(-26,-30,10,-1.1)]:
        cx,cy=px_+a,py_+b
        rot=((XX-cx)*math.cos(ang)+(YY-cy)*math.sin(ang))**2/(r*r)+((-(XX-cx)*math.sin(ang)+(YY-cy)*math.cos(ang))**2)/((r*0.5)**2)<=1
        img[rot]=tone(p['plant'],1.6-((YY-cy)+(XX-cx))/(r*1.4))[rot]
    # shelf with books and two candles; a baroque gold frame round the print
    sx0,sx1,sy=696,944,132
    img[box(sx0,sy,sx1,sy+7)]=tone(p['wood'],2)[box(sx0,sy,sx1,sy+7)]
    x=sx0+8
    for k in range(10):
        w=rnd.randrange(7,12); h=rnd.randrange(30,46); c=np.array(p['books'][k%6],float)
        img[box(x,sy-h,x+w,sy)]=c; img[box(x,sy-h,x+2,sy)]=c*1.18; img[box(x+1,sy-h+6,x+w-1,sy-h+8)]=p['gold'][2]
        x+=w+2+(26 if k==5 else 0)
    for cxx in (sx0+104,sx0+118):                                                             # candles (flames animated)
        img[box(cxx-4,sy-22,cxx+4,sy)]=p['cream'][2]; img[box(cxx-4,sy-22,cxx-2,sy)]=p['cream'][1]; img[box(cxx-6,sy-3,cxx+6,sy)]=p['gold'][1]
    fx0,fy0,fx1,fy1=826,30,920,116
    gf=box(fx0,fy0,fx1,fy1)&~box(fx0+10,fy0+10,fx1-10,fy1-10); img[gf]=tone(p['gold'],1.5+(((XX+YY)//4)%2)*0.8)[gf]
    for (cx,cy) in [(fx0,fy0),(fx1,fy0),(fx0,fy1),(fx1,fy1),((fx0+fx1)//2,fy0),((fx0+fx1)//2,fy1)]:
        q=ell(cx,cy,6,6); img[q]=tone(p['gold'],2.6-((YY-cy)+(XX-cx))/6)[q]                     # baroque knots
    inner=box(fx0+10,fy0+10,fx1-10,fy1-10); img[inner]=tone([(60,30,60),(150,50,60),(230,120,80),(250,196,120)] if mode=='dark' else [(190,110,100),(230,150,110),(250,200,140),(252,232,196)],(fy1-10-YY)/(fy1-fy0-20)*4)[inner]
    sun=ell(873,82,13,13)&inner&(YY<88); img[sun]=p['moon'][1]
    for k in range(3): img[(np.abs(YY-(90+k*5)-2*np.sin(XX*0.35+k))<1)&inner]=p['ink']
    # desk, lamp, ashtray, mug, books
    dx0,dy=690,372
    img[box(dx0,dy,LW,dy+10)]=tone(p['wood'],2.2)[box(dx0,dy,LW,dy+10)]
    img[box(dx0+10,dy+10,LW,dy+66)]=tone(p['wood'],1.0)[box(dx0+10,dy+10,LW,dy+66)]
    for k in range(2): img[box(dx0+20,dy+16+k*25,dx0+122,dy+37+k*25)]=p['wood'][1]; img[box(dx0+62,dy+24+k*25,dx0+80,dy+28+k*25)]=p['gold'][2]
    img[box(dx0+12,dy+66,dx0+22,dy+124)]=p['wood'][0]; img[box(LW-16,dy+66,LW-6,dy+124)]=p['wood'][0]
    for k,(w,c) in enumerate([(40,0),(36,3),(42,1)]):
        y0=dy-8*(k+1); img[box(dx0+130-w//2,y0,dx0+130+w//2,y0+8)]=p['books'][c]; img[box(dx0+130-w//2+2,y0+1,dx0+130+w//2,y0+3)]=p['cream'][2]
    lx=920
    img[box(lx-16,dy-6,lx+16,dy)]=p['gold'][1]
    for t_ in np.linspace(0,1,80):
        x=int(lx-2-30*t_); y=int(dy-6-70*t_+8*math.sin(t_*3.14)); img[y-1:y+2,x-1:x+2]=p['gold'][1]
    shd=(YY>=dy-98)&(YY<dy-74)&(np.abs(XX-(lx-36))<(9+(YY-(dy-98))*0.75)); img[shd]=tone(p['crimson'],1.6+(XX<lx-36)*0.9)[shd]
    img[box(lx-55,dy-76,lx-17,dy-73)]=p['gold'][3]
    mx=860; img[box(mx-9,dy-20,mx+9,dy)]=tone([p['crimson'][2],p['crimson'][3]],(XX<mx)*1.0)[box(mx-9,dy-20,mx+9,dy)]
    h=ell(mx+11,dy-10,5,6)&~ell(mx+11,dy-10,3,4)&(XX>mx+9); img[h]=p['crimson'][2]; img[box(mx-8,dy-20,mx+8,dy-17)]=(30,16,14)
    ax_=790; img[ell(ax_,dy-3,16,5)]=tone([(70,70,84),(110,110,128)],(YY<dy-3)*1.0)[ell(ax_,dy-3,16,5)]; img[ell(ax_,dy-4,11,3)]=(26,24,32)
    img[box(ax_+4,dy-9,ax_+30,dy-6)]=p['cream'][2]; img[box(ax_+22,dy-9,ax_+30,dy-6)]=p['gold'][1]
    # rug with a gold border and a cushion; records by the wall
    rug=ell(480,500,236,30); img[rug]=tone(p['crimson'],1.4+((np.abs(YY-500)<16)&((XX//10)%2==0))*0.8)[rug]
    bd=rug&~ell(480,500,226,26); img[bd]=p['gold'][1]
    cu=ell(612,503,54,15); img[cu]=tone([(40,46,100),(58,66,130),(80,92,160)] if mode=='dark' else [(90,110,170),(120,140,196),(150,170,220)],2.0-(YY-495)/8)[cu]
    for k in range(5):
        x0=40+k*16; rec=box(x0,432,x0+64,498); img[rec]=p['books'][k]; img[box(x0,432,x0+3,498)]=np.array(p['books'][k])*1.2
        img[ell(x0+32,465,18,18)&rec]=np.array(p['books'][(k+2)%6])*0.75+30
    # the curtain's static tie-back tassel goes on top later
    img=outline(img,30,p['ink'])
    # after the outline: stars and the moon (so they are not inked over)
    if mode=='dark':
        for _ in range(70):
            x,y=rnd.randrange(WX0+12,WX1-12),rnd.randrange(WY0+12,WY0+170)
            if view[y,x] and not roof[y,x]: img[y,x]=p['star']
        for (x,y) in [(90,92),(236,128),(150,70)]:
            for d in (-2,-1,1,2): img[y+d,x]=p['star']; img[y,x+d]=p['star']
        m=ell(232,96,12,12)&~ell(226,93,11,11); img[m]=p['moon'][1]
    else:
        for (cx,cy) in [(100,96),(214,130)]:
            for (a,b,r) in [(0,0,11),(13,-6,14),(28,0,11)]:
                m=ell(cx+a,cy+b,r,r*0.8)&view&(YY<cy+6); img[m]=p['cream'][2]
                img[ring(m)&view&(YY<cy+7)]=p['sky'][1]
    return img,view,roof
def lighting(mode,img):
    p=PAL[mode]; out=img.copy()
    if mode=='dark':
        out*=0.82
        d=np.hypot(XX-884,(YY-300)*1.15)
        for r_,k in [(210,0.05),(140,0.07),(80,0.09)]:                  # a soft warm pool from the lamp, in gentle steps
            m=(d<r_)&(BAY<0.5+0.5*(d<r_-14)); out[m]=out[m]*(1-k)+np.array(p['lamp'])*k
        cone=(YY>298)&(YY<372)&(np.abs(XX-884)<(YY-298)*0.75+16); out[cone]=out[cone]*0.85+np.array(p['lamp'])*0.15
        shaft=(YY>330)&(XX>36+(YY-330)*0.9)&(XX<276+(YY-330)*1.3)
        out[shaft]=out[shaft]*0.86+np.array(p['cool'])*0.14
    else:
        shaft=(YY>110)&(XX>110+(YY-110)*0.95)&(XX<330+(YY-110)*1.25)
        out[shaft]=out[shaft]*0.84+np.array(p['lamp'])*0.16
    return out
def dynamic(mode,img,t,view,roof):
    p=PAL[mode]
    # laundry outside the window, on a line across the rooftops, flapping in the wind
    for (x0,w,h,c) in [(110,22,30,0),(140,16,20,1),(162,20,26,2),(190,14,18,1)]:
        y0=150+int((x0-100)*0.12); wob=2*math.sin(t*2.2+x0)
        cloth=box(x0,y0,x0+w,y0+h)&(YY-y0<h-np.abs(np.sin((XX-x0)*0.4+t*3))*3)&view&~roof
        sh=cloth&(XX>x0+w*0.6+wob)
        img[cloth]=p['laundry'][c]; img[sh]=np.array(p['laundry'][c])*0.78
        img[ring(cloth)&view]=p['ink']
        for k in range(0,w,8): img[y0-2:y0+1,x0+k:x0+k+2]=p['cream'][1]
    for x in range(WX0+10,WX1-10):
        y=int(148+(x-100)*0.12+4*math.sin((x-WX0)/(WX1-WX0)*math.pi))
        if view[y,x] and not roof[y,x]: img[y,x]=p['ink']
    # the crimson velvet curtain on the left, swaying, with a gold tie-back
    yy=YY.astype(float); sway=3*np.sin(t*0.6+yy*0.02)*(yy-34)/300
    x0=14+sway; x1=58+sway*1.4+np.clip(yy-240,0,None)*0.12
    cur=(YY>=34)&(YY<338)&(XX>=x0)&(XX<x1)
    v=1.5+np.sin((XX-x0)*0.5)*1.2
    img[cur]=tone(p['crimson'],v)[cur]; img[ring(cur)]=p['ink']
    tb=ell(46,232,10,4); img[tb]=p['gold'][2]; img[ring(tb)]=p['ink']
    img[box(44,236,48,256)]=p['gold'][1]; img[ell(46,258,4,5)]=p['gold'][2]
    # ember and smoke: a soft density field in three flat steps
    ex,ey=794,368; fl=0.5+0.5*math.sin(t*5.0)*math.sin(t*1.7+1)
    img[ey-1:ey+2,ex-2:ex+2]=p['ember'][1 if fl<0.6 else 2]
    dens=np.zeros((LH,LW))
    for i in range(300):
        life=7.0; age=((t*0.9+i*life/300)%life); f=age/life
        x=ex+math.sin(age*1.1-t*0.7)*(1+16*f)+math.sin(age*0.45+t*0.2+2)*14*f+10*f
        y=ey-4-age*24; r=1.4+8*f; a=(1-f)**1.5*0.24
        if y<30: continue
        x0_,x1_,y0_,y1_=max(0,int(x-r-1)),min(LW,int(x+r+2)),max(0,int(y-r-1)),min(LH,int(y+r+2))
        d2=((XX[y0_:y1_,x0_:x1_]-x)**2+(YY[y0_:y1_,x0_:x1_]-y)**2)/(r*r); dens[y0_:y1_,x0_:x1_]+=np.clip(1-d2,0,1)*a
    lvl=np.floor(np.clip(dens,0,0.9)*3+BAY*0.6).clip(0,3)/3*0.7
    m=lvl>0; img[m]=img[m]*(1-lvl[m][:,None])+np.array(p['smoke'])*lvl[m][:,None]
    for i in range(30):                                                    # mug steam
        life=2.5; age=((t+i*life/30)%life); f=age/life
        x=int(860+math.sin(age*3+i)*3*f); y=int(346-age*16)
        if BAY[y,x]<(1-f)*0.7: img[y,x]=img[y,x]*0.4+np.array(p['smoke'])*0.6
    # candle flames, flickering, with a small halo
    for k,cxx in enumerate((800,814)):
        h=6+int(2*math.sin(t*7+k*2)); fy=110-h
        fl_=box(cxx-2,fy,cxx+2,110)|box(cxx-1,fy-2,cxx+1,fy); img[fl_]=p['ember'][1]; img[box(cxx-1,fy+2,cxx+1,108)]=p['ember'][2]
        if mode=='dark':
            hal=(np.hypot(XX-cxx,YY-104)<16)&(BAY<0.3); img[hal]=img[hal]*0.75+np.array(p['ember'][1])*0.25
    # string lights
    for k,x in enumerate(range(10,LW,32)):
        y=int(18+16*abs(math.sin(x/LW*math.pi*3)))
        on=0.6+0.4*math.sin(t*(1.3+(k%5)*0.37)+k)
        img[y:y+4,x-1:x+2]=np.array(p['fairy'][k%3])*(0.55+0.45*on); img[y-1,x]=p['ink']
        if mode=='dark':
            g=(np.abs(XX-x)<7)&(np.abs(YY-(y+2))<7)&(BAY<0.22*on); img[g]=img[g]*0.7+np.array(p['fairy'][0])*0.3
    for x in range(0,LW): img[int(17+16*abs(math.sin(x/LW*math.pi*3))),x]=p['ink']
    # the cat: outlined, breathing, tail flick
    br=1+0.04*math.sin(t*2.2); cx,cy=612,490
    body=((XX-cx)/(34*br))**2+((YY-cy)/(14*br))**2<=1
    img[body]=tone(p['cat'],2.4-(YY-cy+14)/10-(XX>cx+12)*0.6)[body]
    head=((XX-(cx-32))/13)**2+((YY-(cy-5))/10)**2<=1; img[head]=tone(p['cat'],2.6-(YY-cy+15)/9)[head]
    ears=np.zeros_like(body)
    for s in (-1,1): ears|=(YY<cy-11)&(YY>cy-20)&(np.abs(XX-(cx-32+s*7))<(YY-(cy-20))*0.6)
    img[ears]=p['cat'][1]
    flick=max(0,math.sin(t*0.9))**8; tail=np.zeros_like(body)
    for q in range(32):
        a=q/31; x=int(cx+32+q*0.9); y=int(cy+6-10*a*a-flick*8*math.sin(a*3.1)); tail[y:y+3,x:x+2]=True
    img[tail]=p['cat'][2]; img[tail&(XX>cx+56)]=p['cat'][3]
    allcat=body|head|ears|tail; img[ring(allcat)]=p['ink']
    img[cy-5,cx-38:cx-34]=p['ink']; img[cy-5,cx-29:cx-25]=p['ink']; img[cy-1,cx-33:cx-31]=(200,110,110)
    for k in range(3): img[cy-8+k*4:cy-7+k*4,cx-6+k*10:cx+k*10]=p['cat'][0]
    # dust in the light
    for k in range(40):
        x=int((150+k*47+math.sin(t*0.3+k)*14+t*3)%LW); y=int((140+k*29+math.sin(t*0.4+k*2)*10-t*2)%LH)
        ins=(x>110+(y-110)*0.95 and x<330+(y-110)*1.25) if mode=='light' else (math.hypot(x-884,y-300)<200)
        if ins and math.sin(t*2+k)>-0.2: img[y,x]=img[y,x]*0.4+np.array((255,240,210))*0.6
    # rain at night on the glass
    if mode=='dark':
        for k in range(30):
            x=46+(k*37)%220; sp=40+(k*13)%50; y=int(52+((t*sp+k*29)%270))
            for q in range(4):
                if view[min(LH-1,max(0,y-q)),x]: img[y-q,x]=img[y-q,x]*0.5+np.array((170,180,240))*0.5
    return img
if __name__=='__main__':
    mode=sys.argv[1]; n=int(sys.argv[2]); fps=12
    src={'dark':'../final/media/LK2-dark.png','light':'../final/media/LK2-light.png'}[mode]
    lock,mask=lock_layer(mode,src); base,view,roof=static(mode); lit=lighting(mode,base)
    os.makedirs(f'f2-{mode}',exist_ok=True)
    for i in range(n):
        t=i/fps+2.0; img=dynamic(mode,lit.copy(),t,view,roof)
        big=Image.fromarray(np.clip(img,0,255).astype(np.uint8)).resize((1920,1080),Image.NEAREST)
        fw,fh=lock.size; X=(1920-fw)//2; Y=(1080-fh)//2-40
        b=np.array(big).astype(float); sh=np.zeros((1080,1920),bool); sh[Y+20:Y+20+fh,X+16:X+16+fw]=mask
        by,bx=np.mgrid[0:1080,0:1920]; dith=B4[(by//2)%4,(bx//2)%4]; b[sh&(dith<0.7)]*=0.6 if mode=='dark' else 0.8
        big=Image.fromarray(b.astype(np.uint8)); big.paste(lock,(X,Y),lock); big.save(f'f2-{mode}/{i:04d}.png')
