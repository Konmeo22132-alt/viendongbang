"""Sinh model linh + toan bo animation, nuong vao texture vi tri/phap tuyen (VAT)."""
import numpy as np, json, os
from math import sin, cos, pi, radians as rad
OUT=os.path.join(os.path.dirname(__file__),'../../project/assets')
V=lambda *a: np.array(a,float)
def Rx(d): a=rad(d); return np.array([[1,0,0],[0,cos(a),-sin(a)],[0,sin(a),cos(a)]])
def Ry(d): a=rad(d); return np.array([[cos(a),0,sin(a)],[0,1,0],[-sin(a),0,cos(a)]])
def Rz(d): a=rad(d); return np.array([[cos(a),-sin(a),0],[sin(a),cos(a),0],[0,0,1]])
E=lambda p,y,r: Ry(y)@Rx(p)@Rz(r)
nrm=lambda v: v/(np.linalg.norm(v)+1e-9)
# ---------- luoi ----------
verts=[];norms=[];cols=[];code=[];grp=[];bone=[];tris=[]
CL,TEAM,HEL,PLAIN=0,1,2,3
def add(v,n,f,b,c,cd=PLAIN,g=0):
    o=len(verts); verts.extend(v); norms.extend(n)
    for _ in v: cols.append(c);code.append(cd);grp.append(g);bone.append(b)
    tris.extend([(a+o,b_+o,c_+o) for a,b_,c_ in f])
def loft(b,rings,c,cd=PLAIN,g=0,n=8,axis='y',cap=True):
    """rings: (t, rx, rz, ox, oz) doc theo truc y (hoac z)"""
    v=[];nn=[];f=[]
    for (t,rx,rz,ox,oz) in rings:
        for k in range(n):
            a=2*pi*k/n; v.append(V(ox+rx*cos(a),t,oz+rz*sin(a))); nn.append(nrm(V(cos(a)/max(rx,1e-3),0,sin(a)/max(rz,1e-3))))
    R=len(rings); up=rings[-1][0]>rings[0][0]
    for i in range(R-1):
        for k in range(n):
            a=i*n+k;b2=i*n+(k+1)%n;c2=a+n;d=b2+n
            f+= [(a,c2,b2),(b2,c2,d)] if up else [(a,b2,c2),(b2,d,c2)]
    if cap:
        for e,s in ((0,-1),(R-1,1)):
            t,rx,rz,ox,oz=rings[e]; s2=s if up else -s; i0=len(v)
            v.append(V(ox,t,oz));nn.append(V(0,s2,0))
            for k in range(n): v.append(v[e*n+k].copy());nn.append(nrm(nn[e*n+k]+V(0,s2,0)))
            for k in range(n):
                q=(i0,i0+1+k,i0+1+(k+1)%n); f.append(q if s2<0 else (q[0],q[2],q[1]))
    if axis=='z':
        v=[V(p[0],-p[2],p[1]) for p in v]; nn=[V(p[0],-p[2],p[1]) for p in nn]
    add(v,nn,f,b,c,cd,g)
def box(b,c0,s,c,cd=PLAIN,g=0,R=None,taper=1.0):
    R=np.eye(3) if R is None else R; v=[];nn=[];f=[]
    for ax in range(3):
        for sg in (-1,1):
            u=(ax+1)%3;w=(ax+2)%3;o=len(v)
            for a,b_ in ((-1,-1),(1,-1),(1,1),(-1,1)):
                p=V(0,0,0);p[ax]=sg;p[u]=a;p[w]=b_
                q=p*np.array(s)/2
                if q[1]>0: q[0]*=taper;q[2]*=taper
                v.append(R@q+np.array(c0)); m=V(0,0,0);m[ax]=sg; nn.append(R@nrm(m+p*0.25))
            f+= [(o,o+2,o+1),(o,o+3,o+2)] if sg>0 else [(o,o+1,o+2),(o,o+2,o+3)]
    add(v,nn,f,b,c,cd,g)
