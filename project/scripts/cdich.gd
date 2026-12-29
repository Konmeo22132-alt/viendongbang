class_name Cdich
# Chien dich hai nguoi: chiem dan 10 vung, moi vung mot tran voi luat rieng. Quan song sot di tiep, thang thi chon mot phan thuong
# mp ban do goc trong Maps.L; pos cho tren ban do lon (1000x560); lk vung ke; ex quan them cho moi nguoi; wv huong cac dot
const RL:={hold="Đánh chiếm",wave="Thủ trước từng đợt",convoy="Hộ tống đoàn xe",raze="Đột kích ban đêm",kill="Phá trận địa pháo",hq="Tổng tấn công"}
const R:=[
{n="Xóm Đèo",mp=0,pos=[120,190],lk=[1,2,3],win="hold:AB:30",sky="dawn",post="hold",d="Cửa ngõ của cả vùng. Mỗi người lo một điểm: chiếm A và B rồi cùng giữ trong 30 giây.",goal=["Chiếm điểm A","Chiếm điểm B","Giữ cả hai trong 30 giây"],own={A=1,B=1},
 talk=[[3,"lam","Hai tiểu đội, hai con đường. Đừng dồn hết vào một chỗ."],[40,"vy","Bí ý thì chỉ chỗ cho nhau trên bản đồ. Tôi thấy cả đấy."]]},
{n="Ngã Sáu",mp=1,pos=[300,95],lk=[0,2,5],win="wave:A:5",sky="day",post="waves",ex=["eng"],own={A=0},wv=[[-4,-91],[91,0],[-91,0]],d="Năm đợt địch tới từ bắc, đông, tây, mỗi đợt đều báo hướng trước. Mất điểm A quá 40 giây là thua.",goal=["Đẩy lùi 5 đợt tấn công","Không để mất A quá 40 giây"],
 talk=[[3,"bach","Có một phút trước khi họ tới. Đào hào trước, nói chuyện sau."]]},
{n="Đèo Pháo",mp=2,pos=[285,250],lk=[0,1,3,4,6],win="kill:sph",sky="dusk",post="war",ex=["fpv"],d="Bốn khẩu pháo nấp sau dãy núi tây bắc, bắn là lộ vòng đỏ. Mỗi người có một drone Ong, số còn lại phải đánh lên tận nơi.",goal=["Phá bốn khẩu pháo tự hành"],
 talk=[[3,"vy","Bốn khẩu, sau núi tây bắc. Một người giữ chân bộ binh, một người lo pháo."]]},
{n="Sông Bùn",mp=6,pos=[115,385],lk=[0,2,4],win="convoy:B:3",sky="rain",post="static",d="Bốn xe chở dân phải sang bờ đông, mỗi người giữ hai xe. Đưa ba xe tới điểm B. Dọn đường trước, xe đi sau.",goal=["Đưa 3 xe tới điểm B","Không mất quá 1 xe"],
 talk=[[3,"lam","Trên xe là dân. Quét sạch hai cây cầu rồi hãy cho xe chạy."]]},
{n="Rừng Kho",mp=7,pos=[270,450],lk=[2,3,6,7],win="raze:depot:2",sky="night",post="hold",dem=true,ex=["eng"],d="Địch đang ngủ. Mỗi người lẻn tới một kho, đếm ba hai một rồi cùng nổ súng. Trời tối nên địch nhìn rất gần.",goal=["Phá 2 kho đạn trước khi trời sáng"],
 talk=[[3,"bach","Một kho phía tây, một kho phía đông. Ai chưa tới nơi thì đừng ho."]]},
{n="Vòng Đá",mp=13,pos=[490,140],lk=[1,6,9],win="wave:B:6",sky="dusk",post="waves",ex=["eng"],own={B=0},wv=[[10,-91],[91,-10],[10,-91],[91,-10]],d="Vòng núi đá chỉ có vài lối vào. Sáu đợt, đợt cuối có thiết giáp. Giữ điểm B.",goal=["Đẩy lùi 6 đợt tấn công","Không để mất B quá 40 giây"],
 talk=[[3,"bach","Chỗ này một người giữ bắc, một người giữ đông là vừa đẹp."]]},
{n="Đường Cát",mp=12,pos=[515,320],lk=[2,4,5,7,8,9],win="convoy:C:3",sky="sand",post="static",g2=[36,91],h2=[22,82],d="Bốn xe chở máy phát chạy qua con đường núi đầy ổ phục kích. Đưa ba xe tới điểm C.",goal=["Đưa 3 xe tới điểm C","Không mất quá 1 xe"],
 talk=[[3,"vy","Ba ổ phục kích dọc đường. Cho bộ binh đi trước xe một đoạn."]]},
{n="Bãi Dừa",mp=17,pos=[455,475],lk=[4,6,8],win="kill:sph",sky="storm2",post="hold",g2=[-44,91],h2=[-62,82],ex=["drone"],d="Bốn khẩu pháo Voi giấu trong rặng dừa bên kia sông, có bộ binh giữ. Đi vòng hai cầu và ép từ hai phía.",goal=["Phá bốn khẩu pháo Voi"],
 talk=[[3,"lam","Hai cây cầu, hai người. Đừng để cả hai cùng kẹt một chỗ."]]},
{n="Phố Boong Ke",mp=21,pos=[690,440],lk=[6,7,9],win="raze:bunker:3",sky="night",post="hold",dem=true,ex=["eng"],d="Ba boong ke khóa các ngã tư, lính gác đang ngủ. Áp sát trong đêm rồi đánh cùng lúc.",goal=["Phá 3 boong ke trước khi trời sáng"],
 talk=[[3,"bach","Bê tông dày, nhưng cửa sau thì mỏng. Công binh đi trước."]]},
{n="Thành Tro",mp=24,pos=[785,215],lk=[5,6,8],win="hq",sky="ember",post="war",ex=["eng"],d="Sở chỉ huy cuối cùng, có hào nước ba cầu và boong ke chắn cổng. Gom hết những gì hai bạn đã giữ được tới đây.",goal=["Phá sở chỉ huy địch"],
 talk=[[3,"vy","Đây là chỗ cuối cùng. Cùng nhau vào, cùng nhau ra."],[45,"kor","Hai con sói. Ta vẫn đếm đủ."]]}]
