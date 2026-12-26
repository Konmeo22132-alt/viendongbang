import numpy as np, os
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter as gf, map_coordinates
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../project/assets/'); rng=np.random.default_rng(7); N=512
def noise(s,seed=0,n=N):
    r=np.random.default_rng(seed).standard_normal((n,n)); a=gf(r,s,mode='wrap'); a-=a.min(); return a/a.max()
def fbm(s,seed=0): 
    a=sum(noise(s/2**i,seed+i)*.55**i for i in range(5)); a-=a.min(); return a/a.max()
def crack(img,k,seed,w=2,col=60):
    d=ImageDraw.Draw(img); r=np.random.default_rng(seed)
    for _ in range(k):
        x,y=r.uniform(0,N,2); a=r.uniform(0,6.3)
        for i in range(r.integers(8,28)):
            a+=r.normal(0,.5); x2=x+np.cos(a)*11;y2=y+np.sin(a)*11; d.line((x,y,x2,y2),fill=(col,)*3,width=max(1,int(w*(1-i/30)))); x,y=x2,y2
            if r.random()<.12: a+=r.choice([-1,1])
    return img
def save(rgb,i): 
    im=Image.fromarray(np.clip(rgb,0,255).astype(np.uint8)); im.save(f'{O}w{i}.png'); return im
g=lambda a:np.repeat(a[...,None],3,2)
Y,X=np.mgrid[0:N,0:N]
# 0 tam be tong 2x2: vet nuoc, nut, duong ghep
b=205+30*(fbm(40,1)-.5)+14*(noise(1,2)-.5); st=np.clip(fbm(28,3)*1.9-1.0,0,1)
streak=gf(np.random.default_rng(4).random((N,N)),(60,2),mode='wrap'); streak=(streak-streak.min())/np.ptp(streak); drip=np.clip(streak*2-1.05,0,1)
c=g(b)*(1-st[...,None]*np.array([.38,.42,.50]))*(1-drip[...,None]*np.array([.35,.4,.5]))
im=crack(Image.fromarray(np.clip(c,0,255).astype(np.uint8)),14,5); c=np.array(im).astype(float)
for k in (0,256):
    for A in (X,Y): m=np.minimum((A-k)%N,(k-A)%N); c*=(1-.62*np.exp(-(m/2.2)**2)-.16*np.exp(-(m/14.)**2))[...,None]