cloth=(.60,.60,.56);vest=(.23,.25,.17);skin=(.72,.52,.40);boot=(.13,.11,.10);gun=(.09,.09,.10);wood=(.36,.22,.12);tm=(1,1,1);glove=(.16,.16,.15)
TH,SH,UA,FA=.44,.44,.30,.27
# than
loft('pelvis',[(-.10,.13,.10,0,0),(0,.165,.12,0,0),(.12,.15,.11,0,0)],cloth,CL)
loft('pelvis',[(.06,.17,.13,0,0),(.12,.17,.13,0,0)],vest)
for x in(-.17,.17): box('pelvis',(x,.0,.02),(.07,.15,.13),vest)
loft('chest',[(-.18,.145,.105,0,0),(0,.175,.12,0,0),(.17,.19,.12,0,0),(.25,.13,.09,0,0),(.29,.065,.065,0,.01)],cloth,CL)
loft('chest',[(-.14,.172,.14,0,0),(.05,.195,.155,0,0),(.19,.17,.14,0,0)],vest)
for i,x in enumerate((-.10,0,.10)): box('chest',(x,-.07,.165),(.085,.14,.06),(.20,.22,.15))
box('chest',(0,.06,-.20),(.27,.34,.13),(.21,.23,.16)); box('chest',(0,-.10,-.20),(.24,.10,.17),(.25,.26,.19))
box('chest',(0,.06,-.27),(.10,.10,.012),(.8,.1,.1),PLAIN,4);
# dau
loft('head',[(-.13,.05,.05,0,-.01),(-.05,.075,.09,0,.01),(.03,.08,.098,0,.005),(.10,.07,.085,0,0)],skin)
loft('head',[(.005,.115,.135,0,-.005),(.06,.12,.14,0,-.005),(.12,.10,.115,0,-.005),(.155,.05,.06,0,-.005)],vest,HEL,n=10)
box('head',(0,.035,.13),(.15,.035,.05),vest,HEL); box('head',(0,.0,.095),(.13,.045,.03),(.05,.05,.06))
box('head',(0,.115,-.006),(.26,.03,.075),(.85,.1,.1),PLAIN,4)
for s,x in(('L',1),('R',-1)):
    loft('ua'+s,[(.03,.062,.062,0,0),(-.10,.060,.060,0,0),(-UA,.047,.047,0,0)],cloth,CL)
    loft('ua'+s,[(-.09,.066,.066,0,0),(-.155,.064,.064,0,0)],tm,TEAM)
    loft('fa'+s,[(.02,.048,.048,0,0),(-.10,.047,.047,0,0),(-FA,.034,.034,0,0)],cloth,CL)
    box('fa'+s,(0,-FA-.04,0),(.06,.10,.075),glove)
    loft('th'+s,[(.04,.088,.092,0,0),(-.15,.085,.088,0,0),(-TH,.060,.064,0,0)],cloth,CL)
    loft('th'+s,[(-.18,.088,.090,0,0),(-.25,.080,.084,0,0)],tm,TEAM)
    box('th'+s,(0,-TH+.0,.06),(.10,.13,.05),vest)
    loft('sh'+s,[(.03,.062,.064,0,0),(-.14,.062,.066,0,-.012),(-SH+.02,.044,.046,0,0)],cloth,CL)
    loft('sh'+s,[(-.24,.054,.058,0,0),(-SH-.01,.05,.055,0,0)],boot)
    box('ft'+s,(0,-.035,.055),(.095,.09,.27),boot,taper=.85)