const NEED:=5 # so vung phai chiem truoc khi danh vung cuoi
const PW:={diem=["Kho quân nhu","Mỗi người thêm 70 điểm đầu mỗi trận"],phao=["Pháo yểm trợ","Thêm 1 lượt gọi pháo mỗi trận"],dan=["Dân quân","Thêm 1 lượt gọi dân quân mỗi trận"],quan=["Lính kỳ cựu","Mỗi người nhận một đội hỏa lực Dày dạn"],xe=["Xưởng xe","Mỗi người nhận một xe tăng"],huan=["Trại huấn luyện","Mọi đội được cộng 80 kinh nghiệm"]}
const PR:=[["diem","quan"],["phao","huan"],["xe","diem"],["dan","huan"],["xe","quan"],["phao","xe"],["diem","dan"],["phao","quan"],["xe","huan"],["diem","huan"]]
const MAXQ:=7
static var far:={} # trang thai do chu phong gui sang
static var back:=false; static var sel:=0; static var rep:={}
static func on(m)->bool: return str(m).begins_with("cd")
static func rid(m)->int: return clampi(int(str(m).substr(2)),0,R.size()-1)
static func fresh()->Dictionary: return {own=[],r0=[],r2=[],pw={},pend=-1,d=1,win=0,lost=0,end=false}
static func S()->Dictionary:
	if Net.live and not Net.live.host: return far if not far.is_empty() else fresh()
	if not Cfg.v.get("cd") is Dictionary or not Cfg.v.cd.has("own"): Cfg.v.cd=fresh()
	return Cfg.v.cd
static func open(i:int)->bool:
	var s:=S(); if s.own.has(i) or s.pend>=0: return false
	if i==R.size()-1 and s.own.size()<NEED: return false
	return i==0 or R[i].lk.any(func(k): return s.own.has(k))
static func first()->int:
	for i in R.size(): if open(i): return i
	return 0
static func fix()->void: if not open(sel): sel=first()
static var seen_:=false
static func fix_view()->void: # lan dau mo trang thi chon san vung danh duoc
	if not seen_: seen_=true; sel=first()
