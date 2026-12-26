# Cay 3D: than va canh la khoi, tan la nhieu cum la xep quanh khoi. Luoi cao ~1 don vi, goc o y=0
# python trees3.py assets -> tla.png (cum la) + t3_<vung>_<0..7>.msh  (pos3 nrm3 uv2 do_dung_dua col3)
import numpy as np,sys; from PIL import Image,ImageDraw
A=sys.argv[1]+'/'; pi=np.pi
# ---------- anh cum la: 4x2 o 256. 0 la tron 1 canh suong 2 la kim 3 tau dua 4 la dai 5 canh kho 6 vo cay 7 dac
Z=1024
def cell(f,seed): r=np.random.default_rng(seed); im=Image.new('RGBA',(Z,Z),(128,128,128,0)); f(ImageDraw.Draw(im),r); return im.resize((256,256),Image.LANCZOS)
def G(v): v=int(np.clip(v,0,255)); return (v,v,v,255)
def c_leaf(d,r): # vai nhanh toa ra tu giua, la moc hai ben, mep rach
    L=[]
    for q in range(7):
        a=q*2*pi/7+r.normal(0,.22); ln=r.uniform(270,430)
        for i in range(9):
            t=(i+1)/9; x,y=Z/2+np.cos(a)*ln*t,Z/2+np.sin(a)*ln*t
            for s in(-1,1): L.append((t,x,y,a+s*r.uniform(.5,1.15),r.uniform(92,138)*(1.15-.45*t)))
        L.append((1.1,x,y,a,85))
    L.sort(key=lambda k:-k[0])
    for t,x,y,a,l in L:
        w=l*.34; u=np.array([np.cos(a),np.sin(a)]); v=np.array([-u[1],u[0]]); c=np.array([x,y]); g=r.uniform(140,232)*(.80+.2*t)
        for s,k in((1,1.),(-1,.80)): d.polygon([tuple(c),tuple(c+v*w*s+u*l*.35),tuple(c+v*w*s*.75+u*l*.68),tuple(c+u*l)],fill=G(g*k))
def twig(d,r,frost):
    def br(x,y,a,l,w,k):
        for i in range(3):
            a2=a+r.normal(0,.16); x2,y2=x+np.cos(a2)*l/3,y+np.sin(a2)*l/3; g=r.uniform(205,250) if frost and k<4 else r.uniform(105,150); d.line((x,y,x2,y2),fill=G(g),width=int(max(8 if frost else 6,w))); x,y,a=x2,y2,a2
            if k>0:
                for s in(-1,1):
                    if r.random()<.85: br(x,y,a+s*r.uniform(.35,.95),l*r.uniform(.5,.72),w*.6,k-1)
    for q in range(5): br(Z/2,Z/2,q*2*pi/5+r.normal(0,.2),250,20 if frost else 16,3 if frost else 2)
def c_need(d,r): # canh thong ria xuong: goc o canh tren giua, moc xuong duoi
    d.line((Z/2,10,Z/2,Z-60),fill=G(120),width=22)
    for i in range(150):
        t=i/149; y=20+t*(Z-90); L=(430*(1-t)**.65+40)
        for s in(-1,1): x=Z/2+s*L*r.uniform(.72,1); d.line((Z/2,y,x,y+L*.42+r.normal(0,14)),fill=G(r.uniform(120,225)),width=17)
def c_palm(d,r):
    for i in range(74):
        t=i/73; y=14+t*(Z-40); L=430*np.sin(pi*min(1,t*.86+.12))**.7
        for s in(-1,1): d.polygon([(Z/2,y-8),(Z/2+s*L,y+L*.40+r.normal(0,12)),(Z/2,y+13)],fill=G(r.uniform(135,225)*(1 if s>0 else .86)))
    d.line((Z/2,0,Z/2,Z-20),fill=G(240),width=20)