# sung (goc = bang cam, nong +Z)
G='wp'
box(G,(0,.0,.02),(.045,.075,.26),gun,g=1);box(G,(0,-.01,-.20),(.04,.085,.19),gun,g=1);box(G,(0,-.10,.10),(.035,.17,.06),gun,g=1,R=Rx(-14))
box(G,(0,.0,.25),(.045,.055,.22),wood,g=1);loft(G,[(.34,.012,.012,0,0),(.58,.012,.012,0,0)],gun,g=1,n=5,axis='z');box(G,(0,.06,.02),(.03,.045,.09),gun,g=1)
box(G,(0,.0,.05),(.065,.10,.40),gun,g=2);box(G,(0,-.01,-.22),(.05,.10,.20),gun,g=2);box(G,(.03,-.12,.08),(.13,.15,.16),vest,g=2);loft(G,[(.25,.018,.018,0,0),(.78,.016,.016,0,0)],gun,g=2,n=5,axis='z')
for x in(-.07,.07): box(G,(x,-.09,.55),(.015,.22,.015),gun,g=2,R=Rz(-x*300))
loft(G,[(-.55,.05,.05,0,-.06),(-.30,.033,.033,0,-.06),(.40,.033,.033,0,-.06)],(.20,.23,.15),g=3,n=7,axis='z');loft(G,[(.40,.03,.03,0,-.06),(.50,.062,.062,0,-.06),(.60,.055,.055,0,-.06),(.76,.01,.01,0,-.06)],(.24,.28,.15),g=3,n=7,axis='z');box(G,(0,-.02,.0),(.03,.11,.04),wood,g=3)
verts=np.array(verts);norms=np.array(norms);bone=np.array(bone);NV=len(verts)
# ---------- tu the ----------
D=dict(pp=V(0,.93,0),pr=V(0,0,0),cr=V(6,0,0),hd=V(0,0,0),fL=V(.11,.09,.04),fR=V(-.11,.09,-.04),aL=V(0,8,0),aR=V(0,-8,0),
 wl=V(-.10,.02,.22),wr=V(12,38,0),wroot=0.,hL=V(.0,-.02,.27),hR=V(0,-.05,0),free=0.,HL=V(.3,.8,.2),HR=V(-.3,.8,.2),k=V(0,0,0))
def P(b=None,**k):
    d={a:(v.copy() if hasattr(v,'copy') else v) for a,v in (b or D).items()}
    for a,v in k.items(): d[a]=np.array(v,float) if isinstance(v,(tuple,list)) else (v if hasattr(v,'shape') else float(v))
    return d
def mix(a,b,t): return {k:a[k]*(1-t)+b[k]*t for k in a}
def ik(o,t,l1,l2,pole):
    d=t-o; L=np.linalg.norm(d); L2=min(max(L,.05),(l1+l2)*.999); u=nrm(d); t=o+u*L2
    x=(l1*l1-l2*l2+L2*L2)/(2*L2); h=(max(l1*l1-x*x,0))**.5; p=nrm(pole-u*(pole@u)); return o+u*x+p*h,t
def limb(a,b,fw):
    y=nrm(a-b); z=nrm(fw-y*(fw@y)); x=np.cross(y,z); return np.stack([x,y,z],1)
def solve(p):
    B={}; PR=E(*p['pr']); pp=p['pp']; B['pelvis']=(PR,pp)
    CR=PR@E(*p['cr']); ch=pp+PR@V(0,.10,0)+CR@V(0,.20,0); B['chest']=(CR,ch)
    HR=CR@E(*p['hd']); B['head']=(HR,ch+CR@V(0,.29,.01)+HR@V(0,.12,.015))
    WL=ch+CR@p['wl']; WR=E(*p['wr']); 
    if p['wroot']<.5: WR=Ry(p['pr'][1]+0*p['cr'][1])@WR
    else: WR=CR@WR
    B['wp']=(WR,WL)
    fw=PR@V(0,0,1)
    for s,x in(('L',1),('R',-1)):
        hip=pp+PR@V(.095*x,-.04,0); an=p['f'+s]
        kn,an=ik(hip,an,TH,SH,PR@V(.18*x+p['k'][0]*x*4,0,1-1.2*min(1,p['k'][0]*1.7))); 
        B['th'+s]=(limb(hip,kn,fw+PR@V(0,.3,0)),hip); B['sh'+s]=(limb(kn,an,fw+PR@V(0,.3,0)),kn); B['ft'+s]=(E(*p['a'+s]),an)
        sh=ch+CR@V(.205*x,.17,0); tg=(WL+WR@p['h'+s])*(1-p['free'])+p['H'+s]*p['free']
        el,wr=ik(sh,tg,UA,FA+.04,CR@V(.55*x,-1,-.35))
        B['ua'+s]=(limb(sh,el,CR@V(0,0,1)),sh); B['fa'+s]=(limb(el,wr,CR@V(0,0,1)),el)
    return B
