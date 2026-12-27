"""Nhac trailer dien anh, tong hop bang code. 100 BPM, Re thu. -> trailer/raw2/nhac.wav. Moc giay khop voi tools/phim_kich.py"""
import numpy as np, os, wave
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000; B=.6; BAR=2.4; DUR=80.4; N=int(DUR*SR); rng=np.random.default_rng(7)
T=lambda d:np.arange(int(d*SR))/SR; hz=lambda m:440*2**((m-69)/12)
def f(x,lo=None,hi=None,o=2):
    if lo: x=sosfilt(butter(o,lo,'high',fs=SR,output='sos'),x)
    if hi: x=sosfilt(butter(o,hi,'low',fs=SR,output='sos'),x)
    return x
class Bus:
    def __init__(s): s.x=np.zeros((2,N+SR*8))
    def put(s,t,y,g=1,pan=0):
        i=int(round(t*SR)); 
        if i<0 or i>=s.x.shape[1]: return
        y=y[:s.x.shape[1]-i]; s.x[0,i:i+len(y)]+=y*g*np.cos((pan+1)*np.pi/4)*1.414; s.x[1,i:i+len(y)]+=y*g*np.sin((pan+1)*np.pi/4)*1.414
STR,LOW,KEY,DRM,FX=[Bus() for _ in range(5)]
def env(t,d,a,r): return np.clip(t/a,0,1)*np.clip((d-t)/r,0,1)
def saw(fr,t,n=5,w=.006):
    y=0; vib=.0016*np.sin(2*np.pi*(4.8+rng.random()*.8)*t+rng.random()*6)
    for c in np.linspace(-w,w,n): y=y+(((fr*(1+c)*t+vib+rng.random())%1)*2-1)
    return y/n
def st(m,d,br=1500,a=.35,r=.5,sw=None): # day: sw = [dau,cuoi] cuong do
    t=T(d); y=f(saw(hz(m),t,6),max(40,hz(m)*.7),br)*env(t,d,a,min(r,d*.5))
    if sw: y*=np.linspace(sw[0],sw[1],len(t))
    return y
def stac(m,g=1): t=T(.24); return f(saw(hz(m),t,4,.004),70,1300+1500*g)*np.clip(t/.006,0,1)*np.exp(-t*13)
def piano(m,d=4,v=1):
    t=T(d); return sum(np.sin(2*np.pi*hz(m)*k*(1+.00035*k*k)*t+k)*np.exp(-t*(.75+.55*k))/k**1.45 for k in range(1,9))*np.clip(t/.005,0,1)*v+f(rng.standard_normal(len(t)),300,1800)*np.exp(-t*60)*.05
def horn(m,d,a=.12): # ken dong: hoa am mo dan theo luc
    t=T(d); e=env(t,d,a,.35); y=0
    for k in range(1,12): y=y+np.sin(2*np.pi*hz(m)*k*t+.004*k*np.sin(2*np.pi*5.2*t))*e**(1+k*.22)/k**.9
    return np.tanh(y*.8)*.5
def braam(m=26,d=3.4): # tieng gam
    t=T(d); e=np.clip(t/.05,0,1)*np.exp(-t*1.15); y=sum(saw(hz(q),t,5,.009)*g for q,g in((m,1),(m+12,.8),(m+19,.5),(m+24,.4))); y=np.tanh(y*(1+4*e)); z=f(y,30,420)+f(y,300,2400)*np.exp(-t*3.2)*.8
    return z*e