static func reward(k:String)->void:
	var s:=S(); if s.pend<0 or not k in opts(): return
	s.pend=-1
	match k:
		"quan": for a in [s.r0,s.r2]: a.append({n=Doi.name("mg",a.map(func(q): return q.n)),k="mg",xp=210.0,kl=0,tr=0})
		"xe": for a in [s.r0,s.r2]: a.append({n=Doi.name("tank",a.map(func(q): return q.n)),k="tank",xp=0.0,kl=0,tr=0})
		"huan": for a in [s.r0,s.r2]: for q in a: q.xp+=80
		_: s.pw[k]=s.pw.get(k,0)+1
	Cfg.save(); fix()
static func opts()->Array: return PR[S().pend] if S().pend>=0 else []
# ---------- so do: them cua vao va so chi huy cho nguoi thu hai
static func layout(i:int)->Dictionary:
	var q:Dictionary=R[i]; var D:Dictionary=Maps.L[q.mp].duplicate(true); var a:Array=D.g0; var b:Array=D.h0; var k:=0 if absf(a[0])<=absf(a[1]) else 1; var sd:=signf(b[k]-a[k]); var g:=a.duplicate(); g[k]-=sd*28; var h:=b.duplicate(); h[k]=g[k]-sd*absf(b[k]-a[k])
	D.g2=q.get("g2",g); D.h2=q.get("h2",h); return D
static func mission(i:int)->Dictionary:
	var M:Dictionary=R[i].duplicate(true); var L:Dictionary=Maps.L[M.mp]; M.en=L.en.map(func(q): return q.duplicate()); M.works=L.get("works",[]); if L.has("zone"): M.zone=L.zone
	M.me=[]; M.lv=1; if M.win.begins_with("convoy"):
		var T:Array=L.me.filter(func(q): return q[0]=="truck"); for j in 4: var t:Array=T[mini(j,2)]; var e:=float(maxi(0,j-2)); M.me.append(["truck",t[1]+(T[2][1]-T[1][1])*e,t[2]+(T[2][2]-T[1][2])*e,"Hộ tống %d"%(j+1),2.8])
	return M
static func common(w)->void: # phan ca hai may deu tu dung: co va cong trinh san co
	rep={}; for q in w.M.get("own",{}): w.setflag(q,w.M.own[q])
	for q in w.M.works: w.g.works.clear(Vector3(q[1],0,q[2]),5); w.g.works.add(1,q[0],Vector3(q[1],0,q[2]),Biome.face(1),true)
	for q in Biome.P.get("wall",[]): w.wall(Vector3(q[0],0,q[1]),Vector3(q[2],0,q[3]))
static func good(d)->bool: # tin chu phong gui: dung dang moi nhan
	if not d is Dictionary or not d.get("own") is Array or not d.get("pw") is Dictionary or not d.get("pend") is int or not d.get("d") is int or d.pend>=R.size() or d.d<0 or d.d>3: return false
	for i in d.own: if not i is int or i<0 or i>=R.size(): return false
	for n in d.pw: if not PW.has(n): return false
	for n in ["r0","r2"]:
		if not d.get(n) is Array or d[n].size()>20: return false
		for q in d[n]: if not q is Dictionary or not q.get("n") is String or not (q.get("xp") is float or q.get("xp") is int) or not (q.get("k") in Doi.INF or q.get("k") in Doi.VEH): return false
	return true
