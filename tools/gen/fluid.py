"""Mo phong khoi/lua 3D (Navier-Stokes khong nen, giai ap suat bang FFT) roi render ra flipbook 8x8."""
import numpy as np, sys, os
from scipy.ndimage import map_coordinates, gaussian_filter as gf
from scipy.fft import rfftn, irfftn
from PIL import Image
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../project/assets/')
kind=sys.argv[1]; F=64; PX=224
N=(80,96,80); rng=np.random.default_rng({'fire':1,'smoke':2}[kind])
gx=np.stack(np.meshgrid(*[np.arange(n,dtype=np.float32) for n in N],indexing='ij'))
k=np.meshgrid(np.fft.fftfreq(N[0]),np.fft.fftfreq(N[1]),np.fft.rfftfreq(N[2]),indexing='ij'); lap=sum(2*np.cos(2*np.pi*a)-2 for a in k); lap[0,0,0]=1
def adv(q,v,dt,m='nearest'): return map_coordinates(q,gx-dt*v,order=1,mode=m,prefilter=False)
def proj(v):
    d=sum(np.roll(v[i],-1,i)-np.roll(v[i],1,i) for i in range(3))*.5
    p=irfftn(rfftn(d,workers=2)/lap,s=N,workers=2).astype(np.float32)
    for i in range(3): v[i]-=(np.roll(p,-1,i)-np.roll(p,1,i))*.5
    return v
def vort(v,e):
    D=lambda a,i:(np.roll(a,-1,i)-np.roll(a,1,i))*.5
    w=np.stack([D(v[2],1)-D(v[1],2),D(v[0],2)-D(v[2],0),D(v[1],0)-D(v[0],1)]); m=np.sqrt((w**2).sum(0)); g=np.stack([D(m,i) for i in range(3)]); g/=np.sqrt((g**2).sum(0))+1e-4
    return np.stack([g[1]*w[2]-g[2]*w[1],g[2]*w[0]-g[0]*w[2],g[0]*w[1]-g[1]*w[0]])*e
c=np.array([N[0]/2,7,N[2]/2]); r=gx-c[:,None,None,None]; R=np.sqrt((r**2).sum(0))+1e-3
ns=gf(rng.standard_normal(N),2.6).astype(np.float32); ns/=ns.std(); n2=gf(rng.standard_normal(N),1.3).astype(np.float32); n2/=n2.std()
v=np.zeros((3,)+N,np.float32); 
if kind=='fire':
    b=np.clip((13+3.2*ns-R)/3,0,1)*(gx[1]>2); den=b*1.6; T=b*(1.5+.3*n2); sp=5.0
else:
    b=np.clip((9+2.4*ns-R)/3,0,1)*(gx[1]>2); den=b*1.5; T=b*.35; sp=2.0
dr=r/R; v+=dr*np.exp(-(R/17)**2)*sp*(1+.55*ns); v[1]=np.abs(v[1])*1.25
# camera iso 35.26 do, anh sang tu phai-tren
el=np.radians(35.26); fw=np.array([0,-np.sin(el),-np.cos(el)]); up=np.array([0,np.cos(el),-np.sin(el)]); rt=np.array([1.,0,0])
L=np.array([.78,.55,-.10]); L/=np.linalg.norm(L); S=96
u=(np.arange(PX)+.5)/PX-.5; UU,VV=np.meshgrid(u*92,-(u*92)); base=np.array([N[0]/2,34,N[2]/2])
at=np.zeros((8*PX,8*PX,4),np.uint8)
def shade(den,T):
    l2=[]; 
    for a in range(3): l2.append(slice(None,None,2))
    d2=den[tuple(l2)]; g2=np.stack(np.meshgrid(*[np.arange(n,dtype=np.float32) for n in d2.shape],indexing='ij')); od=np.zeros_like(d2)
    for i in range(1,13): od+=map_coordinates(d2,g2+L[:,None,None,None].astype(np.float32)*i*1.6,order=1,mode='constant',prefilter=False)
    sh=np.exp(-od*.62); col=np.zeros((PX,PX,3),np.float32); tr=np.ones((PX,PX),np.float32)
    st=1.15
    for i in range(S):
        p=base[:,None,None]+rt[:,None,None]*UU+up[:,None,None]*VV+fw[:,None,None]*((i-S/2)*st)
        d=map_coordinates(den,p,order=1,mode='constant',prefilter=False)
        if d.max()<.004: continue
        s=map_coordinates(sh,p/2,order=1,mode='nearest',prefilter=False); a=1-np.exp(-np.clip(d,0,9)*.55*st)
        if kind=='fire':
            t=np.clip(map_coordinates(T,p,order=1,mode='constant',prefilter=False),0,2); al=np.array([.36,.30,.25]); e=np.stack([np.clip(t*2.7-.35,0,3),np.clip(t*1.9-.62,0,2.3)*.86,np.clip(t*1.5-.95,0,1.4)*.6],-1)
        else: al=np.array([.95,.95,.95]); e=0
        lit=s[...,None]*np.array([1.25,1.12,.95])*.95+np.array([.30,.34,.44])*(.55 if kind=='fire' else .95)
        col+=(tr*a)[...,None]*(al*lit+e); tr*=1-a
    A=1-tr; rgb=col/np.maximum(A,1e-3)[...,None]; rgb=rgb/(1+.22*rgb) if kind=='fire' else rgb*.80
    return np.dstack([np.clip(rgb,0,1)**(1/1.1),A])
sub=2
er=gf(rng.standard_normal(N),1.5).astype(np.float32)/.09*.5+gf(rng.standard_normal(N),4.).astype(np.float32); er=(er-er.mean())/er.std()
wall=np.minimum(np.minimum(gx[0],N[0]-1-gx[0]),np.minimum(gx[2],N[2]-1-gx[2])); wall=np.clip(np.minimum(wall,N[1]-1-gx[1])/9,0,1)
for fr in range(F):
    q=fr/F; out=shade(np.clip(den*(1+.35*er*min(1,.3+q))-(.05+.55*q**1.3)*(1+.55*er)*den.max()**.5*.55,0,None)*wall*(1-.45*q),T*wall); e=np.clip((.5-np.hypot(u[None,:],u[:,None]))*7,0,1); out[...,3]*=e*np.clip((F-1-fr)/16,0,1)**.8
    at[(fr//8)*PX:(fr//8+1)*PX,(fr%8)*PX:(fr%8+1)*PX]=(out*255).astype(np.uint8)
    dt=.95/(1+fr/16)+.12
    for _ in range(sub):
        q=vort(v,.42 if kind=='fire' else .25); q[1]+=T*.34-den*.012; v+=dt*q
        if kind=='fire': v[1]+=dt*.02*(den>.1)
        v=proj(v); v*=.984; v[1][gx[1]<2]=np.abs(v[1][gx[1]<2])*.3
        v=np.stack([adv(v[i],v,dt) for i in range(3)]); den=adv(den,v,dt,'constant')*(.991 if kind=='fire' else .987); er=adv(er,v,dt); T=adv(T,v,dt,'constant')*(.945 if kind=='fire' else .97); den[gx[1]<1]=0
    if fr%16==0: print(kind,fr,flush=True)
Image.fromarray(at).save(O+kind+'.png'); Image.fromarray(at).resize((896,896)).save(os.environ['SHOTD']+'/'+kind+'_prev.png'); print('done')