def taiko(p=1,d=1.5): t=T(d); return np.sin(2*np.pi*(44*p*t+3.0*(1-np.exp(-t*24))))*np.exp(-t*4.0)*1.3+f(rng.standard_normal(len(t)),90,700)*np.exp(-t*18)*.7+f(rng.standard_normal(len(t)),1500,5000)*np.exp(-t*70)*.18
def snare(): t=T(.5); return f(rng.standard_normal(len(t)),400,5200)*np.exp(-t*17)*.7+np.sin(2*np.pi*175*t)*np.exp(-t*24)*.5
def tick(hi=True): t=T(.10); return f(rng.standard_normal(len(t)),4200 if hi else 2200)*np.exp(-t*(110 if hi else 75))
def boom(d=6): t=T(d); return np.tanh((np.sin(2*np.pi*(31*t+4.5*(1-np.exp(-t*9))))*np.exp(-t*.9)*1.6+f(rng.standard_normal(len(t)),25,240)*np.exp(-t*1.7)*2.2+f(rng.standard_normal(len(t)),700,4000)*np.exp(-t*9)*.35)*1.3)
def rise(d,g=1): t=T(d); u=t/d; return (f(rng.standard_normal(len(t)),900,7500)*u**3*.5+saw(90,t*(1+u*.55),5,.01)*u**2.4*.32)*np.clip((d-t)/.012,0,1)*g
def rev(d): return rise(d)[::1]*0+f(rng.standard_normal(int(d*SR)),200,3500)*(np.arange(int(d*SR))/(d*SR))**5*.7
def down(d=2.6): t=T(d); return np.sin(2*np.pi*np.cumsum(np.linspace(150,24,len(t)))/SR)*np.exp(-t*.9)*np.clip(t/.01,0,1)
def choir(m,d,g=(.3,1)): # giong nguoi: rang cua qua cong huong
    t=T(d); s=saw(hz(m),t,7,.007); y=sum(sosfilt(butter(1,[q*.88,q*1.12],'band',fs=SR,output='sos'),s)*k for q,k in((420,1),(800,.7),(2500,.25))); return y*env(t,d,.8,.9)*np.linspace(g[0],g[1],len(t))*2
DM,BB,GM,AA,FF,CC=[38,53,57,62],[34,53,58,62],[31,55,58,62],[33,52,57,61],[29,53,57,60],[36,52,55,60]
# ===== I. 0-16.8 im lang
t=T(17); d0=sum(saw(hz(m),t,5,.004)*g for m,g in((26,1),(38,.6),(45,.25))); STR.put(0,f(d0,30,260)*env(t,17,4,.05)*np.linspace(.35,1,len(t)),.62)
for x,m,v in((1.2,74,.8),(3.0,81,.7),(4.8,82,.8),(6.0,81,.55),(7.2,77,.7),(9.6,74,.8),(10.8,77,.6),(12.0,76,.8),(13.2,73,.65)): KEY.put(x,piano(m,5),.23*v,rng.uniform(-.4,.4)); KEY.put(x+.03,piano(m-24,5),.09*v)
for i,c in enumerate((DM,BB,GM,AA)): 
    for k,m in enumerate(c[1:]): STR.put(7.2+i*BAR-(.2),st(m+12,BAR+.7,1400+i*500,.8,.7),(.05,.075,.10,.13)[i],(-.5,0,.5)[k])
for i in range(24): KEY.put(9.6+i*.3,tick(i%2==0),.05+.007*i,.35*(-1)**i)
for i in range(6): DRM.put(9.6+i*1.2,taiko(.9),.25+.06*i)
FX.put(13.2,rise(3.6),.75)
FX.put(16.8,boom(3)*.6,.35)  # vong lai trong man den
# ===== II. 18-39.6 nam vung dat
O2=18.0; seq=[DM,BB,GM,AA,DM,BB,FF,CC,AA]
for i,c in enumerate(seq):
    t0=O2+i*BAR; lv=.55+.05*i
    STR.put(t0,st(c[0]+12,BAR+.3,700,.05,.3),.34*lv); LOW.put(t0,st(c[0],BAR+.2,300,.05,.3),.5*lv)
    for k,m in enumerate(c[1:]): STR.put(t0,st(m,BAR+.4,1300+i*170,.12,.4),.15*lv,(-.55,0,.55)[k])
    for k in range(16):
        m=c[0]+24+(0,0,12,0,7,0,12,3 if c in(DM,GM) else 4)[k%8]; STR.put(t0+k*B/4,stac(m,lv),(.44 if k%4==0 else .30)*lv,(-.45,.45)[k%2]); KEY.put(t0+k*B/4,tick(k%4!=2),(.16 if k%4==2 else .07)*lv,.3)
    for k,g in((0,1),(1.5,.5),(2,.75),(3,.5),(3.5,.6)): DRM.put(t0+k*B,taiko(1 if k==0 else 1.25),.62*g*lv)
    if i>=4:
        for k in(1,3): DRM.put(t0+k*B,snare(),.20*lv)