def c_blade(d,r):
    for i in range(46): a=r.uniform(0,2*pi); l=r.uniform(260,490); w=r.uniform(20,34); u=np.array([np.cos(a),np.sin(a)]); v=np.array([-u[1],u[0]]); c=np.array([Z/2,Z/2])+r.normal(0,60,2); d.polygon([tuple(c),tuple(c+u*l*.4+v*w),tuple(c+u*l),tuple(c+u*l*.4-v*w)],fill=G(r.uniform(140,235)))
def c_bark(d,r):
    d.rectangle((0,0,Z,Z),fill=G(170))
    for i in range(420): x=r.uniform(0,Z); y=r.uniform(-100,Z); d.line((x,y,x+r.normal(0,16),y+r.uniform(60,240)),fill=G(r.uniform(95,225)),width=int(r.uniform(6,18)))
def c_solid(d,r):
    d.rectangle((0,0,Z,Z),fill=G(150))
    for i in range(900): x,y=r.uniform(0,Z,2); q=r.uniform(16,46); d.ellipse((x-q,y-q*.6,x+q,y+q*.6),fill=G(r.uniform(105,215)))
at=Image.new('RGBA',(1024,512))
for i,f in enumerate([c_leaf,lambda d,r:twig(d,r,True),c_need,c_palm,c_blade,lambda d,r:twig(d,r,False),c_bark,c_solid]): at.paste(cell(f,40+i),(i%4*256,i//4*256))
at.save(A+'tla.png',optimize=True)
def UV(c,u,v): m=.012; return ((c%4+m+u*(1-2*m))/4,(c//4+m+v*(1-2*m))/2)
nz=lambda v:v/(np.linalg.norm(v)+1e-9)
class T:
    def __init__(s,seed): s.d=[]; s.sh=[]; s.cs=False; s.r=np.random.default_rng(seed)
    def tri(s,P,N,U,C,F):
        if np.linalg.norm(np.cross(P[1]-P[0],P[2]-P[0]))<1e-9: return
        for p,n,u,c,f in zip(P,N,U,C,F): s.d.append([*p,*n,*u,f,*np.clip(c,0,1)]); s.sh.append(True)
    def quad(s,p,n,cell,c,f,uv=None):
        uv=uv or [(0,0),(1,0),(1,1),(0,1)]
        if not isinstance(n,list): n=[n]*4
        if not isinstance(c,list): c=[c]*4
        if not isinstance(f,list): f=[f]*4
        for t in((0,1,2),(0,2,3)): s.tri([p[i] for i in t],[n[i] for i in t],[UV(cell,*uv[i]) for i in t],[c[i] for i in t],[f[i] for i in t])
    def limb(s,a,b,ra,rb,c,n=5,cell=6):
        a,b=np.array(a,float),np.array(b,float); w=nz(b-a); u=nz(np.cross(w,[.3,.2,1] if abs(w[1])>.7 else [0,1,0])); v=np.cross(w,u); L=np.linalg.norm(b-a)
        for i in range(n):
            t0,t1=2*pi*i/n,2*pi*(i+1)/n; d0,d1=u*np.cos(t0)+v*np.sin(t0),u*np.cos(t1)+v*np.sin(t1); s.quad([b+d0*rb,b+d1*rb,a+d1*ra,a+d0*ra],[d0,d1,d1,d0],cell,c,[b[1]*.25,b[1]*.25,a[1]*.25,a[1]*.25],[(i/n,0),((i+1)/n,0),((i+1)/n,min(1,L*3)),(i/n,min(1,L*3))])
    def blob(s,c,R,col,cell=7,n=6,m=3): # loi dac, sam, che lo hong
        c,R=np.array(c,float),np.array(R,float); g=[[np.array([np.sin(pi*j/m)*np.cos(2*pi*i/n+j*.4),np.cos(pi*j/m),np.sin(pi*j/m)*np.sin(2*pi*i/n+j*.4)])*(1+.12*np.sin(i*2.3+j*1.7)) for i in range(n+1)] for j in range(m+1)]
        for j in range(m+1): g[j][n]=g[j][0]
        col=np.array(col)
        for j in range(m):
            for i in range(n):
                q=[g[j][i],g[j][i+1],g[j+1][i+1],g[j+1][i]]; s.quad([c+k*R for k in q],[nz(k) for k in q],cell,[col*(.72+.28*k[1]) for k in q],[c[1]*.4]*4,[(i/n,j/m),((i+1)/n,j/m),((i+1)/n,(j+1)/m),(i/n,(j+1)/m)])
    def cards(s,c,R,n,q,cols,cell=0,lo=-.75,bot=.62,flat=.0): # cum la phu mat khoi
        c,R=np.array(c,float),np.array(R,float); r=s.r
        n0_=len(s.d)
        for i in range(n):
            y=1-(i+.5)/n*(1-lo); a=i*2.39996+r.normal(0,.25); k=np.sqrt(max(0,1-y*y)); o=np.array([k*np.cos(a),y,k*np.sin(a)]); p=c+o*R*r.uniform(.80,1.0); f=nz(o+r.normal(0,.42,3)+np.array([0,flat,0])); u=nz(np.cross(f,r.normal(0,1,3))); v=np.cross(f,u); z=q*r.uniform(.8,1.2); n0=nz(o+np.array([0,.25,0])); col=np.array(cols[r.integers(len(cols))])*r.uniform(.88,1.1)*(bot+(1-bot)*(y+1)/2)
            s.quad([p-u*z-v*z,p+u*z-v*z,p+u*z+v*z,p-u*z+v*z],n0,cell,col,p[1]*.6+.2)
        if s.cs:
            for i in range(n0_,len(s.d)): s.sh[i]=False
    def save(s,name,H=None):
        a=np.array(s.d,np.float32)
        if H: a[:,:3]*=H/a[:,1].max()
        a.tofile(A+name+'.msh'); q=np.array(s.sh); b=a[q]
        if s.cs: b.tofile(A+name+'s.msh') # luoi bong: bo cum la, phong loi
        return len(a)//3,len(b)//3
def h(*c): return [np.array(x)/255. for x in c]
def skel(t,H,sp,n,wc,r0=.030,top=.92,seg=3): # than + canh lon, tra ve dau canh
    r=t.r; p=np.zeros(3); d=np.array([r.normal(0,.05),1,r.normal(0,.05)]); E=[]
    for i in range(seg): q=p+nz(d)*H/seg; t.limb(p,q,r0*(1-.22*i),r0*(1-.22*(i+1)),wc,6); p=q; d+=np.array([r.normal(0,.10),0,r.normal(0,.10)])
    a0=r.uniform(0,6)
    for i in range(n): a=a0+i*2*pi/n+r.normal(0,.25); l=sp*r.uniform(.8,1.15); y=r.uniform(.30,.75); e=p+np.array([np.cos(a)*l,sp*y,np.sin(a)*l]); b=p-np.array([0,H*r.uniform(0,.22),0]); m=(b+e)/2+np.array([0,-.02,0]); t.limb(b,m,r0*.42,r0*.30,wc,4); t.limb(m,e,r0*.30,r0*.14,wc,4); E.append(e)
    E.append(p+np.array([0,sp*top,0])); t.limb(p,E[-1],r0*.38,r0*.12,wc,4); return E
def broad(seed,cols,wc,H=.34,sp=.20,n=5,k=11,R=.155,cell=0,core=True,keep=1.,ht=.80,q=.072):
    t=T(seed); t.cs=core; E=skel(t,H,sp,n,wc)
    for i,e in enumerate(E):
        g=R*t.r.uniform(.85,1.15)*(1.12 if i==len(E)-1 else 1); rr=(g,g*.80,g)
        if core: t.blob(e,np.array(rr)*.74,cols[0]*.55)
        t.cards(e,rr,int(k*1.25*keep),q*1.05,cols,cell)
    return t,ht
def frosty(seed,ht=.80,H=.30,sp=.21,n=6):
    t=T(seed); wc=h((104,90,84))[0]; E=skel(t,H,sp,n,wc,.027)
    for e in E: t.cards(e,(.15,.125,.15),9,.112,h((206,212,224),(186,196,218),(218,220,224)),1,bot=.72)
    for e in E[:-1]: t.cards(e*np.array([.55,.92,.55]),(.10,.08,.10),3,.10,h((200,210,234)),1,bot=.7)
    return t,ht
def con(seed,a,b,tiers=9,w=.215,ht=1.0,tip=None):
    t=T(seed); t.limb((0,0,0),(0,.30,0),.024,.018,h((86,66,50))[0],6); r=t.r
    for i in range(tiers):
        k=i/(tiers-1); y=.17+.74*k; R=w*(1-k)**.82+.030; n=int(round(9-4*k)); dr=.115*(1-.45*k)
        # non trong che lo hong
        for j in range(6): a0,a1=2*pi*j/6,2*pi*(j+1)/6; ap=np.array([0,y+dr*.75,0]); p0,p1=[np.array([np.cos(x)*R*.72,y-dr*.35,np.sin(x)*R*.72]) for x in(a0,a1)]; o=nz(np.array([np.cos((a0+a1)/2),.5,np.sin((a0+a1)/2)])); t.tri([ap,p0,p1],[o]*3,[UV(7,.5,0),UV(7,0,1),UV(7,1,1)],[a*.62,a*.42,a*.42],[y*.4]*3)
        for j in range(n):
            x=2*pi*(j+.5*(i%2))/n+r.normal(0,.10); o=np.array([np.cos(x),0,np.sin(x)]); s=np.array([-o[2],0,o[0]]); wd=R*.50+.018; p=np.array([0,y+dr*.35,0])+o*R*.12; e=np.array([0,y-dr*r.uniform(.55,.9),0])+o*R*r.uniform(.95,1.12); N=nz(o+np.array([0,.8,0])); c0=a*r.uniform(.80,1.0); c1=(b if tip is None else tip)*r.uniform(.85,1.1); up=np.array([0,.02,0])
            t.quad([p-s*wd,p+s*wd,e+s*wd-up,e-s*wd-up],N,2,[c0,c0,c1,c1],[y*.5,y*.5,y*.5+.25,y*.5+.25])
    t.cards((0,.955,0),(.02,.035,.02),3,.035,[b if tip is None else tip],2); return t,ht
def palm(seed,cols,H=.70,n=14,L=.36,ht=.84,lean=.09,tr=(134,106,76)):
    t=T(seed); r=t.r; wc=h(tr)[0]; p=np.zeros(3); a=r.uniform(0,6); D=np.array([np.cos(a),0,np.sin(a)])
    for i in range(7): k=(i+1)/7; q=D*lean*k*k+np.array([0,H*k,0]); t.limb(p,q,.026-.012*(i/7),.021-.012*(i/7),wc*(.86+.2*(i%2)),6); p=q
    for i in range(n):
        x=2*pi*i/n*1.0+r.normal(0,.12); el=[.75,.30,-.05][i%3]+r.normal(0,.08); o=np.array([np.cos(x),0,np.sin(x)]); s=np.array([-o[2],0,o[0]]); l=L*r.uniform(.85,1.1); P=[p+np.array([0,.01,0])]; c=np.array(cols[r.integers(len(cols))])*r.uniform(.85,1.1)
        for j in range(1,5): an=el-j*.42; P.append(P[-1]+(o*np.cos(an)+np.array([0,np.sin(an),0]))*l/4)
        for j in range(4):
            W=.095; f0,f1=P[j],P[j+1]; dd=np.array([0,W*.42,0]); u0,u1=j/4,(j+1)/4; fl=[.5+.12*j]*2+[.62+.12*j]*2
            for sd in(-1,1): N=nz(np.array([0,1,0])+s*sd*.45+o*.2); t.quad([f0,f0+s*sd*W-dd,f1+s*sd*W-dd,f1],N,3,[c*.8,c*.95,c,c*.9],[fl[0],fl[1],fl[2],fl[3]],[(.5,u0),(.5+.5*sd,u0),(.5+.5*sd,u1),(.5,u1)])
    for i in range(4): x=i*pi/2+.4; t.blob(p+np.array([np.cos(x)*.022,-.022,np.sin(x)*.022]),(.017,.02,.017),h((150,110,60))[0],7,5,2)
    return t,ht
def bush(seed,cols,cell=0,n=5,R=.20,k=9,core=True,ht=.52,q=.115):
    t=T(seed); t.cs=core; r=t.r
    for i in range(n):
        a=i*2*pi/n+r.normal(0,.3); d=(.24 if i else 0)*r.uniform(.7,1.2); c=np.array([np.cos(a)*d,R*r.uniform(.70,1.05),np.sin(a)*d]); g=R*r.uniform(.8,1.1)
        t.limb((c[0]*.3,0,c[2]*.3),c,.012,.006,h((92,74,56))[0],4)
        if core: t.blob(c,np.array((g,g*.85,g))*.74,cols[0]*.5)
        t.cards(c,(g,g*.85,g),k,q,cols,cell,lo=-.35)
    return t,ht
def fronds(seed,cols,n=13,L=.50,W=.075,ht=.5,cell=7,el=1.05,cur=.42,stalk=0.): # chuoi, duong xi, luoi ho
    t=T(seed); r=t.r; b=np.array([0,stalk,0])
    if stalk: t.limb((0,0,0),b,.040,.026,h((132,140,74))[0],6)
    for i in range(n):
        x=i*2.39996; e0=el*r.uniform(.72,1.18); o=np.array([np.cos(x),0,np.sin(x)]); s=np.array([-o[2],0,o[0]]); l=L*r.uniform(.75,1.1); P=[b]; c=np.array(cols[i%len(cols)])*r.uniform(.85,1.12)
        for j in range(1,5): an=e0-j*cur; P.append(P[-1]+(o*np.cos(an)+np.array([0,np.sin(an),0]))*l/4)
        w=[.25,.85,1.,.72,.06]
        for j in range(4):
            for sd in(-1,1): N=nz(np.array([0,1,0])+s*sd*.35+o*.25); u=np.array([0,-W*.30,0]); q=1.0 if sd>0 else .84; t.quad([P[j],P[j]+(s*sd*W+u)*w[j],P[j+1]+(s*sd*W+u)*w[j+1],P[j+1]],N,cell,[c*.72*q,c*q,c*q,c*.85*q],.3+.15*j,[(.5,j/4),(.5+.5*sd,j/4),(.5+.5*sd,(j+1)/4),(.5,(j+1)/4)])
    return t,ht
def bamboo(seed,cols,n=11,ht=.98):
    t=T(seed); r=t.r
    for i in range(n):
        a=i*2.4; d=.075*np.sqrt(i/n)*1.6; o=np.array([np.cos(a),0,np.sin(a)]); H=r.uniform(.72,1.); c=np.array(h((128,146,66),(150,156,82),(104,130,58))[i%3]); p=o*d; bend=r.uniform(.05,.20)
        for j in range(4): k=(j+1)/4; q=o*(d+bend*k**2.3)+np.array([0,H*k*(1-.10*k*k),0]); t.limb(p,q,.0085,.0070-.0012*j,c*(.9+.15*(j%2)),4); p=q; j>0 and t.cards(q,(.075,.06,.075),3+(j>1),.082,cols,4,bot=.75)
    return t,ht
def dead(seed,c,H=.36,sp=.24,n=5,ht=.78,tw=True,cell=5,tc=None):
    t=T(seed); wc=h(c)[0]; E=skel(t,H,sp,n,wc,.032); r=t.r
    for e in E:
        for _ in range(3): t.limb(e*np.array([.8,.95,.8]),e+np.array([r.normal(0,.07),r.uniform(.02,.12),r.normal(0,.07)]),.006,.0025,wc*1.05,3)
        if tw: t.cards(e,(.10,.09,.10),4,.11,[tc if tc is not None else wc*1.5],cell,bot=.85)
    return t,ht
def pole(seed,c,ht=.92):
    t=T(seed); r=t.r; wc=h(c)[0]; p=np.zeros(3)
    for i in range(4): q=np.array([r.normal(0,.008),.25*(i+1),r.normal(0,.008)]); t.limb(p,q,.032-.006*i,.026-.006*i if i<3 else .002,wc*(.9+.2*(i%2)),6); p=q
    for i in range(13): y=r.uniform(.22,.92); a=r.uniform(0,6.3); l=r.uniform(.04,.15)*(1.1-y); t.limb((0,y,0),(np.cos(a)*l,y+r.uniform(-.04,.03),np.sin(a)*l),.008,.003,wc,3)
    return t,ht
gold=h((226,170,46),(244,196,70),(200,136,34)); org=h((214,108,36),(192,84,28),(236,148,54)); red=h((184,58,34),(210,84,42),(152,44,30)); bir=h((214,208,196))[0]; brn=h((104,80,62))[0]
gr=h((78,124,52),(98,148,62),(62,104,44)); pg=h((84,140,58),(108,160,72),(66,118,50)); ds=h((136,142,78),(160,160,96),(112,120,64))
B=dict(
 bang=[frosty(1),frosty(5,.74,.33,.18,5),frosty(9,.78,.34,.19,5),frosty(14,.82,.28,.24,7),bush(5,h((198,206,222),(216,220,226)),1,5,.19,7,False,.44,.13),bush(6,h((190,198,216),(212,216,224)),1,4,.17,7,False,.40,.12),con(7,h((52,72,58))[0],h((66,88,70))[0],tip=h((226,232,240))[0]),con(8,h((46,66,54))[0],h((60,80,64))[0],8,.235,.96,tip=h((236,240,246))[0])],
 thu=[broad(1,gold,bir,.36,.19,5),broad(5,org,brn,.32,.21,6,ht=.76),broad(9,red,brn,.34,.19,5,ht=.74),broad(4,gold+org[2:],bir,.38,.17,5,9,ht=.82),bush(5,h((150,118,50),(178,136,56),(116,104,50))),bush(6,red+gold[2:]),con(7,h((50,72,44))[0],h((92,112,60))[0]),con(8,h((58,76,46))[0],h((108,118,62))[0],8,.23,.95)],
 cat=[palm(1,ds,.68),palm(2,h((144,146,80),(168,162,98)),.54,13,.34,.66),broad(3,ds,h((124,98,72))[0],.26,.25,6,10,.135,ht=.58),dead(4,(142,120,94),.30,.26,5,.68),bush(5,h((186,168,110),(206,186,130)),5,4,.17,8,False,.34,.13),fronds(6,h((142,154,108),(164,168,124)),15,.42,.045,.34,7,1.15,.16),palm(7,ds,.80,13,.31,.96),broad(8,h((130,132,72),(156,148,86)),h((124,98,72))[0],.24,.27,6,9,.13,ht=.54)],
 lua=[palm(11,pg,.72,15,.38,.90,.14),palm(12,pg,.62,15,.38,.78,.10),broad(13,gr,brn,.30,.22,6,12,.165,ht=.76),fronds(14,h((110,158,62),(88,138,54),(140,176,84)),11,.56,.105,.58,7,1.15,.40,.16),bush(15,gr),fronds(16,h((96,150,60),(74,126,50),(122,168,78)),17,.46,.060,.38,3,1.10,.44),bamboo(17,h((104,142,56),(136,166,76),(84,118,48))),bamboo(18,h((116,150,60),(146,172,82)),9,.90)],
 tro=[dead(1,(62,53,50)),dead(2,(70,60,56),.30,.26,6,.72),dead(3,(56,48,45),.40,.20,4,.76,False),dead(4,(66,56,52),.34,.25,6,.82),bush(5,h((92,82,78),(70,62,60)),5,4,.17,7,False,.34,.13),dead(6,(60,52,48),.16,.20,4,.46,False),pole(7,(58,50,46)),pole(8,(68,58,53),.80)])
for k,L in B.items(): print(k,[t.save(f't3_{k}_{i}',ht) for i,(t,ht) in enumerate(L)])