def bake(p):
    B=solve(p); v=np.zeros((NV,3)); n=np.zeros((NV,3))
    for b,(R,o) in B.items():
        m=bone==b; v[m]=verts[m]@R.T+o; n[m]=norms[m]@R.T
    return v,n
aim=dict(wl=V(-.115,.20,.25),wr=V(0,0,0))
# khoa tu the
stand=P(cr=(6,0,0)); 
aimS=P(pp=(0,.89,0),pr=(0,-28,0),cr=(10,14,0),hd=(-6,14,-8),fL=(.13,.09,.20),fR=(-.13,.09,-.20),aL=(0,0,0),aR=(0,-35,0),**aim); aimS['wr']=V(0,28,0)
crI=P(pp=(0,.50,-.05),cr=(14,0,0),pr=(8,0,0),fL=(.13,.09,.24),fR=(-.12,.10,-.30),aR=(40,0,0),hd=(-14,0,0))
aimC=P(crI,cr=(8,10,0),pr=(8,-22,0),hd=(-10,12,-8),wl=(-.115,.20,.25)); aimC['wr']=V(0,22,0)
prI=P(pp=(0,.13,0),pr=(84,0,0),cr=(-24,0,0),hd=(-48,0,0),fL=(.20,.08,-.88),fR=(-.20,.08,-.86),aL=(75,25,0),aR=(75,-25,0),wl=(-.10,.27,.16),wr=(-2,0,0),k=(.6,0,0))
back=P(pp=(0,.13,0),pr=(-88,0,0),cr=(-2,0,0),hd=(8,25,0),fL=(.20,.09,.80),fR=(-.13,.09,.82),aL=(-65,30,0),aR=(-65,-30,0),free=1,HL=(.55,.06,-.42),HR=(-.42,.06,-.05),wl=(-.42,.1,-.02),wr=(0,60,90))
face=P(prI,pp=(0,.12,0),cr=(2,0,0),hd=(4,40,0),free=1,HL=(.38,.05,.95),HR=(-.45,.05,.25),wl=(-.4,.5,.03),wr=(0,-50,90))
hunch=P(pp=(0,.78,0),pr=(22,0,0),cr=(26,0,0),hd=(-22,0,0))
def gait(p0,ph,stride,lift,bob,tw,back_=False):
    p=P(p0); h=p0['pp'][1]
    for s,x,o in(('L',1,0),('R',-1,pi)):
        a=ph+o; z=cos(a)*stride*(-1 if back_ else 1); y=max(0,-sin(a))*lift
        p['f'+s]=V(.09*x,.09+y,z); p['a'+s]=V(max(0,-sin(a))*55-(12 if cos(a)>.6 else 0),0,0)
    p['pp']=V(0,h+bob*abs(sin(ph))-bob*.5,p0['pp'][2]); p['pr']=p0['pr']+V(0,cos(ph)*tw*(1 if back_ else -1),0); p['cr']=p0['cr']+V(0,cos(ph)*tw*1.8*(-1 if back_ else 1),0)
    return p
def rec(p,i): # giat sung
    k=[1,.55,.2,0][i%4]; q=P(p); q['wl']=p['wl']+V(0,.004,-.045)*k; q['wr']=p['wr']+V(-3.5,0,0)*k; q['cr']=p['cr']+V(-3,0,0)*k; return q
def br(p,ph,a=1): q=P(p); q['cr']=p['cr']+V(1.2*sin(ph)*a,0,0); q['pp']=p['pp']+V(0,.004*sin(ph)*a,0); return q
def keys(ks,n): # [(t,pose)]
    o=[]
    for i in range(n):
        t=i/(n-1)
        for (t0,a),(t1,b) in zip(ks,ks[1:]):
            if t<=t1+1e-9: u=(t-t0)/(t1-t0); u=u*u*(3-2*u); o.append(mix(a,b,u)); break
    return o