for t0,m in((18.0,26),(22.8,22),(27.6,26),(30.0,22),(32.4,29),(34.8,24)): LOW.put(t0,braam(m),.80); FX.put(t0,boom(4),.42); FX.put(t0-1.2,rev(1.2),.5)
for x,d,m in((22.8,1.2,62),(24.0,.6,69),(24.6,2.8,70),(27.6,1.2,69),(28.8,.6,65),(29.4,2.8,64),(32.4,1.2,65),(33.6,.6,72),(34.2,2.9,74),(37.2,2.2,73)): STR.put(x,horn(m-12,d+.15),.30,-.2); STR.put(x,horn(m-24,d+.15),.22,.2)
FX.put(36.05,boom(4),.5); FX.put(37.2,rise(2.4),.7)
# ===== III. 39.6-46.8 bay len: trong ngung, day dang
for i,c in enumerate((BB,CC,DM)):
    t0=39.6+i*BAR; sw=((.45,.6),(.6,.85),(.85,1.2))[i]
    LOW.put(t0,st(c[0],BAR+.4,260,.15,.4),.55)
    for o in(0,12): 
        for k,m in enumerate(c[1:]): STR.put(t0,st(m+o,BAR+.6,2200+900*i,.3,.6,sw),.17,(-.6,0,.6)[k])
    for k,m in enumerate(c[1:]): STR.put(t0,choir(m+12,BAR+.7,sw),.16,(.5,0,-.5)[k])
    for k in range(16): STR.put(t0+k*B/4,stac(c[1+(0,1,2,1)[k%4]]+12+(12 if k%8>3 else 0),.6),.20*sw[0],(-.4,.4)[k%2])
for x,d,m in((39.6,1.8,74),(41.4,.6,77),(42.0,1.8,79),(43.8,.6,76),(44.4,2.4,81)): STR.put(x,st(m,d+.4,4200,.15,.4),.26); STR.put(x,horn(m-12,d+.2),.17)
FX.put(39.6,boom(5),.35); FX.put(44.4,rise(2.4),1.0)
for k in range(8): DRM.put(45.6+k*.15,taiko(1.5),.12+.06*k)
# ===== IV. 46.8-61.2 don dap
O4=46.8
for i,c in enumerate((DM,BB,GM,AA,DM,BB)):
    t0=O4+i*BAR; LOW.put(t0,braam(c[0]-12 if c[0]>33 else c[0],2.6),.62); LOW.put(t0,st(c[0],BAR+.1,320,.02,.1),.5); FX.put(t0,boom(3),.36)
    for k,m in enumerate(c[1:]):
        STR.put(t0,st(m,BAR+.3,2600,.05,.3),.17,(-.6,0,.6)[k]); STR.put(t0,st(m+12,BAR+.3,4200,.05,.3),.13,(.6,0,-.6)[k]); STR.put(t0,choir(m+12,BAR+.4,(.8,1)),.17,(.5,0,-.5)[k])
    for k in range(16):
        m=c[0]+24+(0,12,7,12,0,12,8,7)[k%8]; STR.put(t0+k*B/4,stac(m,1.2),.50 if k%4==0 else .36,(-.5,.5)[k%2]); STR.put(t0+k*B/4,stac(m-12,1),.34); KEY.put(t0+k*B/4,tick(k%4!=2),.20 if k%4==2 else .10,.3)
    for k,g in((0,1.1),(.75,.5),(1.5,.8),(2,.9),(2.75,.5),(3,.8),(3.5,.7),(3.75,.6)): DRM.put(t0+k*B,taiko(1 if k in(0,2) else 1.3),.72*g,rng.uniform(-.25,.25))
    for k in(1,3): DRM.put(t0+k*B,snare(),.34)