save(c,0)
# 1 van go dung
p=(X//32); r=np.random.default_rng(2).uniform(.82,1.08,16)[p]; gr=gf(np.random.default_rng(3).random((N,N)),(30,1),mode='wrap'); gr=(gr-gr.mean())/gr.std()
c=g(205*r+gr*9)*(1-.55*np.exp(-(((X%32)-0)/1.6)**2))[...,None]*(1-.25*np.clip(fbm(20,9)*1.6-.8,0,1))[...,None]; save(c,1)
# 2 mai ton/fibro
ro=(Y//64);co=((X+32*(ro%2))//48); r=np.random.default_rng(5).uniform(.75,1.1,(16,16))[ro%16,co%16]
c=g((150+26*np.sin(X/N*2*np.pi*32))*r)*(1-.5*np.exp(-((Y%64)/3.)**2))[...,None]; mo=np.clip(fbm(24,8)*2-1.1,0,1)[...,None]; c=c*(1-mo)+np.array([92,88,62])*mo; save(c,2)
# 3 tuong trong nha
c=g(215+18*(fbm(50,11)-.5)); pl=(fbm(30,12)>.66)[...,None]; c=np.where(pl,np.array([168,120,92])+g(20*(noise(2,1)-.5)),c); save(c,3)
# 4 san go
p=(Y//42); r=np.random.default_rng(6).uniform(.75,1.1,14)[p]; gr=gf(np.random.default_rng(8).random((N,N)),(1,26),mode='wrap'); gr=(gr-gr.mean())/gr.std()
save((np.array([150,102,66])*(r[...,None])+g(gr*8))*(1-.6*np.exp(-((Y%42)/1.5)**2))[...,None],4)
# 5 gach
ro=Y//32; bx=(X+32*(ro%2)); r=np.random.default_rng(9).uniform(.72,1.12,(16,9))[ro%16,(bx//64)%8]; mt=((Y%32)<4)|((bx%64)<4)
c=np.array([165,84,62])*r[...,None]+g(24*(noise(2,14)-.5)); c=np.where(mt[...,None],np.array([150,142,132]),c); save(c,5)
# 6 ton song gi set
c=g(178+34*np.sin(X/N*2*np.pi*42)); ru=np.clip(fbm(34,15)*2.4-1.15,0,1)[...,None]; save(c*(1-ru)+(np.array([134,74,40])+g(40*(noise(2,3)-.5)))*ru,6)
# 7 son tron, 8 dat/gach vun
save(g(232+16*(fbm(16,17)-.5)+10*(noise(1,4)-.5)),7)
d=fbm(7,20); save(np.array([112,88,68])*(.55+.8*d[...,None])+g(24*(noise(1,6)-.5)),8)
# nen: R=nhieu lon G=nhieu nho B=dom A=luong cay
f=np.stack([fbm(48,30),fbm(6,31),np.clip(fbm(14,32)*2-.7,0,1)],2); Image.fromarray((f*255).astype(np.uint8)).save(O+'noise.png')
# ---- vet tich
M=256; y,x=np.mgrid[0:M,0:M]/(M/2)-1; rr=np.hypot(x,y); th=np.arctan2(y,x)
def pol(seed,k):
    r=np.random.default_rng(seed); return sum(r.normal()*np.cos(i*th+r.uniform(0,6.3))/i**.5 for i in range(3,k))*.05
im=np.zeros((M,M*4,4),np.uint8)
for v in range(4):
    e=pol(40+v,26); R=rr*(1+e); h=.5-.46*np.clip(1-(R/.42)**2,0,1)+.24*np.exp(-((R-.47)/.085)**2)
    rays=np.clip(pol(60+v,60)*3+.35,0,1); dirt=np.clip(1.25-np.clip(R-.5,0,9)/(.12+.42*rays),0,1); sp=(noise(2.2,70+v,M)>.62)*np.clip(1.1-R,0,1)*1.3
    a=np.clip(np.maximum(dirt,np.clip(sp,0,1)*(rays>.2)),0,1); im[:,v*M:v*M+M]=(np.stack([h,np.clip(dirt*1.2,0,1),np.clip(.75-R*.9,0,1)*.0,a],2)*255).astype(np.uint8)
Image.fromarray(im).save(O+'crater.png')
im=np.zeros((128,512,4),np.uint8); y,x=np.mgrid[0:128,0:128]/64.-1
for v in range(4):
    r=np.random.default_rng(80+v); a=np.zeros((128,128))
    for _ in range(26): 
        q=r.normal(0,.28,2); s=abs(r.normal(.05,.09))+.03; a=np.maximum(a,np.clip(1.6-np.hypot(x-q[0],(y-q[1])*r.uniform(.7,1.4))/s,0,1))
    im[:,v*128:v*128+128]=np.stack([a*0+255]*3+[a*255],2).astype(np.uint8)
Image.fromarray(im).save(O+'splat.png')
# ---- cay phu bang: atlas 4x2, o 512
def tree(seed,kind):
    S=1024; im=Image.new('RGBA',(S,S),(150,165,195,0)); d=ImageDraw.Draw(im); r=np.random.default_rng(seed); segs=[]
    if kind=='con':
        for i in range(46):
            t=i/45; yy=S-60-t*(S-130); w=(1-t)**.8*230+12
            for s in(-1,1):
                for j in range(12):
                    u=j/11; x0=S/2+s*w*u; dy=60*u*(.6+.4*t)+r.normal(0,8); q=r.uniform(12,30)*(1-.4*t)
                    lit=.5+.5*s; c=r.random()
                    col=np.array([46,62,48]) if c<.45 else np.array([238,240,246])*(.72+.28*lit) if c<.85 else np.array([120,135,140])
                    d.ellipse((x0-q,yy+dy-q*.45-(8 if c>=.45 else 0),x0+q,yy+dy+q*.45),fill=tuple(int(v) for v in col)+(255,))
        d.rectangle((S/2-9,S-90,S/2+9,S-8),fill=(70,58,50,255)); return im.resize((512,512),Image.LANCZOS)
    def br(x,y,a,l,w,dp):
        n=4
        for i in range(n):
            a2=a+r.normal(0,.13); x2=x+np.cos(a2)*l/n;y2=y-np.sin(a2)*l/n; segs.append((x,y,x2,y2,w*(1-.3*i/n),dp)); x,y,a=x2,y2,a2
            if dp>0 and i>0 and r.random()<.75: s=r.choice([-1,1]); br(x,y,a+s*r.uniform(.45,.95),l*r.uniform(.5,.72),w*.55,dp-1)
        if dp>0:
            for s in(-1,1): br(x,y,a+s*r.uniform(.2,.5),l*r.uniform(.62,.8),w*.62,dp-1)
    if kind=='bush':
        for k in range(7): br(S/2+r.normal(0,60),S-10,np.pi/2+r.normal(0,.5),150,7,4)
    else: br(S/2,S-10,np.pi/2,232,24,6)
    q=np.array([s[:4] for s in segs]); xa,xb=q[:,[0,2]].min(),q[:,[0,2]].max(); ya=q[:,[1,3]].min(); k=min(1.,(S/2-24)/max(S/2-xa,xb-S/2),(S-40)/(S-10-ya)); segs=[(S/2+(a-S/2)*k,S-10+(b-S+10)*k,S/2+(c-S/2)*k,S-10+(e-S+10)*k,w*k,dp) for a,b,c,e,w,dp in segs]
    segs.sort(key=lambda s:-s[5])
    for (x,y,x2,y2,w,dp) in segs:
        if dp>=4: d.line((x,y,x2,y2),fill=(74,62,56,255),width=int(max(2,w))); d.line((x+w*.3,y,x2+w*.3,y2),fill=(150,140,134,255),width=int(max(1,w*.3)))
        else:
            lit=np.clip(.55+(x2-S/2)/900+(S*.6-y2)/1500+r.normal(0,.1),.3,1); c=np.array([150,164,200])*(1-lit)+np.array([250,246,240])*lit
            if r.random()<.14: c=np.array([88,78,76])
            d.line((x,y,x2,y2),fill=tuple(int(v) for v in c)+(255,),width=int(max(3,w+1.5)))
    return im.resize((512,512),Image.LANCZOS)
at=Image.new('RGBA',(2048,1024))
for i,k in enumerate(['t','t','t','t','bush','bush','con','con']): at.paste(tree(90+i,k),((i%4)*512,(i//4)*512))
at.save(O+'trees.png'); at.resize((1024,512)).save(os.environ.get('SHOTD','.')+'/trees_prev.png')
