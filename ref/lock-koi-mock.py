import math, random, sys, os
import numpy as np
from PIL import Image
LW,LH=960,540                       # the pond on a 2 px grid at 1080p
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
YY,XX=np.mgrid[0:LH,0:LW]; BAY=B4[YY%4,XX%4]
P={'dark':dict(water=[(4,6,10),(7,10,16),(11,15,23),(16,21,31)],line=(34,44,62),line2=(22,29,42),glint=(200,206,180),
               pad=[(10,30,22),(18,46,32),(30,66,44),(52,92,58)],padedge=(150,120,60),
               bezel=(45,37,30),bezhi=(84,70,56),bezlo=(26,21,17),shadowk=0.55,lbl=(110,96,80),
               petal=(214,150,160),lotus=[(220,170,180),(246,214,220),(255,240,200)]),
   'light':dict(water=[(196,200,190),(208,212,202),(220,222,212),(232,232,222)],line=(170,180,184),line2=(186,194,194),glint=(255,255,248),
               pad=[(76,100,70),(98,124,84),(124,150,100),(156,178,124)],padedge=(70,90,60),
               bezel=(54,56,46),bezhi=(96,98,84),bezlo=(30,32,26),shadowk=0.78,lbl=(130,132,116),
               petal=(236,170,184),lotus=[(226,160,176),(246,206,214),(255,236,190)])}
KOI=[dict(c=[(236,232,222),(214,58,38),(236,232,222),(214,58,38),(236,232,222)],fin=(240,236,228)),          # kohaku
     dict(c=[(236,232,222),(214,58,38),(24,24,28),(236,232,222),(24,24,28)],fin=(236,232,222)),            # sanke
     dict(c=[(240,190,80),(246,206,110),(232,170,60),(246,206,110),(240,190,80)],fin=(250,220,140)),        # ogon, gold
     dict(c=[(30,30,36),(40,40,48),(30,30,36),(214,58,38),(30,30,36)],fin=(60,60,70))]                      # a dark one with a red mark
def scene_1x(src):
    s=Image.open(src).convert('RGB').crop((425,207,855,593)); out=Image.new('RGB',(160,144))
    for j in range(144):
        for i in range(160): out.putpixel((i,j),s.getpixel((min(429,int((i+0.5)*430/160)),min(385,int((j+0.5)*386/144)))))
    return out
