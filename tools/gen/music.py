"""Nhac trailer tong hop bang code: 100 BPM, nhip 2.4 s/khuon. music.py -> trailer/raw/music.wav"""
import numpy as np, os, wave
from scipy.signal import butter,sosfilt,fftconvolve
SR=48000; B=.6; DUR=72.0; N=int(DUR*SR); rng=np.random.default_rng(4); L=np.zeros(N+SR*6); Rr=np.zeros(N+SR*6)
def f(x,lo=None,hi=None):
    if lo: x=sosfilt(butter(2,lo,'high',fs=SR,output='sos'),x)
    if hi: x=sosfilt(butter(2,hi,'low',fs=SR,output='sos'),x)
    return x
def put(t,x,g=1,pan=0):
    i=int(t*SR); 
    if i>=len(L): return
    x=x[:len(L)-i]; L[i:i+len(x)]+=x*g*(1-max(0,pan)); Rr[i:i+len(x)]+=x*g*(1+min(0,pan))
T=lambda d:np.arange(int(d*SR))/SR; hz=lambda m:440*2**((m-69)/12)
def string(m,d,br=1100,att=.5):
    t=T(d); x=sum(((hz(m)*(1+c)*t+rng.random()+.0018*np.sin(2*np.pi*(4.6+rng.random())*t))%1)*2-1 for c in(-.004,-.0015,.0018,.0045)); return f(x,60,br)*np.clip(t/att,0,1)*np.clip((d-t)/min(.6,d*.4),0,1)*.25
def piano(m,d=3.2,v=1):
    t=T(d); return sum(np.sin(2*np.pi*hz(m)*k*(1+.0004*k*k)*t)*np.exp(-t*(1.1+.7*k))/k**1.5 for k in range(1,8))*v*np.clip(t/.004,0,1)
def drum(d=1.1,lo=46,h=.35):
    t=T(d); return np.sin(2*np.pi*(lo*t+2.6*(1-np.exp(-t*26))))*np.exp(-t*4.6)*1.2+f(rng.standard_normal(len(t)),120,900)*np.exp(-t*22)*h
def tick(d=.09): t=T(d); return f(rng.standard_normal(len(t)),3500)*np.exp(-t*70)*.5
def rise(d): t=T(d); return f(rng.standard_normal(len(t)),500,6000)*(t/d)**3*.35+np.sin(2*np.pi*(80*t+90*t*t/d))*(t/d)**2*.12
def hit():
    t=T(4.5); return drum(4.5,34,.9)*1.3+f(rng.standard_normal(len(t)),hi=300)*np.exp(-t*2.2)*1.4+sum(np.sin(2*np.pi*hz(m)*t) for m in(26,38,45))*np.exp(-t*1.1)*.3
CH=[(38,[50,53,57]),(34,[50,53,58]),(41,[48,53,57]),(36,[48,52,55])]  # Dm Bb F C
bar=4*B; mel=[74,77,76,72, 74,69,70,72]
for i in range(int(round(DUR/bar))):
    t=i*bar; b,ch=CH[(i//1)%4]; s=i  # s: khuon
    if t>=DUR: break
    lev=.35 if s<3 else .6 if s<6 else .9 if s<13 else .5 if s<15 else .8 if s<18 else 1.15 if s<27 else .7
    put(t,string(b,bar+.5,500,.2),.55*lev); 
    for j,m in enumerate(ch): put(t,string(m,bar+.6,900+900*lev),.24*lev,(-.4,0,.4)[j])
    if s>=18: 
        for j,m in enumerate(ch): put(t,string(m+12,bar+.4,2600),.15*lev,(.4,0,-.4)[j])
    if s<6 or 13<=s<15 or s>=27: put(t,piano(mel[s%8]),.30); put(t+2*B,piano(mel[(s+3)%8]-12),.22,.3); put(t+3*B,piano(ch[2]+12),.15,-.3)
    if 3<=s<13 or 15<=s<27: put(t,drum(),.55*lev); 
    if 6<=s<13 or 15<=s<27:
        for k in(1.5,2,3,3.5): put(t+k*B,drum(.8,54),.42*lev)
        for k in range(16): m=b+12+(0,0,12,0,7,0,12,0)[k%8]; put(t+k*B/4,string(m,B/4*1.2,1600,.008),.30*lev,(-.3,.3)[k%2]); put(t+k*B/4,tick(),(.22 if k%4==2 else .09)*lev,.2)
    if 18<=s<27: put(t,string(b-12+12,bar,1500,.03),.5)
for t in map(float,os.environ.get('HITS','7.2,14.4,24.15,52.95,64.8').split(',')): put(t,hit(),.75); put(t-2.4,rise(2.4),.55)
n=T(3.0); ir=rng.standard_normal((2,len(n)))*np.exp(-n*1.9); out=[]
for x,h in((L,ir[0]),(Rr,ir[1])): w=fftconvolve(x,f(h,200,5000))[:len(x)]; w/=np.abs(w).max()+1e-9; x=x/np.abs(x).max(); out.append((x+w*.34)[:N])
y=np.stack(out,1); y=np.tanh(y/np.abs(y).max()*1.7); y*=np.clip((DUR-np.arange(N)/SR)/3,0,1)[:,None]*np.clip(np.arange(N)/SR/1.0,0,1)[:,None]; y=y/np.abs(y).max()*.8
o=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../trailer/raw/music.wav'); w=wave.open(o,'wb'); w.setparams((2,2,SR,0,'NONE','')); w.writeframes((y*32767).astype('<i2').tobytes()); print('nhac',DUR,'s')