for x,d,m in((46.8,1.2,74),(48.0,.6,81),(48.6,1.8,82),(50.4,.6,81),(51.0,.6,77),(51.6,1.2,79),(52.8,.6,82),(53.4,1.2,81),(54.6,1.8,76),(56.4,1.2,74),(57.6,.6,81),(58.2,1.2,86),(59.4,1.8,84)): 
    for o,g in((-12,.32),(-24,.26)): STR.put(x,horn(m+o,d+.12,.05),g,(.15,-.15)[o==-12])
    STR.put(x,st(m,d+.3,5200,.04,.3),.22)
FX.put(58.8,boom(5),.6)
for k in range(8): DRM.put(60.0+k*.15,snare(),.12+.05*k)
FX.put(58.8,rise(2.4)*.8,.6)
# ===== V. 61.2 nha do: hoi tho, roi sap
LOW.put(61.2,braam(26,5),.95); FX.put(61.2,boom(5),.6)
for k in range(6): DRM.put(61.4+k*.2,taiko(1.1),.35)
FX.put(62.7,boom(7),1.0); FX.put(62.7,down(4),.7); LOW.put(62.7,braam(22,5.5),.8)
for k,m in enumerate((50,57,62,65,69)): STR.put(62.7,choir(m,5.2,(1,.25)),.26,(-.6,.6,0,-.3,.3)[k]); STR.put(62.7,st(m+(12 if k>1 else 0),4.9,1900,.2,2.5,(1,.3)),.17,(.5,-.5,0,.3,-.3)[k])
# 67.2-73.2 mot nguoi
t=T(7); STR.put(66.6,f(saw(hz(38),t,5,.004)+.5*saw(hz(45),t,5,.004),40,300)*env(t,7,1.2,1.2),.42)
for x,m,v in((67.5,74,1),(68.7,81,.85),(69.9,82,.95),(70.8,81,.6),(71.4,77,.75),(72.3,76,.8)): KEY.put(x,piano(m,5),.30*v); KEY.put(x+.02,piano(m-24,5),.13*v)
STR.put(67.8,st(62,2.6,1500,.8,.8),.15); STR.put(70.2,st(58,3.2,1500,.8,1.0),.15)
# 73.2 ten
FX.put(72.0,rise(2.4)*.9,.7); FX.put(73.2,rev(1.2),.8)
LOW.put(74.4,braam(26,5.8),1.0); FX.put(74.4,boom(6),1.0)
for k,m in enumerate((38,50,57,62,69,74)): STR.put(74.4,st(m,5.4,2600,.03,3.6,(1,.35)),.17,(-.6,.6,0,-.3,.3,0)[k]); STR.put(74.4,choir(max(m,50),5.4,(1,.3)),.13)
KEY.put(75.6,piano(74,5),.24); KEY.put(76.8,piano(81,5),.20); KEY.put(78.0,piano(86,4),.15)
# ===== tron
n=T(4.2); ir=rng.standard_normal((2,len(n)))*np.exp(-n*1.35); ir=np.stack([f(q,180,4600) for q in ir]); ir/=np.sqrt((ir**2).sum(1,keepdims=True))
out=0
for bus,g,w in((STR,1.0,.42),(LOW,.85,.10),(KEY,1.0,.60),(DRM,1.0,.22),(FX,1.0,.20)):
    x=bus.x*g; wet=np.stack([fftconvolve(x[c],ir[c])[:x.shape[1]] for c in(0,1)]); out=out+x+wet*w
y=out[:,:N]; t=np.arange(N)/SR
cut=np.ones(N); i=int(16.8*SR); j=int(17.95*SR); cut[i:j]=np.maximum(.10,np.exp(-(t[i:j]-16.8)*7)); y=y*cut  # im bat truoc phan II
y=np.tanh(y*.95)*np.clip(t/1.5,0,1)*np.clip((DUR-t)/1.6,0,1); y=y/np.abs(y).max()*.9
p=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../trailer/raw2/nhac.wav'); w=wave.open(p,'wb'); w.setparams((2,2,SR,0,'NONE','')); w.writeframes((y.T*32767).astype('<i2').tobytes()); w.close()
for a in range(0,80,6): s=y[:,a*SR:(a+6)*SR]; print(a,'%.1f dB'%(20*np.log10(np.sqrt((s**2).mean())+1e-9)),end=' | ')