W=2*pi; clips={}
def C(name,poses,fps,loop=True): clips[name]=(poses,fps,loop)
C('idle',[br(P(stand,hd=(0,28*sin(W*i/20),0)),W*i/20) for i in range(20)],8)
C('walk',[gait(stand,W*i/16,.34,.13,.03,6) for i in range(16)],15)
rn=P(pp=(0,.88,0),pr=(14,0,0),cr=(12,0,0),hd=(-18,0,0),wl=(-.08,.03,.24),wr=(16,48,0))
C('run',[gait(rn,W*i/14,.52,.36,.075,11) for i in range(14)],20)
cw=P(hunch,pp=(0,.70,0),wl=(-.11,.12,.25),wr=(6,16,0))
C('crouch_walk',[gait(cw,W*i/16,.33,.14,.03,6) for i in range(16)],17)
C('aim',[br(aimS,W*i/8) for i in range(8)],6); C('fire',[rec(aimS,i) for i in range(4)],24)
C('crouch',[br(P(crI,hd=(-14,22*sin(W*i/16),0)),W*i/16) for i in range(16)],7)
C('crouch_aim',[br(aimC,W*i/8) for i in range(8)],6); C('crouch_fire',[rec(aimC,i) for i in range(4)],24)
low=P(crI,pp=(0,.40,-.10),pr=(16,0,0),cr=(38,0,0),hd=(18,0,0),wl=(-.06,.0,.18),wr=(-50,20,0))
C('cower',[br(low,W*i/8,2) for i in range(8)],14)
C('prone',[br(prI,W*i/8,.5) for i in range(8)],5); C('prone_fire',[rec(prI,i) for i in range(4)],24)
def crawl(ph):
    p=P(prI); p['pr']=prI['pr']+V(0,9*sin(ph),0); s=sin(ph)
    p['fL']=V(.24+.10*max(0,s),.08,-.72+.22*max(0,s)); p['fR']=V(-.24-.10*max(0,-s),.08,-.72+.22*max(0,-s)); p['wl']=prI['wl']+V(0,-.05+.05*s,.0); p['wr']=V(-4,40,0); return p
C('crawl',[crawl(W*i/16) for i in range(16)],15)
rl=P(crI,cr=(20,0,0),hd=(10,-8,0),wl=(-.08,.04,.24),wr=(-28,30,0)); rl2=P(rl,hL=(.10,-.32,.04)); rl3=P(rl,hL=(0,-.17,.12))
C('reload',keys([(0,rl),(.25,rl3),(.45,rl2),(.65,rl3),(.8,rl3),(1,rl)],22),11,False)
t0=P(aimS,pr=(0,-50,0),cr=(-12,-10,0),hd=(0,50,0),free=1,HL=(.25,1.35,.45),HR=(-.35,1.75,-.35),wl=(.05,-.05,.2),wr=(40,60,0)); t1=P(aimS,pr=(8,18,0),cr=(24,10,0),free=1,HL=(.35,.95,-.05),HR=(-.05,1.35,.70),wl=(.05,-.05,.2),wr=(40,60,0))
C('throw',keys([(0,aimS),(.4,t0),(.58,t1),(.75,t1),(1,aimS)],20),18,False)
kn=P(pp=(0,.55,-.08),pr=(-18,20,0),cr=(-14,0,8),hd=(20,0,0),free=.6,fL=(.14,.09,.15),fR=(-.12,.09,-.18),HL=(.5,.8,.1),HR=(-.45,.7,-.1))
C('die_back',keys([(0,aimS),(.35,kn),(.75,back),(.85,P(back,pp=(0,.17,-.02))),(1,back)],18),20,False)
kf=P(pp=(0,.45,.08),pr=(35,-10,0),cr=(30,0,-8),hd=(25,0,0),free=.6,fL=(.14,.09,-.2),fR=(-.13,.09,-.3),aL=(50,0,0),aR=(50,0,0),HL=(.35,.35,.45),HR=(-.3,.4,.3))
C('die_front',keys([(0,aimS),(.35,kf),(.75,face),(1,face)],18),20,False)
def wr_(i):
    a=W*i/20; p=P(back,HL=(.05,.30,-.12),HR=(-.06,.31,-.05)); p['fL']=V(.16,.09+.0*sin(a),.55+.16*sin(a)); p['fR']=V(-.15,.09,.72-.10*sin(a)); p['pr']=back['pr']+V(0,0,7*sin(a)); p['hd']=V(10+8*sin(2*a),15*sin(a),0); p['aL']=V(-10,0,0); return p
