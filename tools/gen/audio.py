import numpy as np, os, wave
from scipy.signal import butter, sosfilt
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../project/assets/'); SR=32000; rng=np.random.default_rng(3)
def f(x,lo=None,hi=None):
    if lo: x=sosfilt(butter(2,lo,'high',fs=SR,output='sos'),x)
    if hi: x=sosfilt(butter(2,hi,'low',fs=SR,output='sos'),x)
    return x
t_=lambda d:np.arange(int(d*SR))/SR; nz=lambda d:rng.standard_normal(int(d*SR))
def tail(x,d,k=.35,hi=1800):  # vang ngoai troi
    y=np.zeros(len(x)+int(d*SR)); y[:len(x)]=x
    for i in range(14): o=int(rng.uniform(.03,d*.8)*SR); e=f(x,hi=hi*np.exp(-i/9))*k*np.exp(-o/SR*4/d); y[o:o+len(e)]+=e
    return y
def save(n,x,pk=.9):
    x=np.tanh(x/np.abs(x).max()*1.6); x=x/np.abs(x).max()*pk; k=int(.01*SR); 
    if not n.startswith('loop'): x[-k*8:]*=np.linspace(1,0,k*8)
    w=wave.open(O+n+'.wav','wb'); w.setparams((1,2,SR,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
def shot(body,crack,d,lo):
    t=t_(d); x=f(nz(d),lo=700)*np.exp(-t*crack)*1.3+f(nz(d),hi=900)*np.exp(-t*body)*2.2+np.sin(2*np.pi*(lo*t+30*(1-np.exp(-t*30))/30))*np.exp(-t*28)*1.1; x[:20]*=np.linspace(0,1,20); return x
for i in range(3): save(f'rifle{i}',tail(shot(38+4*i,95+10*i,.22,95+9*i),.8))
for i in range(2): save(f'mg{i}',tail(shot(30,75+12*i,.24,72+7*i),.8,.4))
save('cannon',tail(shot(9,30,.7,42),1.9,.5,900))
def boom(d,k,sub):
    t=t_(d); x=f(nz(d),hi=240)*np.exp(-t*k)*5+f(nz(d),lo=300,hi=3500)*np.exp(-t*k*3.2)*1.2+np.sin(2*np.pi*sub*t*(1-.25*t/d))*np.exp(-t*k*1.2)*1.3
    db=np.zeros(len(t)); 
    for _ in range(60): o=int(rng.uniform(.25,d*.8)*SR); l=int(rng.uniform(.005,.03)*SR); l=min(l,len(t)-o); db[o:o+l]+=rng.standard_normal(l)*np.exp(-np.arange(l)/l*4)*rng.uniform(.05,.3)*np.exp(-o/SR)
    return x+f(db,lo=900)
save('boom0',tail(boom(1.9,3.2,36),1.6,.35,600)); save('boom1',tail(boom(1.4,4.6,48),1.2,.35,900)); save('grenade',tail(boom(.8,8,70),.9,.35,1500))
t=t_(.9); save('rpg',f(nz(.9),lo=250,hi=3800)*np.exp(-t*3)*(1-np.exp(-t*60))+shot(20,60,.9,80)*.8)
for i in range(3): t=t_(.16); save(f'hit{i}',f(nz(.16),lo=500+500*i,hi=4500)*np.exp(-t*48),.6)
t=t_(.25); save('crack',f(nz(.25),lo=2200)*np.exp(-t*70)+f(nz(.25),lo=900,hi=2500)*np.exp(-t*22)*.25,.6)
d=3.5;t=t_(d+.5); x=f(nz(d+.5),hi=500)*(np.exp(-((t-1)/.9)**2))*2+f(nz(d+.5),lo=200,hi=2200)*np.exp(-t*1.2)*np.clip(f(nz(d+.5),hi=14)*60,0,1.5); save('collapse',x)
def loop(n,x,pk):
    k=SR//2; y=x[:-k].copy(); w=np.linspace(0,1,k); y[:k]=x[:k]*w**.5+x[-k:]*(1-w)**.5; save('loop_'+n,y,pk)
t=t_(6.5); lf=1+.5*np.sin(2*np.pi*t/6)+.3*np.sin(2*np.pi*t/2); loop('wind',f(nz(6.5),lo=120,hi=520)*lf,.35)
t=t_(2.5); e=sum(np.sign(np.sin(2*np.pi*28*k*t+k))*1/k for k in(1,2,3)); loop('engine',f(e,hi=260)+f(nz(2.5),lo=60,hi=700)*.8*(1+.6*np.sin(2*np.pi*14*t)),.5)
t=t_(.12); save('click',np.sin(2*np.pi*900*t)*np.exp(-t*110),.3)
t=t_(.5); save('radio',f(nz(.5),lo=900,hi=2600)*np.exp(-t*7)*.6+np.sin(2*np.pi*1250*t)*(t<.07)*.8,.3)
