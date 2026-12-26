# nghen.py tre_ms rung_ms mat% [giay_bat_dau_dut giay_dut] : cau UDP 127.0.0.1:24600 -> 24555, gia lap VPN cham, mat goi, dut mang
import socket,sys,time,random,heapq,select
d,j,l=[float(x) for x in sys.argv[1:4]]; o=[float(x) for x in sys.argv[4:6]] or [1e9,0]
a=socket.socket(2,2); a.bind(('127.0.0.1',24600)); a.setblocking(0); up={}; q=[]; n=0; st=[0,0,0]; t0=None; big=0; T=float(sys.argv[6]) if len(sys.argv)>6 else 100; b0=time.time()
def push(s,dst,b):
    global n,t0,big
    now=time.time(); t0=t0 or now; big=max(big,len(b)); st[0]+=1
    if o[0]<now-t0<o[0]+o[1]: st[2]+=1; return
    if random.random()*100<l: st[1]+=1; return
    n+=1; heapq.heappush(q,(now+(d+random.random()*j)/1000,n,s,dst,b))
while time.time()-b0<T:
    r,_,_=select.select([a]+list(up.values()),[],[],max(0,min(.05,(q[0][0]-time.time()) if q else .05)))
    for s in r:
        try: b,f=s.recvfrom(65535)
        except OSError: continue
        if s is a:
            if f not in up: u=socket.socket(2,2); u.bind(('127.0.0.1',0)); u.setblocking(0); up[f]=u
            push(up[f],('127.0.0.1',24555),b)
        else: push(a,next(k for k,v in up.items() if v is s),b)
    while q and q[0][0]<=time.time():
        _,_,s,dst,b=heapq.heappop(q)
        try: s.sendto(b,dst)
        except OSError: pass
print('cau: goi %d, mat %d, dut %d, goi lon nhat %d byte, phien %d'%(*st,big,len(up)))