C('wounded',[wr_(i) for i in range(20)],9)
dg=P(hunch,pp=(0,.70,-.05),pr=(30,0,0),cr=(30,0,0),hd=(-20,0,0),free=1,HL=(.17,.42,.42),HR=(-.17,.42,.42),wl=(0,.05,-.25),wr=(90,0,0),wroot=1)
C('drag',[gait(dg,W*i/16,.26,.10,.02,7,True) for i in range(16)],14)
C('dragged',[P(back,pr=(-74,0,3*sin(W*i/8)),cr=(-6,0,0),HL=(.17,.42,-.72),HR=(-.17,.42,-.72),hd=(20,12*sin(W*i/8),0)) for i in range(8)],8)
hk=P(crI,pp=(0,.44,-.05),pr=(16,0,0),cr=(32,0,0),hd=(12,0,0),free=1,wl=(0,.05,-.25),wr=(90,0,0),wroot=1)
C('heal',[P(hk,HL=(.10+.05*sin(W*i/12),.30+.05*cos(W*i/12),.52),HR=(-.08,.28+.05*sin(W*i/12*2),.50-.04*cos(W*i/12))) for i in range(12)],11)
vt=P(pp=(0,1.15,.1),pr=(35,0,0),cr=(20,0,0),free=.5,fL=(.18,.75,-.25),fR=(-.15,.95,.30),HL=(.25,.85,.35),HR=(-.3,1.2,.2))
C('vault',keys([(0,rn),(.45,vt),(1,rn)],14),18,False)
C('get_up',keys([(0,prI),(.4,P(crI,pp=(0,.38,0),pr=(45,0,0))),(.75,crI),(1,stand)],14),16,False)
C('dazed',[P(gait(P(hunch,cr=(18,0,0)),W*i/20,.20,.10,.03,10),hd=(20,20*sin(W*i/20),12*sin(W*i/20))) for i in range(20)],11)
blow=P(pp=(0,1.0,0),pr=(-60,0,40),cr=(10,20,0),free=1,fL=(.35,1.15,.55),fR=(-.15,.75,.65),HL=(.6,1.2,-.2),HR=(-.6,1.0,-.35))
C('blown',keys([(0,aimS),(.3,blow),(.8,back),(1,back)],16),20,False)
C('sit',[P(pp=(0,.42,0),pr=(0,0,0),fL=(.13,.05,.42),fR=(-.13,.05,.42),wl=(-.06,-.02,.22),wr=(-35,30,0)) for _ in range(1)],1)
meta={};fr=[];fn=[]
for k,(ps,fps,loop) in clips.items():
    meta[k]=dict(s=len(fr),n=len(ps),fps=fps,loop=loop)
    for p in ps: v,n=bake(p); mn=v[:,1].min(); v[:,1]+=max(0,-.03-mn); fr.append(v); fn.append(n)
F=len(fr); fr=np.array(fr);fn=np.array(fn)
a=np.ones((F,NV,4),np.float16);a[...,:3]=fr; a.tofile(OUT+'/sol_pos.bin')
b=np.full((F,NV,4),255,np.uint8);b[...,:3]=np.clip(fn*127.5+127.5,0,255); b.tofile(OUT+'/sol_nrm.bin')
np.concatenate([np.array(cols,np.float32),np.array(code,np.float32)[:,None],np.array(grp,np.float32)[:,None]],1).tofile(OUT+'/sol_vtx.bin')
np.array(tris,np.int32).tofile(OUT+'/sol_idx.bin')
json.dump(dict(verts=NV,frames=F,tris=len(tris),clips=meta),open(OUT+'/soldier.json','w'))
print(NV,len(tris),F,'min y per clip',{k:round(float(fr[m['s']:m['s']+m['n'],:,1].min()),2) for k,m in meta.items()})