static func start(w,d:int)->void: # w la War, chay o may chu phong
	var i:=rid(w.cf.map); var S_:=S(); var s:Sim=w.s; var M:Dictionary=w.M; var k:int=S_.own.size(); var L:Dictionary=Maps.L[M.mp]; var hai:bool=w.net!=null
	var p0:float=[340.0,280.0,230.0,200.0][d]+70*S_.pw.get("diem",0); var p1:float=[90.0,200.0,300.0,380.0][d]*(1+.06*k); var e:float=[.36,.60,.85,1.05][d]; var u:float=[1.4,1.25,1.1,1.0][d]
	rep={}; if M.win.begins_with("wave"): p1=0; e=0
	s.pts=[p0,p1,p0,0.0]; s.inc=[u,e,u,0.0]; s.skill=[[1.12,1.0,1.0,1.0][d],[.42,.60,.78,.95][d]]; s.caps=[30,[24,34,40,46][d],30,1]
	for n in [0,2]: field(w,n,S_["r%d"%n],L,M)
	var j:=0; for q in M.me: var v=s.spawn(0 if not hai or j%2==0 else 2,"truck",Vector3(q[1],0,q[2]),q[3]); v.mhp*=q[4]; v.hp=v.mhp; j+=1
	if not M.win.begins_with("wave"):
		var en:Array=M.en; var x:=en.filter(func(q): return q[0] in Doi.INF); var more:=int(x.size()*([.2,.7,1.1,1.5][d]+.04*k)); var A:Array=M.works.filter(func(q): return ":"+q[0]+":" in M.win)+en.filter(func(q): return q[0]=="sph")
		for z in more: # quan them: mot nua dung gac quanh muc tieu
			var q:Array=x[z%x.size()].duplicate(); if A.size()>0 and z%2==0: q[1]=A[z/2%A.size()][1]; q[2]=A[z/2%A.size()][2]
			q[1]+=randf_range(-9,9); q[2]+=randf_range(-9,9); en.append(q)
		if M.win.begins_with("kill"): for q in L.en: if q[0]=="sph": en.append(["sph",q[1]+(9 if q[1]<0 else -9),q[2]+10]) # them hai khau, xep gan hai khau cu
		if d==0: en=en.filter(func(q): return q[0]!="tank" or q.size()>3)
		w.put(1,en)
	if M.win.begins_with("kill"): for v in s.vehs: if v.kind=="sph" and v.team==1: v.ai.set=1
	w.foe=Tuong.CH[Biome.ORDER.find(Biome.cur)]; w.ai(1,d,M.post); s.ais[-1].nxt=[40.0,25.0,10.0,0.0][d]
	if w.net==null: w.ai(2,1)
	if w.g.auto=="ai": s.both_ai=true; w.ai(0,1)
	for a in s.ais: if a.t==0 and OS.has_environment("VUNG"): a.lv=0; a.slow=float(OS.get_environment("VUNG"))
static func field(w,n:int,Q:Array,L:Dictionary,M:Dictionary)->void: # doi cu ra truoc, thieu thi bu tan binh
	var s:Sim=w.s; var c:=Vector3.ZERO; var m:=0; for q in L.me: if not q[0] in ["truck","sph","drone","fpv"]: c+=Vector3(q[1],0,q[2]); m+=1
	c/=m; var F:=Biome.fwd(0); var sd:=Vector3(-F.z,0,F.x); var g:=signf((Biome.gate(n)-Biome.gate(n^2)).dot(sd)); c+=sd*g*(11.0 if not M.win.begins_with("wave") else 9.0); var O:=[]
	for q in Q: O.append([q.k,q])
	for k in ["rifle","at","rifle","mg","rifle"]:
		if O.size()>=4: break
		if O.filter(func(q): return q[0]==k).size()<(1 if k!="rifle" else 2): O.append([k,null])
	for k in M.get("ex",[]): if not O.any(func(q): return q[0]==k) or k=="fpv": O.append([k,null])
	if not Q.any(func(q): return q.k in Doi.VEH): O.append(["tank" if M.win=="hq" or M.win.begins_with("convoy") and n==0 else "apc",null])
	for j in O.size():
		var p:Vector3=c+sd*g*((j%3)*8-4)-F*((j/3)*8-6); var v:bool=Sim.VK.has(O[j][0]); p=spot(s.town,p,v)
		var o=s.spawn(n,O[j][0],p,"" if O[j][1]==null else O[j][1].n); if O[j][1]!=null: o.xp=O[j][1].xp; o.x0=o.xp; o.sk=Doi.lv(o.xp); o.rid=1; o.kl=0; o.ai.cu=O[j][1]
static func spot(T:Town,p:Vector3,v:bool)->Vector3: # cho trong gan p; xe can rong hon
	for i in 60:
		var a:=i*2.4; var q:Vector3=(p+Vector3(cos(a),0,sin(a))*sqrt(float(i))*1.6).clamp(Vector3(-88,0,-88),Vector3(88,0,88)); if not v and i>25: break
		var ok:=true; for k in 9: var z:=q+(Vector3(cos(k*TAU/8),0,sin(k*TAU/8))*(3.4 if v else 1.4) if k<8 else Vector3.ZERO); if not T.free_at(z) or T.bld_at(z)!=null or not T.wf.is_empty() and T.wd(z)>-.5: ok=false; break
		if ok: return q
	return T.pos(T.near_free(T.cell(p)))