def lock_layer(mode,src):
    """LK2 as it was, refined: the 4x scene, a bevelled frame with its one round corner, dot grid, glass, label."""
    p=P[mode]; S=4; sw,sh=160*S,144*S; M=72; R=56
    fw,fh=sw+2*M,sh+2*M; im=Image.new('RGBA',(fw,fh),(0,0,0,0)); a=np.zeros((fh,fw,4),np.uint8)
    yy,xx=np.mgrid[0:fh,0:fw]
    inside=np.ones((fh,fw),bool)
    for (cx,cy,r) in [(10,10,10),(fw-11,10,10),(10,fh-11,10),(fw-1-R,fh-1-R,R)]:
        qx=(xx<cx) if cx<fw/2 else (xx>cx); qy=(yy<cy) if cy<fh/2 else (yy>cy)
        inside&=~(qx&qy&((xx-cx)**2+(yy-cy)**2>r*r))
    col=np.array(p['bezel'],float)[None,None,:].repeat(fh,0).repeat(fw,1)
    # fine lacquer: a soft gradient, a bevel on the frame's outer and inner edges
    grad=(1.06-0.12*(yy/fh)-0.04*(xx/fw))[...,None]; col*=grad
    edge=np.minimum.reduce([xx,yy,fw-1-xx,fh-1-yy])
    col[(edge<3)&((xx<fw/2)|(yy<fh/2))&inside]=p['bezhi']
    col[(edge<3)&(xx>fw/2)&(yy>fh/2)&inside]=p['bezlo']
    a[...,:3]=np.clip(col,0,255); a[...,3]=np.where(inside,255,0)
    scr=np.array(scene_1x(src).resize((sw,sh),Image.NEAREST)).astype(float)
    sy,sx=np.mgrid[0:sh,0:sw]
    scr*=np.where((sx%S==S-1)|(sy%S==S-1),0.9,1.0)[...,None]                  # the dot grid
    scr*=np.clip(0.7+0.3*np.minimum(sx,sy)/14,0.7,1.0)[...,None]               # inner shadow at the top and left
    band=(sx*0.7+sy)
    gl=(((band>140)&(band<230))|((band>262)&(band<280)))&(((sx//S)+(sy//S))%2==0)
    scr[gl]=scr[gl]*0.9+255*0.1                                                # a faint reflection on the glass
    a[M:M+sh,M:M+sw,:3]=np.clip(scr,0,255)
    a[M-3:M,M-3:M+sw+3,:3]=p['bezlo']; a[M-3:M+sh+3,M-3:M,:3]=p['bezlo']          # the screen sits in a recess
    a[M+sh:M+sh+2,M-2:M+sw+2,:3]=p['bezhi']; a[M-2:M+sh+2,M+sw:M+sw+2,:3]=p['bezhi']

    # the power lamp on the left of the frame: a recessed socket, a domed red lens, a glint and a soft glow
    lx,ly=M//2,M+int(sh*0.30); G=2
    for yy in range(-22,23,G):
        for xx in range(-22,23,G):
            d=math.hypot(xx,yy); X,Y=lx+xx,ly+yy
            if not inside[Y,X]: continue
            if d<=22 and d>11:                                   # a soft glow on the lacquer, two steps
                k=(1-(d-11)/11)
                if B4[(Y//G)%4,(X//G)%4]<k*0.9: a[Y:Y+G,X:X+G,:3]=np.clip(a[Y,X,:3]*(0.78 if k<0.5 else 0.66)+np.array((230,70,50))*(0.22 if k<0.5 else 0.34),0,255)
    for yy in range(-11,12,G):
        for xx in range(-11,12,G):
            d=math.hypot(xx+1,yy+1); X,Y=lx+xx,ly+yy
            if d<=11:
                if d>8.5: c=p['bezlo'] if (xx+yy)<0 else p['bezhi']       # the socket ring, lit on its lower right
                else:
                    t_=math.hypot(xx+3,yy+3)/9
                    c=[(255,236,220),(255,150,120),(236,64,44),(170,30,22),(110,16,12)][min(4,int(t_*4.2))]
                a[Y:Y+G,X:X+G,:3]=c
    a[ly-6:ly-4,lx-4:lx,:3]=(255,246,236); a[ly-4:ly-2,lx-6:lx-4,:3]=(255,246,236)     # a small crescent glint
    a[ly+3:ly+5,lx+1:lx+5,:3]=(120,20,14)                                              # shade inside the dome
    F={'E':["111","100","110","100","111"],'N':["101","111","111","111","101"]}
    x0,y0=M,M+sh+22
    for k,ch in enumerate("EN"):
        for j,row in enumerate(F[ch]):
            for i,b in enumerate(row):
                if b=='1': a[y0+j*4:y0+j*4+4,x0+k*16+i*4:x0+k*16+i*4+4,:3]=p['lbl']
    return Image.fromarray(a,'RGBA'),inside
def pads(mode):
    rnd=random.Random(2); out=[]
    for (cx,cy,r) in [(70,64,34),(140,40,18),(880,470,40),(806,506,20),(60,470,28),(900,90,24),(120,500,14),(842,40,14)]:
        out.append((cx,cy,r,rnd.uniform(0,6.28)))
    return out
def koi_path(i,t):
    # each fish swims a slow, wide loop round the middle, passing under the lock now and then
    k=[(330,190,0.050,0.0,1),(360,210,0.042,2.1,-1),(300,230,0.036,4.0,1),(400,170,0.031,1.0,-1)][i]
    ax,ay,w,ph,d=k; s=d*w*t+ph
    return 480+ax*math.cos(s),270+ay*math.sin(s*1.0+0.3*math.sin(s*0.5))
def frame(mode,t,lock,lockmask,base_rng):
    p=P[mode]; img=np.zeros((LH,LW,3),float)
    # water: depth gradient with an ordered dither
    v=(YY/LH)*0.6+(1-np.abs(XX-LW/2)/(LW/2))*0.9+0.6
    idx=np.clip(np.floor(v+BAY-0.5),0,3).astype(int)
    img[:]=np.array(p['water'])[idx]
    # light caught on moving water: two layers of thin, slowly wandering lines
    f1=np.sin(XX*0.031+1.3*np.sin(YY*0.027+t*0.30)+t*0.20)+np.sin(YY*0.036+1.1*np.sin(XX*0.019-t*0.25)-t*0.15)
    f2=np.sin(XX*0.052-1.0*np.sin(YY*0.041-t*0.4)-t*0.3)+np.sin(YY*0.058+0.9*np.sin(XX*0.033+t*0.2)+t*0.25)
    for f,c,wd,keep in ((f2,p['line2'],0.55,0.75),(f1,p['line'],0.6,1.01)):
        gy_,gx_=np.gradient(f); g=np.hypot(gx_,gy_)+1e-6
        m=(np.abs(f)/g<wd)&(BAY<keep)&(g>0.012)
        img[m]=c
    # the moon's (or sun's) reflection: short broken horizontal strokes that shimmer
    rcx,rcy=760,120
    for row in range(-34,35,3):
        half=int(16*math.sqrt(max(0,1-(row/36)**2)))
        off=int(5*math.sin(row*0.7+t*1.3))
        for seg in range(-half,half,7):
            L=3+int(2*(1+math.sin(row+seg+t*2)))
            x0=rcx+seg+off; y=rcy+row
            if 0<=y<LH: img[y,max(0,x0):min(LW,x0+L)]=p['glint'] if abs(row)<20 else p['line']
    # a band of glints (moonlight by night, sun by day) that twinkle
    rng=np.random.default_rng(int(t*8))
    gx=rng.integers(560,900,60); gy=rng.integers(20,200,60)
    keep=(np.abs((gx-560)*0.55-(gy-20))<40)
    img[gy[keep],gx[keep]]=p['glint']
    # ripple rings from things touching the surface
    for (cx,cy,t0) in [(220,120,0.0),(760,380,1.7),(640,90,3.1),(300,430,4.4),(820,250,5.6)]:
        age=(t-t0)%6.0
        if age<2.4:
            r=4+age*12; ring=np.abs(np.hypot(XX-cx,(YY-cy)*1.0)-r)<0.9
            ring&=(BAY<(1-age/2.4)*0.9); img[ring]=img[ring]*0.4+np.array(p['line'])*0.9
    # koi (under the lily pads and the lock): shadow first, then the fish
    for i in range(4):
        pts=[koi_path(i,t-k*0.16) for k in range(26)]
        for pass_ in ('shadow','fish'):
            for k,(x,y) in enumerate(pts):
                wdt=[4.5,6,7,7.5,7.8,7.8,7.6,7.3,7,6.6,6.2,5.8,5.3,4.8,4.3,3.8,3.3,2.9,2.5,2.1,1.8,1.5,1.3,1.1,1,0.9][k]
                if pass_=='shadow': x+=6; y+=8
                x0,x1=int(x-wdt-1),int(x+wdt+2); y0,y1=int(y-wdt-1),int(y+wdt+2)
                x0,y0=max(0,x0),max(0,y0); x1,y1=min(LW,x1),min(LH,y1)
                if x1<=x0 or y1<=y0: continue
                sub=(XX[y0:y1,x0:x1]-x)**2+(YY[y0:y1,x0:x1]-y)**2<=wdt*wdt
                if pass_=='shadow':
                    img[y0:y1,x0:x1][sub]*=0.72
                else:
                    c=np.array(KOI[i]['c'][min(4,k*5//24)],float)
                    shade=np.where((YY[y0:y1,x0:x1]-y)>wdt*0.3,0.82,1.0)[sub][:,None]
                    img[y0:y1,x0:x1][sub]=c*shade
            if pass_=='fish':
                (hx,hy),(nx,ny)=pts[0],pts[1]; ang=math.atan2(hy-ny,hx-nx)
                for sgn in (-1,1):                                       # pectoral fins, sweeping
                    fx=pts[5][0]+math.cos(ang+sgn*2.1)*(13+math.sin(t*3+i)*2); fy=pts[5][1]+math.sin(ang+sgn*2.1)*(13+math.sin(t*3+i)*2)
                    for q in range(9):
                        for wq in (-1,0,1):
                            xq=int(pts[5][0]+(fx-pts[5][0])*q/8)+wq*(q<6); yq=int(pts[5][1]+(fy-pts[5][1])*q/8)
                            if 0<=xq<LW and 0<=yq<LH: img[yq,xq]=img[yq,xq]*0.45+np.array(KOI[i]['fin'])*0.55
                tx,ty=pts[25]; bx,by=pts[22]; ta=math.atan2(ty-by,tx-bx)+0.5*math.sin(t*4+i)
                for spread in (-0.6,-0.45,-0.3,-0.15,0,0.15,0.3,0.45,0.6):     # a flowing tail fin
                    for q in range(1,15):
                        xq=int(tx+math.cos(ta+spread)*q); yq=int(ty+math.sin(ta+spread)*q)
                        if 0<=xq<LW and 0<=yq<LH: img[yq,xq]=img[yq,xq]*0.45+np.array(KOI[i]['fin'])*0.55
                ex=int(hx+math.cos(ang+0.7)*4); ey=int(hy+math.sin(ang+0.7)*4)
                if 0<=ex<LW and 0<=ey<LH: img[ey,ex]=(10,10,12)
                ex=int(hx+math.cos(ang-0.7)*4); ey=int(hy+math.sin(ang-0.7)*4)
                if 0<=ex<LW and 0<=ey<LH: img[ey,ex]=(10,10,12)
    # lily pads with a notch, veins and an edge catching the light; one carries a lotus
    for (cx,cy,r,rot) in pads(mode):
        rot+=0.04*math.sin(t*0.5+cx)
        x0,x1,y0,y1=max(0,cx-r-1),min(LW,cx+r+2),max(0,cy-r-1),min(LH,cy+r+2)
        dx=XX[y0:y1,x0:x1]-cx; dy=YY[y0:y1,x0:x1]-cy; d=np.hypot(dx,dy); an=np.arctan2(dy,dx)
        notch=np.abs(((an-rot+math.pi)%(2*math.pi))-math.pi)<0.18
        m=(d<=r)&~notch
        vv=1.6+0.8*(-dx-dy)/(2*r)+0.5*(np.abs(np.sin((an-rot)*7))<0.12)
        idx=np.clip(np.floor(vv+BAY[y0:y1,x0:x1]-0.5),0,3).astype(int)
        reg=img[y0:y1,x0:x1]; reg[m]=np.array(p['pad'])[idx][m]
        rim=m&(d>r-1.2)&((dx+dy)<0); reg[rim]=p['padedge']
        sh=(np.hypot(dx-3,dy-4)<=r)&~m&(d>r)
        reg[sh]*=0.75
    cx,cy=880,470                                                          # the lotus
    for layer,(n,L,W_,ci) in enumerate([(8,13,4.0,0),(6,9,3.2,1)]):
        for k in range(n):
            a=k*2*math.pi/n+layer*0.4+0.05*math.sin(t*0.4)
            for q in range(L):
                wq=W_*math.sin(math.pi*q/L)
                for u in np.arange(-wq,wq+0.1,0.5):
                    x=int(cx+math.cos(a)*q-math.sin(a)*u); y=int(cy+math.sin(a)*q*0.85+math.cos(a)*u*0.85)
                    if 0<=x<LW and 0<=y<LH: img[y,x]=P[mode]['lotus'][ci] if abs(u)<wq-0.8 else np.array(P[mode]['lotus'][0])*0.8
    img[cy-2:cy+3,cx-2:cx+3]=P[mode]['lotus'][2]
    # a few sakura petals drifting on the surface
    for k in range(7):
        x=(120+k*131+t*6*(1+k%3))%LW; y=(60+k*67+8*math.sin(t*0.3+k))%LH
        x,y=int(x),int(y); c=np.array(P[mode]['petal'],float)
        for (u,v_) in [(0,0),(1,0),(0,1),(1,1),(2,1)] if k%2 else [(0,0),(1,0),(1,1),(2,1),(1,2)]:
            if 0<=x+u<LW and 0<=y+v_<LH: img[y+v_,x+u]=c
    big=Image.fromarray(np.clip(img,0,255).astype(np.uint8)).resize((1920,1080),Image.NEAREST)
    # the lock floats above the water and casts a soft shadow on it
    fw,fh=lock.size; X=(1920-fw)//2; Y=(1080-fh)//2
    b=np.array(big).astype(float)
    sh=np.zeros((1080,1920),bool); sh[Y+18:Y+18+fh,X+14:X+14+fw]=lockmask
    by,bx=np.mgrid[0:1080,0:1920]; dith=B4[(by//2)%4,(bx//2)%4]
    b[sh&(dith<0.75)]*=P[mode]['shadowk']
    big=Image.fromarray(b.astype(np.uint8)); big.paste(lock,(X,Y),lock)
    return big
if __name__=='__main__':
    mode=sys.argv[1]; src={'dark':'../final/media/LK2-dark.png','light':'../final/media/LK2-light.png'}[mode]
    lock,mask=lock_layer(mode,src)
    nframes=int(sys.argv[2]) if len(sys.argv)>2 else 1
    os.makedirs(f'fr-{mode}',exist_ok=True)
    for n in range(nframes):
        frame(mode,n/12.0+3.0,lock,mask,None).save(f'fr-{mode}/{n:04d}.png')
