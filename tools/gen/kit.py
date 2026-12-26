"""Bo dung hinh hoc cho xe co. Dinh: pos3 nrm3 uv2 layer col3"""
import numpy as np, os
from math import pi
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../project/assets/')
class M:
    def __init__(s): s.d=[]
    def quad(s,p,c,l=7,uvs=.5):
        p=[np.array(q,float) for q in p]; n=np.cross(p[1]-p[0],p[2]-p[0]); n/=np.linalg.norm(n)+1e-9; ax=int(np.argmax(abs(n))); u,w=[(2,1),(0,2),(0,1)][ax]
        for t in range(1,len(p)-1):
            for q in (p[0],p[t+1],p[t]): s.d.append([*q,*n,q[u]*uvs,-q[w]*uvs,l,*c])
    def box(s,c0,sz,c,l=7,b=.0,ry=0,rx=0):
        x,y,z=np.array(sz)/2; B=min(b,x*.9,y*.9,z*.9); q=[]
        T=lambda p:(R@np.array(p,float))+np.array(c0)
        a=np.radians(ry);k=np.radians(rx); R=np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]])@np.array([[1,0,0],[0,np.cos(k),-np.sin(k)],[0,np.sin(k),np.cos(k)]])
        X,Z=x-B,z-B
        top=[(-X,y,-Z),(-X,y,Z),(X,y,Z),(X,y,-Z)]; m=[(-x,y-B,-z),(-x,y-B,z),(x,y-B,z),(x,y-B,-z)]; bo=[(-x,-y,-z),(-x,-y,z),(x,-y,z),(x,-y,-z)]
        s.quad([T(p) for p in top],c,l)
        for i in range(4):
            j=(i+1)%4; s.quad([T(m[i]),T(bo[i]),T(bo[j]),T(m[j])],c,l)
            if B>0: s.quad([T(top[i]),T(m[i]),T(m[j]),T(top[j])],c,l)
    def prism(s,prof,x0,x1,c,l=7,inset=0,y_in=1e9):
        """prof: da giac (z,y) nguoc chieu kim dong ho nhin tu +x; inset thu hep phia tren y_in"""
        f=lambda x,z,y:(x-(np.sign(x)*inset if y>y_in else 0),y,z)
        a=[f(x1,z,y) for z,y in prof]; b=[f(x0,z,y) for z,y in prof]; n=len(prof)
        ar=sum(prof[i][0]*prof[(i+1)%n][1]-prof[(i+1)%n][0]*prof[i][1] for i in range(n))
        if ar>0: a.reverse();b.reverse()
        s.quad(a,c,l); s.quad(b[::-1],c,l)
        for i in range(n): j=(i+1)%n; s.quad([a[j],a[i],b[i],b[j]],c,l)
    def cyl(s,c0,r,h,c,ax='x',n=12,l=7,r2=None):
        r2=r if r2 is None else r2; e={'x':((0,1,0),(0,0,1),(1,0,0)),'y':((0,0,1),(1,0,0),(0,1,0)),'z':((1,0,0),(0,1,0),(0,0,1))}[ax]; u,v,w=[np.array(k,float) for k in e]; c0=np.array(c0,float)
        A=[c0-w*h/2+(u*np.cos(t)+v*np.sin(t))*r for t in np.arange(n)*2*pi/n]; B=[c0+w*h/2+(u*np.cos(t)+v*np.sin(t))*r2 for t in np.arange(n)*2*pi/n]
        s.quad(B,c,l); s.quad(A[::-1],c,l)
        for i in range(n): j=(i+1)%n; s.quad([A[i],A[j],B[j],B[i]],c,l)
    def save(s,name):
        a=np.array(s.d,np.float32)
        a.tofile(O+name+'.msh'); print(name,len(a)//3,'tris')
