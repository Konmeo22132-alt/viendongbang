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