# ---------- het tran: ghi quan song sot cua tung nguoi
static func finish(w,win:bool)->void:
	var s:Sim=w.s; var S_:=S(); var i:=rid(w.cf.map); rep={win=win,i=i,up=[[],[]],lost=[[],[]]}
	if win:
		for n in [0,2]:
			var o:=[]; var seen:=[]
			for q in s.squads+s.vehs:
				if q.seat!=n or not q.kind in Doi.INF and not q.kind in Doi.VEH or q.name.begins_with("Dân quân"): continue
				var cu=q.ai.get("cu"); var k:float=q.m.filter(func(u): return u.st!=Unit.DEAD).size()/float(Sim.KIND[q.kind][1].size()) if q is Squad else (0.0 if q.dead else q.hp/q.mhp)
				if k<=0: continue
				var xp:float=q.x0+(q.xp-q.x0+30.0)*lerpf(.5,1.0,clampf(k,0,1)); if cu!=null: seen.append(cu.n)
				o.append({n=q.name,k=q.kind,xp=xp,kl=q.kl+(int(cu.kl) if cu!=null else 0),tr=1+(int(cu.tr) if cu!=null else 0)}); if Doi.lv(xp)>Doi.lv(q.x0): rep.up[n/2].append(q.name)
			for q in S_["r%d"%n]: if not seen.has(q.n): rep.lost[n/2].append(q.n)
			o.sort_custom(func(a,b): return a.xp+(60 if a.k=="tank" else 0)>b.xp+(60 if b.k=="tank" else 0)); S_["r%d"%n]=o.slice(0,MAXQ)
		if not S_.own.has(i): S_.own.append(i)
		S_.win+=1; if i==R.size()-1: S_.end=true
		else: S_.pend=i
	else: S_.lost+=1
	Cfg.save(); if w.net: w.net.cdset()
# ---------- mien dat: chia o tren ban do lon, tinh mot lan
static var CELL:=[]; static var LAND:=PackedVector2Array()
static func cells()->Array:
	if CELL.size()>0: return CELL
	var A:=[[40,150],[70,80],[170,40],[300,18],[430,40],[560,30],[650,80],[770,70],[880,110],[935,200],[900,300],[850,360],[840,470],[760,540],[640,530],[560,555],[430,545],[330,540],[200,530],[90,500],[35,420],[60,330],[30,250]]; var rg:=RandomNumberGenerator.new(); rg.seed=11
	for i in A.size():
		var a:=Vector2(A[i][0],A[i][1]); var b:=Vector2(A[(i+1)%A.size()][0],A[(i+1)%A.size()][1]); var n:=(b-a).orthogonal().normalized(); LAND.append(a)
		for k in range(1,6): LAND.append(a.lerp(b,k/6.0)+n*rg.randf_range(-9,9))
	for i in R.size():
		var P:=LAND; var c:=Vector2(R[i].pos[0],R[i].pos[1])
		for j in R.size():
			if i==j: continue
			var d:=Vector2(R[j].pos[0],R[j].pos[1]); var m:=(c+d)*.5; var u:=(d-c).normalized(); var v:=u.orthogonal(); var H:=PackedVector2Array(); var W:=[]
			for k in 41: W.append(m+v*(k-20)*60+u*sin((k*60+(i+j)*37)*.021)*7*(1 if i<j else -1)*(1 if i<j else -1)) # duong ranh hoi uon
			for q in W: H.append(q)
			H.append(m+v*1200-u*2400); H.append(m-v*1200-u*2400); var O:=Geometry2D.intersect_polygons(P,H); if O.is_empty(): continue
			var b:=0; for k in O.size(): if Geometry2D.is_point_in_polygon(c,O[k]): b=k
			P=O[b]
		CELL.append(P)
	return CELL
static func gia(n:int)->void: # thu: gia lap da chiem n vung, co doi cu kha
	var s:=fresh(); for i in n: s.own.append((rid("cd0")+20+i)%R.size())
	s.d=int(OS.get_environment("DO")) if OS.has_environment("DO") else 1
	for a in [s.r0,s.r2]: for i in mini(n,5): var kk:String=["rifle","mg","at","rifle","tank"][i]; a.append({n=Doi.name(kk,a.map(func(q): return q.n)),k=kk,xp=60.0+25*n,kl=0,tr=n})
	s.pw={diem=n/3,phao=mini(1,n/4)}; Cfg.v.cd=s
