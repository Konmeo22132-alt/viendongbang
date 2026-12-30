class_name War extends Node
# Dieu khien mot tran: luat, do kho, nhiem vu, huong dan, lenh nguoi choi
const DIFF:=["Dễ","Thường","Khó","Rất khó"]
const START:=[[["rifle",20,72],["rifle",34,70],["mg",14,64],["at",38,62],["eng",22,78],["tank",27,82],["apc",27,64]],[["rifle",18,-66],["rifle",33,-70],["mg",10,-60],["at",36,-64],["eng",22,-74],["tank",27,-80],["apc",27,-66]]]
const SKY:={day=[Color(1,.90,.76),.91,Color(.66,.72,.88),.56,Color(1,1,1)],dawn=[Color(1,.82,.66),.88,Color(.68,.71,.87),.57,Color(1,.98,.97)],dusk=[Color(1,.74,.50),.84,Color(.62,.63,.80),.54,Color(1,.97,.93)],night=[Color(.70,.78,1),.44,Color(.50,.56,.76),.52,Color(.88,.92,1)],storm=[Color(.86,.90,1),.55,Color(.70,.76,.90),.72,Color(.93,.96,1)],
	rain=[Color(.90,.93,.96),.58,Color(.66,.72,.78),.66,Color(.95,.98,1)],mist=[Color(1,.93,.82),.60,Color(.76,.78,.78),.74,Color(1,1,.97)],heat=[Color(1,.93,.78),1.02,Color(.72,.72,.78),.50,Color(1.02,1,.95)],sand=[Color(1,.74,.44),.66,Color(.86,.68,.48),.66,Color(1.03,.93,.80)],
	storm2=[Color(.78,.88,.92),.52,Color(.60,.70,.76),.82,Color(.90,.98,.99)],ash=[Color(1,.78,.62),.62,Color(.60,.58,.64),.66,Color(1,.95,.92)],ember=[Color(1,.56,.34),.80,Color(.62,.52,.58),.72,Color(1.05,.92,.86)]}
var g; var s:Sim; var cf:={}; var M:={}; var net=null; var t0:=0.0; var hold:=0.0; var bad:=0.0; var step:=0; var chk:=0.0; var done:=[]; var wave:=0.0; var kills:=0; var tut:Tutor; var saved:=false; var ti:=0; var line:=[]; var stars:=0; var lost_:=0; var tw:Twist=null; var bro:=[]; var rep:={}; var foe:=""; var foe2:=""; var co:=false # bro: doi mang vao tran, rep: tong ket doi, foe: chi huy dich
func start(c:Dictionary)->void:
	s=g.sim; cf=c; var d:=-1; var data=null
	if c.get("mode","")=="load":
		data=Store.read(c.slot); if data==null: g.info="Bản lưu này thuộc bản đồ cũ, không mở được nữa"; g.state="menu"; cf={}; c={}
		else: cf=data.cf; c=cf
	if g.auto=="ft" and OS.get_environment("PLAN")!="luu" and not OS.has_environment("CF"): c.mode="tutorial"
	var md:String=c.get("mode","menu"); d=c.get("diff",1); sky("day")
	var cl:bool=md=="net" and Net.live and not Net.live.host; s.me=int(cl); Sim.COL=[Color(.80,.14,.10),Color(.16,.36,.85)] if cl else [Color(.16,.36,.85),Color(.80,.14,.10)]; Sim.CS=Sim.COL; s.seat=s.me; co=Biome.coop(c); s.mild=md!="net" or co
	if co: # hai nguoi chung phe 0: ghe 0 va ghe 2. Quan minh luon xanh duong, quan ban luon xanh ngoc
		var a:=Color(.16,.36,.85); var b:=Color(.06,.60,.50); s.me=0; s.seat=2 if cl else 0; Sim.COL=[a,Color(.80,.14,.10)]; Sim.CS=[b if cl else a,Color(.80,.14,.10),a if cl else b,Color(.90,.44,.06)]
	for h in Biome.seats():
		g.works.clear(Biome.base(h),6); if data==null: g.works.add(h,"hq",Biome.base(h),Biome.face(h),true)
	match md:
		"mission":
			M=Story.M[c.id]; sky(M.sky); s.pts=[float(M.pts[0]),float(M.pts[1])]; s.inc=[M.inc[0]*1.2,M.inc[1]*.75]; s.skill=[1.1,[.42,.54,.64,.75][M.lv]]; s.bleed=0.0; done.resize(M.goal.size()); done.fill(false); s.vet=true; foe=M.get("foe",Tuong.CH[mini(Story.ch(c.id),4)])
			if data==null:
				put(0,M.me,c.get("doi",Doi.auto(c.id))); put(1,_vary(M.en)); for k in M.get("own",{}): setflag(k,M.own[k])
				for w in M.get("works",[]): g.works.clear(Vector3(w[1],0,w[2]),5); g.works.add(1,w[0],Vector3(w[1],0,w[2]),Biome.face(1),true)
				for w in Biome.P.get("wall",[]): wall(Vector3(w[0],0,w[1]),Vector3(w[2],0,w[3]))
				if M.win=="kill:sph": for v in s.vehs: if v.kind=="sph" and v.team==1: v.ai.set=1 # giu tran dia, may khong keo di
				if M.win.begins_with("hold"): for k in M.win.split(":")[1]: setflag(k,1)
			ai(1,M.lv,M.post)
		"tutorial":
			s.bleed=0; s.pts=[420.0,0.0]; s.inc=[1.0,0.0]; s.skill=[1.3,.3]; if data==null: put(0,[["rifle",20,72],["eng",32,74],["apc",27,66]])
			tut=Tutor.new(); tut.w=self; tut.g=g
		"net","hai" when co and Cdich.on(cf.map):
			net=Net.live if md=="net" else null; M=Cdich.mission(Cdich.rid(cf.map)); sky(M.sky); done.resize(M.goal.size()); done.fill(false); s.bleed=0.0; s.vet=true; s.limit=30; s.tmax=900.0; s.tickets=[900.0,900.0]; s.pts=[0.0,0.0,0.0,0.0]; s.inc=[1.0,1.0,1.0,1.0]
			if OS.has_environment("CDT"): Cdich.gia(int(OS.get_environment("CDT")))
			Cdich.common(self); if net==null or net.host: Cdich.start(self,clampi(int(Cdich.S().d),0,3))
			tw=Twist.new(); tw.setup(self)
			if net: net.begin(self)
		"net","hai" when co: _coop()
		"net":
			net=Net.live; s.pts=[320.0,320.0]
			if net.host: put(0,home(0)); put(1,home(1))
			net.begin(self)
		_:
			s.skill=[[1.15,1.05,1.0,1.0][d],[.38,.54,.76,.95][d]]; s.inc=[[1.5,1.25,1.1,1.0][d],[.40,.58,.82,1.05][d]]; s.caps=[s.limit,int(s.limit*[.5,.62,.82,1.0][d])]
			if g.auto=="ai":
				s.both_ai=true; if not OS.has_environment("REAL"): s.skill=[1.0,1.0]; s.inc=[1.0,1.0]
			if data==null: put(0,home(0)); put(1,home(1).filter(func(q): return d>0 or q[0]!="tank"))
			if md=="skirmish" and g.auto!="trailer": foe=c.get("foe",""); if foe=="": foe=Tuong.CH.pick_random(); c.foe=foe
			if g.auto!="trailer": ai(1,d); s.ais[-1].nxt=[60.0,35.0,12.0,0.0][d] if data==null else 0.0
			if s.both_ai: ai(0,int(OS.get_environment("DIFF0")) if OS.has_environment("DIFF0") else d)
	if g.auto=="ai" and md=="mission": s.both_ai=true; ai(0,2); if M.win.begins_with("defend"): s.ais[-1].zone=Vector3(16,0,-8)
	if md=="mission": tw=Twist.new(); tw.setup(self)
	if data:
		Store.unpack(g,data.st); unpack(data.war)
		if tw and data.war.has("tw"): tw.unpack(data.war.tw)
	elif tw: tw.begin()
	if data: pass
	elif md=="mission":
		var c0:=Vector3.ZERO; for q in g.roster(): c0+=(q.center() if q is Squad else q.pos)/g.roster().size()
		look(c0)
	elif co and M.size()>0:
		var L:Array=g.roster(); var c0:=Vector3.ZERO; for q in L: c0+=(q.center() if q is Squad else q.pos)/L.size()
		look(c0 if L.size()>0 else Biome.gate(s.seat)+Biome.fwd(s.seat)*20)
	else: look(Biome.gate(s.seat)+Biome.fwd(s.seat)*29)
	if M.size()>0 and M.win=="hq": for i in g.works.items: if i.k=="hq" and i.team==1: i.mhp=1500.0; i.hp=minf(i.hp,1500.0)
	if md=="menu": g.rig.tf=Vector3(6,0,6); g.rig.focus=g.rig.tf; g.rig.tsize=64; g.rig.size=64
	elif data==null: s.say({mission="Nhiệm vụ: "+M.get("n",""),tutorial="Huấn luyện bắt đầu"}.get(md,"Chiến dịch, vùng "+M.n if co and M.size()>0 else "Cùng đồng đội giữ nhiều cờ hơn địch để rút cạn quân lực của chúng" if co else "Giữ A, B, C để rút cạn quân lực của địch"),null,Color(.95,.72,.30))
func home(t:int)->Array: # doi hinh mac dinh, dat theo cua vao cua ban do
	if Biome.P.is_empty(): return START[t]
	var F:=Biome.fwd(t); var R:=Vector3(-F.z,0,F.x); return START[t].map(func(q): var p:Vector3=Biome.gate(t)+F*(91-absf(q[2]))+R*(q[1]-27); return [q[0],p.x,p.z])
func _coop()->void:
	var d:=clampi(int(str(cf.map).substr(3)),0,3); var p0:float=[440.0,380.0,320.0,300.0][d]; var p1:float=[120.0,170.0,280.0,300.0][d]; s.pts=[p0,p1,p0,p1]; var e:float=[.36,.48,.75,1.0][d]; var u:float=[1.5,1.25,1.1,1.0][d]; s.inc=[u,e,u,e]; s.skill=[[1.15,1.05,1.0,1.0][d],[.38,.50,.74,.92][d]]; s.limit=30; var m:int=[14,17,24,30][d]; s.caps=[30,m,30,m]; s.tmax=400.0; s.tickets=[400.0,400.0]; s.bleed=.6
	net=Net.live if cf.mode=="net" else null
	if net==null or net.host:
		for n in 4:
			var L0:Array=Biome.P.qs[n]; if n&1 and d==0: L0=L0.slice(0,3) # muc De: dich khoi dau khong co xe
			put(n,L0)
		var L:=Tuong.CH.duplicate(); L.shuffle(); foe=L[0]; foe2=L[1]; ai(1,d); ai(3,d)
		for a in s.ais: a.nxt=[75.0,50.0,20.0,0.0][d] # cho nguoi choi kip bay quan
		if net==null: ai(2,1)
		if g.auto=="ai":
			s.both_ai=true; ai(0,1)
			if OS.has_environment("VUNG"): # nguoi choi vung: do do kho cho dung
				for a in s.ais: if a.t==0: a.lv=0; a.slow=float(OS.get_environment("VUNG"))
	if net: net.begin(self)
func buddy(on:bool)->void: # may giu quan thay khi ban choi cung mat ket noi
	for a in s.ais.duplicate(): if a.n==2: s.ais.erase(a)
	if on: ai(2,1)
	if on and M.size()>0: for v in marked(0): v.seat=0 # may khong biet lai xe ho tong: giao het cho nguoi o lai
func mate()->String: return net.pname if net and net.pname!="" else "Đồng đội"
func wall(a:Vector3,b:Vector3)->void:
	var L:=a.distance_to(b); var n:=int(round(L/3.0)); var y:=atan2(b.x-a.x,b.z-a.z)-PI/2
	for i in n: g.works.add(1,"wall",a.lerp(b,(i+.5)/n),y,true)
func look(p:Vector3)->void: g.rig.tf=p*Vector3(1,0,1); g.rig.focus=g.rig.tf
func title()->String: return "Chương %s, phần %d: %s"%[Story.CH[Story.ch(cf.id)].r,int(cf.id)%5+1,M.n] if cf.get("mode","")=="mission" else ("Huấn luyện" if cf.get("mode","")=="tutorial" else (("Chiến dịch: "+M.n if M.size()>0 else "Hai người chống hai máy") if co else "Đánh nhanh, %s"%DIFF[cf.get("diff",1)]))
func ai(t:int,lv:int,post:="war")->void:
	var a:=AI.new(); a.setup(g,t,lv,post); s.ais.append(a); if t&1 and foe!="": a.lead(foe if t==1 else foe2)
	if post=="hold": var zz:Array=M.get("zone",[30,0]); a.zone=Vector3(zz[0],0,zz[1]); a.post="static" if lv==0 else "hold"
func _vary(L:Array)->Array: # moi lan choi lech di mot chut: vi tri va vai doi dich
	if OS.has_environment("COD"): return L
	return L.map(func(q):
		if q.size()!=3 or not q[0] in Doi.INF: return q
		var k:String=q[0]; if k=="rifle" and randf()<.3: k=Tuong.T[foe].alt
		return [k,q[1]+randf_range(-5,5),q[2]+randf_range(-5,5)])
func put(t:int,L:Array,lo:=[])->void:
	for j in L.size():
		var q:Array=L[j]; var r=Doi.by(lo[j]) if j<lo.size() and lo[j]>0 and Doi.slot(q) else null; if r!=null and not Doi.fits(r.k,q[0]): r=null
		var o=s.spawn(t,q[0] if r==null else r.k,Vector3(q[1],0,q[2]),q[3] if q.size()>3 else ("" if r==null else r.n))
		if r!=null: o.rid=r.id; o.xp=r.xp; o.x0=r.xp; o.sk=Doi.lv(r.xp); bro.append(r.id)
		if q.size()>4: o.mhp*=q[4]; o.hp=o.mhp
func names(t:int)->Array: # ten cac xe dac biet cua nhiem vu
	return M.get("me" if t==0 else "en",[]).filter(func(q): return q.size()>3).map(func(q): return q[3])
func marked(t:int)->Array: var N:=names(t); return s.vehs.filter(func(v): return v.team==t and not v.dead and v.name in N)
var _tdt:=20.0
func _tudanh()->void: # chi dung khi may tu danh de do do kho: dua quan toi muc tieu nhu nguoi choi binh thuong
	var k:String=M.win.split(":")[0]; var G:=[]; var per:=2
	match k:
		"rescue": G=tw.x.res.duplicate()
		"crate": G=tw.x.cr.map(func(c): return c[0]); per=3
		"push","sig","hunt": G=aims().slice(0,1).map(func(m): return m[0]); per=6
		"out": G=[dest()]; per=20
		"boss": G=aims().slice(0,1).map(func(m): return m[0]); per=7
	if s.time<20 or k=="hunt" and s.time<60: return
	var B:=s.squads.filter(func(q): return q.team==0 and q.alive().size()>1 and q.kind!="mortar")+(s.vehs.filter(func(v): return v.team==0 and not v.dead and v.kind in ["tank","apc"]) if per>3 else [])
	var P:=func(q)->Vector3: return q.center() if q is Squad else q.pos
	for p in G:
		B.sort_custom(func(a,b): return P.call(a).distance_to(p)<P.call(b).distance_to(p))
		for i in mini(per,B.size()): var q=B.pop_front(); q.ai.viec=s.time+11; if P.call(q).distance_to(p)>6: s.order_move([q],p+Vector3(randf_range(-4,4),0,randf_range(-4,4)),k!="out")
func dest()->Vector3: # noi doan xe can toi
	var k:String=M.win.split(":")[1]
	for f in s.town.flags: if f.name==k: return f.p
	return Vector3(float(k.split(",")[0]),0,float(k.split(",")[1]))
func aims()->Array: # muc tieu can khoanh tren ban do: [vi tri, dich?]
	if M.is_empty(): return []
	match M.win.split(":")[0]:
		"boss": return marked(1).map(func(v): return [v.pos,true])
		"hunt": return (marked(1).slice(0,1).map(func(v): return [v.pos,true]) if s.time>60 else [])+[[dest(),true]]
		"convoy","out": return [[dest(),false]]
		"sig": for f in s.town.flags: if f.name==tw.lit(): return [[f.p,false]]
		"push": for f in s.town.flags: if kills<3 and f.name==M.win.split(":")[1][kills]: return [[f.p,false]]
		"raze","hq","trucks": var k:String={hq="hq",trucks="depot"}.get(M.win.split(":")[0],M.win.split(":")[1] if ":" in M.win else ""); return g.works.items.filter(func(i): return i.team==1 and i.k==k and i.done).map(func(i): return [i.p,true])
	return []
func setflag(n:String,t:int)->void: for f in s.town.flags: if f.name==n: f.own=t; f.prog=1.0 if t==0 else -1.0; f.node.material_override=MB.variant({team_col=Sim.COL[t],snow_amt=0.0})
func sky(k:String)->void:
	var c:Array=SKY[k]; var r:Rig=g.rig; r.sun.light_color=c[0]; r.sun.light_energy=c[1]; r.env.ambient_light_color=c[2]; r.env.ambient_light_energy=c[3]; g.fx.tone(c[4])
func pack()->Dictionary: return {t0=t0,hold=hold,bad=bad,step=step,done=done,wave=wave,kills=kills,ti=ti,tut=tut.i if tut else 0,tw=tw.pack() if tw else null,bro=bro}
func unpack(d:Dictionary)->void:
	for k in ["t0","hold","bad","step","done","wave","kills"]: set(k,d[k])
	ti=d.get("ti",99); bro=d.get("bro",[]); said=true; done.resize(M.goal.size() if M.has("goal") else done.size())
	for i in done.size(): if done[i]==null: done[i]=false
	if tut: tut.i=d.tut
# ---------- lenh
func pick(t:int,a:Array)->Array:
	var o:=[]
	for e in a:
		if e[0]: if e[1]>=0 and e[1]<s.squads.size() and s.squads[e[1]].seat==t and not s.squads[e[1]].living().is_empty(): o.append(s.squads[e[1]])
		if not e[0]: for v in s.vehs: if v.id==e[1] and v.seat==t and not v.dead and not v.auto: o.append(v)
	return o
func run(t:int,c:Array)->bool: # t la ghe ra lenh
	var T:=t&1
	var L:Array=pick(t,c[1]) if c.size()>1 and c[1] is Array else []
	if c[0]!="hold": for q in L: s.raze.erase(q); if q is Squad: q.mem=false
	if tw and T==0: tw.on_cmd(c)
	match c[0]:
		"raze":
			var i=g.works.by_id(c[2]); if i==null or i.team==T or not i.done or i.gone: return false
			for q in L:
				if q is Vehicle and q.kind in ["truck","drone"]: s.order_move([q],i.p.lerp(q.pos,.3)); continue
				s.raze[q]=i.id
				if q is Vehicle: q.gp=null; q.salvo=0
			s.say("Đánh %s địch"%Works.K[i.k].n.to_lower(),i.p,Color(1,.8,.5),10+t); s.raze_t=0
		"move":
			s.order_move(L,c[2],c[3],c[4],c[5])
			for q in L: # chuot phai: linh va xe tang vua di vua ban; xe cho quan thi cu chay
				if q is Squad: q.mem=c[3]
				elif q.kind!="tank": q.order="move"
		"atk":
			var e=null
			if c[2]=="u": for u in s.units: if u.id==c[3] and u.team!=T: e=u
			if c[2]=="v": for v in s.vehs: if v.id==c[3] and v.team!=T: e=v
			if not s.valid(e): return false
			for q in L:
				if q is Vehicle and q.air:
					if q.kind=="fpv": q.dive=e; q.order="move"
					else: s.order_move([q],e.pos)
					continue
				if q is Squad:
					q.jobs.clear(); q.atk=e; for u in q.alive(): u.tgt=e; u.tgt_t=s.time+1
				elif q.kind=="sph": q.gp=e.pos; q.salvo=0; continue
				else: q.tgt=e; q.tgt_t=s.time+3; q.gp=null
				var c0:Vector3=q.center() if q is Squad else q.pos; var see:bool=s.los(q.alive()[0].eye() if q is Squad else q.pos+Vector3(0,2.4,0),e.chest(),e)
				if c0.distance_to(e.pos)>50 or not see: # qua xa hoac bi che thi tien len
					s.order_move([q],e.pos.lerp(c0,.45 if see else .2),true); if q is Squad: q.atk=e
		"board":
			var v:=pick(t,[[false,c[2]]]); if v.is_empty(): return false
			var n:=0; for q in L: n+=int(s.board(q,v[0]))
			return n>0
		"unload":
			var n:=0; for q in L: if q is Vehicle and q.cargo.size()>0: n+=1; q.path.clear(); q.pi=0; s.eject(q)
			return n>0
		"stop":
			for q in L:
				q.order="hold"
				if q is Vehicle: q.path.clear(); q.pi=0; q.gp=null; q.dive=null
				elif not q.alive().is_empty(): q.jobs.clear(); q.dest=q.center(); q.face=s.threat(T,q.dest); s.assign(q,q.alive()[0].fl)
		"hold": for q in L: q.hold_fire=c[2]
		"retreat": s.order_move(L,Biome.gate(t)+Biome.fwd(t)*11); for q in L: q.order="retreat"; s.cover_back(q)
		"fire":
			for q in L: if q is Vehicle and q.kind!="truck":
				if q.kind=="fpv":
					var e=null; var bd:=6.0; for x in s.vehs+s.units: if x.team!=T and s.valid(x) and x.pos.distance_to(c[2])<bd: bd=x.pos.distance_to(c[2]); e=x
					if e: q.dive=e
				elif not q.air: q.gp=c[2]; q.salvo=0
		"buy": return s.buy(t,c[1])!=null
		"ping": ping(c[1],t)
		"tw": if tw and co: tw.st=t; return tw.use(c[1],c[2])
		"gift":
			if not co or T==1 or s.pts[t]<50: return false
			s.pts[t]-=50; s.pts[t^2]+=50; s.say("Đồng đội gửi bạn 50 điểm",null,Color(.45,.9,.75),10+(t^2)); s.say("Đã gửi 50 điểm cho đồng đội",null,Color(.45,.9,.75),10+t)
		"build":
			if not Works.K.has(c[1]) or c[1]=="hq": return false
			return s.build_order(pick(t,c[4]),t,g.works.place(t,c[1],c[2],c[3]))
	return true
func ping(p:Vector3,n:int)->void: # danh dau mot cho cho ca hai cung thay
	if not co: return
	s.net_ev(["pg",p,n]); s.pings=s.pings.filter(func(q): return q[2]!=n); s.pings.append([p,s.time,n]); g.fx.ui("radio",-4)
	if n!=s.seat: s.msgs.append([s.time,"%s đánh dấu một chỗ trên bản đồ"%mate(),p,Color(.45,.9,.75)])
# ---------- luat
var lt:=-1.0; var said:=false
func speak(k:String,t:String)->bool: # bo dam cua chi huy dich, khong de len loi dang noi
	if line.size()>0 and Time.get_ticks_msec()-line[2]<(5.0+line[1].length()*.075)*1000: return false
	line=[k,t,Time.get_ticks_msec()]; s.net_ev(["sp",k,t]); g.fx.ui("radio",-6); return true
func _process(d:float)->void: var _t:=Do.b(); _chay(d); Do.e("war",_t)
func _chay(d:float)->void:
	if g.state=="menu" or s.puppet: return
	d=s.time-lt if lt>=0 else 0.0; lt=s.time # tinh theo gio cua tran
	if tw and s.over<0: tw.tick(d)
	for a in s.ais: if s.over<0 and not (tw and (tw.quiet() and a.t==1 or not tw.x.get("awake",true))): a.think()
	if tut and (g.auto!="ft" or OS.get_environment("PLAN")=="hl"): tut.tick(d)
	if co and M.size()>0: _cd(d)
	if s.over==0 and M.size()>0 and not co and Cfg.v.camp<=cf.id: Cfg.v.camp=cf.id+1; Cfg.save() # thang vi dich can quan luc cung tinh
	if s.over>=0 and M.size()>0 and not co and rep.is_empty(): rep=Doi.settle(self) if s.over==0 else {lose=1}; Cfg.save()
	if s.over<0 and foe!="" and not said and s.time>(38.0 if M.size()>0 else 9.0) and not s.ais.is_empty(): said=true; speak(foe,Tuong.T[foe].say.pick_random())
	if s.over>=0 and why=="" and M.is_empty() and tut==null: why="Quân lực của địch đã về 0." if s.over==s.me else "Quân lực của ta đã về 0. Giữ nhiều cờ hơn địch thì nó không tụt."
	if M.is_empty() and tut==null and s.over<0: _tan(d)
	if M.is_empty() or s.over>=0: return
	t0+=d; var K:Array=M.get("talk",[])
	if ti<K.size() and t0>=K[ti][0]: line=[K[ti][1],K[ti][2],Time.get_ticks_msec()]; s.net_ev(["sp",K[ti][1],K[ti][2]]); ti+=1; g.fx.ui("radio",-6)
	chk-=d; if chk>0: return
	chk=.5; var w:PackedStringArray=M.win.split(":"); var F:={}; for f in s.town.flags: F[f.name]=f.own
	match w[0]:
		"hold": done[0]=F[w[1][0]]==0; done[1]=F[w[1][1]]==0; hold=hold+.5 if done[0] and done[1] else 0.0; if hold>=float(w[2]): end(0)
		"defend":
			wave-=.5; bad=bad+.5 if Array(w[1].split("")).any(func(k): return F[k]==1) else maxf(0,bad-.25); if bad>=40: end(1,_mat(w[1]),TIP.giu)
			if wave<=0: wave=52; step+=1; s.pts[1]+=110+step*45; s.say("Đợt tấn công %d"%step,null,Color(1,.6,.35))
			if t0>=float(w[2]): done[0]=true; done[1]=true; end(0)
		"wave": _wv(w,F)
		"rescue":
			wave-=.5; if wave<=0: wave=52; step+=1; s.pts[1]+=100+step*35; s.say("Địch tăng quân vào làng",null,Color(1,.6,.35))
			if kills>=int(w[1]): done[0]=true; end(0)
			elif tw.x.res.size()+tw.x.nx.size()+kills<int(w[1]): end(1,"Địch bắt mất quá nhiều gia đình, không còn đủ %s nhà để đón."%w[1],"Chia quân ra: mỗi đội lo một căn nhà, đừng đi thành một khối.")
		"crate":
			if kills>=int(w[1]): done[0]=true; end(0)
			elif tw.x.get("ec",0)>=int(w[1]): end(1,"Địch lấy đủ %s thùng tiếp tế trước bạn."%w[1],"Chuột phải hai lần để đội chạy thẳng tới thùng, không dừng bắn.")
		"push":
			var k:int=mini(kills,w[1].length()-1); hold=minf(hold+.5,15) if F[w[1][k]]==0 else maxf(hold-.5,0)
			if hold==.5 and F[w[1][k]]==0 and tw.x.get("pk",-1)<k: tw.x.pk=k; tw.pushed(k,w[1])
			if hold>=15: done[k]=true; kills+=1; hold=0
			if kills>=w[1].length(): end(0)
		"sig":
			if hold>=float(w[1]): done[0]=true; end(0)
			elif bad>=float(w[1]): end(1,"Địch truyền đủ %s giây trước bạn."%w[1],"Để sẵn một đội ở mỗi đèn, đèn nào sáng thì đã có người.")
		"out":
			var p:=dest(); kills=s.squads.filter(func(q): return q.team==0 and not q.alive().is_empty() and q.center().distance_to(p)<18).size()+s.vehs.filter(func(v): return v.team==0 and not v.dead and not v.auto and not v.air and v.kind!="hmg" and v.pos.distance_to(p)<18).size()
			hold=hold+.5 if kills>=int(w[2]) and s.time>100 else 0.0; if hold>=3: done[0]=true; end(0)
		"hunt":
			var L:=s.vehs.filter(func(v): return v.name==names(1)[0] and not v.dead); if L.is_empty(): done[0]=true; end(0)
			elif L[0].pos.distance_to(dest())<9: s.say("Xe chỉ huy đã thoát khỏi rừng",L[0].pos,Color(1,.4,.3)); end(1,"Xe chỉ huy đã chạy thoát khỏi rừng.","Gài mìn trên cầu rồi đặt đội Chống tăng ngay cạnh, xe luôn dừng lại ở đó.")
		"boss":
			if M.get("shell",false): shelling()
			var L:=marked(1).size(); kills=names(1).size()-L; if L==0: done[0]=true; end(0)
		"raze":
			kills=int(w[2])-g.works.items.filter(func(i): return i.k==w[1] and i.team==1).size(); if kills>=int(w[2]): done[0]=true; end(0)
		"convoy":
			var L:=marked(0); var p:=dest(); kills=L.filter(func(v): return Vector2(v.pos.x-p.x,v.pos.z-p.z).length()<15).size(); done[1]=names(0).size()-L.size()<=1
			if kills>=int(w[2]): done[0]=true; end(0)
			elif L.size()<int(w[2]): done[1]=false; end(1,"Mất quá nhiều xe, không còn đủ %s chiếc."%w[2],"Cho bộ binh đi trước dọn đường, xe theo sau khi đường đã yên.")
		"kill":
			if w[1]=="sph": shelling()
			if not s.vehs.any(func(v): return v.kind==w[1] and v.team==1 and not v.dead): done[0]=true; end(0)
		"trucks":
			kills=0; for v in s.vehs: kills+=int(v.kind=="truck" and v.team==1 and v.dead)
			if kills>=int(w[1]) or not g.works.items.any(func(i): return i.k=="depot" and i.team==1): done[0]=true; end(0)
		"hq": if not g.works.items.any(func(i): return i.k=="hq" and i.team==1): done[0]=true; end(0)
	if g.auto=="ai" and cf.mode=="mission" and s.time>_tdt: _tdt=s.time+10; _tudanh()
	if s.over<0 and (not g.works.items.any(func(i): return i.k=="hq" and i.team==0) or (g.roster().is_empty() and s.pts[0]<140 if not co else s.time>5 and s.pop(0)+s.pop(2)<=0 and s.pts[0]<140 and s.pts[2]<140)): end(1,"Sở chỉ huy của ta đã bị phá." if not g.works.items.any(func(i): return i.k=="hq" and i.team==0) else "Bạn hết quân và không đủ điểm để gọi thêm.","Để lại một đội giữ nhà." if not g.works.items.any(func(i): return i.k=="hq" and i.team==0) else "Đội còn hai ba người thì cho rút lui. Về căn cứ họ được bù quân, rẻ hơn gọi đội mới.")
var cdr:=false; var hz:=25.0
func _cd(d:float)->void: # viec rieng cua chien dich
	if s.over>=0:
		if not cdr: cdr=true; Cdich.finish(self,s.over==0)
		return
	if g.auto=="ai" and M.win.begins_with("convoy") and s.time>90: for v in marked(0): if v.sp<.1 and v.pos.distance_to(dest())>14: s.order_move([v],dest())
	if net!=null and not s.ais.any(func(a): return a.n==2): return
	hz-=d; if hz>0: return # dong doi may cung danh vao muc tieu
	hz=22.0
	if M.win.begins_with("kill"):
		var G:Array=s.vehs.filter(func(v): return v.kind=="sph" and v.team==1 and not v.dead); var B:=s.squads.filter(func(q): return q.seat==2 and q.alive().size()>1 and q.kind in ["at","rifle","eng"] and not q.ai.has("rest"))
		if G.size()>0 and s.time>90: for q in B.slice(0,2): run(2,["move",[[true,q.id]],G[0].pos+Vector3(4,0,4),true,-1,Vector3.ZERO])
	var k:String={raze=M.win.split(":")[1] if ":" in M.win else "",hq="hq"}.get(M.win.split(":")[0],""); if k=="" or tw.x.get("awake",true)==false: return
	var L:Array=g.works.items.filter(func(i): return i.team==1 and i.k==k); var Q:=s.squads.filter(func(q): return q.seat==2 and q.alive().size()>1 and q.kind in ["eng","at","rifle"] and not q.ai.has("rest")); if L.is_empty(): return
	for q in Q.slice(0,2): L.sort_custom(func(a,b): return a.p.distance_to(q.center())<b.p.distance_to(q.center())); run(2,["raze",[[true,q.id]],L[0].id])
const WVS:=[["rifle","rifle"],["rifle","mg","rifle"],["rifle","rifle","at","apc"],["rifle","mg","rifle","eng","apc"],["rifle","rifle","mg","at","tank"],["rifle","rifle","mg","at","apc","tank"]]
var wn:=[]
func _wv(w:PackedStringArray,F:Dictionary)->void: # thu theo dot: het dot nay nghi mot luc roi moi toi dot sau
	bad=bad+.5 if F[w[1]]==1 else maxf(0,bad-.25); if bad>=40: end(1,_mat(w[1]),TIP.giu); return
	var N:=int(w[2]); if step==0 and wave==0: wave=55.0
	var liv:=wn.filter(func(q): return q is Squad and q.alive().size()>1 or q is Vehicle and not q.dead).size(); kills=step-int(liv>0)
	if step>=N:
		if liv*4<=wn.size() or t0>9999: done[0]=true; done[1]=true; end(0)
		return
	if step>0 and liv*3>wn.size() and wave<=22 and t0-hold<95: wave=22 # con dong dich thi cho them, toi da 95 giay
	wave-=.5; var D:Array=M.wv[step%M.wv.size()]
	if wave<=20 and not said_: said_=true; Biome.P.g1=D; s.say("Đợt %d sắp tới từ phía %s"%[step+1,"bắc" if D[1]<-80 else ("đông" if D[0]>80 else ("tây" if D[0]<-80 else "nam"))],Biome.gate(1),Color(1,.7,.35)); g.fx.ui("radio",-4)
	if wave>0: return
	said_=false; step+=1; hold=t0; wave=48.0; wn=[]; var d:int=clampi(int(Cdich.S().d),0,3) if co else int(M.lv); var L:Array=WVS[mini(step-1+int(d>2),5)].duplicate(); if d==0: L.erase("tank")
	for i in [0,1,3,4][d]+int(Cdich.S().own.size()/3) if co else 0: L.append(["rifle","mg","rifle","at"][(i+step)%4])
	var fl=null; for f in s.town.flags: if f.name==w[1]: fl=f
	var R:=Vector3(-Biome.fwd(1).z,0,Biome.fwd(1).x)
	for i in L.size():
		var q=s.spawn(1,L[i],Cdich.spot(s.town,Biome.gate(1)+Biome.fwd(1)*(5+(i/4)*7)+R*((i%4)*7-10),Sim.VK.has(L[i]))); wn.append(q); s.order_move([q],fl.p+Vector3(randf_range(-9,9),0,randf_range(-9,9)),true)
	for n in ([0,2] if co else [0]): s.pts[n]+=[90,75,60,45][d]
	s.say("Đợt %d / %d đang tiến vào! Thêm điểm tiếp viện"%[step,N],Biome.gate(1),Color(1,.6,.35))
var said_:=false
func shelling()->void: # hai khau thay nhau ban quay roi, moi loat 3 qua, lech de nguoi choi kip tan ra
	if t0<wave or t0<15: return
	var G:=s.vehs.filter(func(v): return v.kind=="sph" and v.team==1 and not v.dead); var Q:=s.squads.filter(func(q): return q.team==0 and not q.alive().is_empty())
	if G.is_empty() or Q.is_empty(): return
	if step==0: s.say("Chọn một drone cảm tử (Ong) rồi bấm chuột phải vào pháo có vòng đỏ. Mỗi chiếc đủ phá một khẩu.",null,Color(.95,.72,.30))
	var v=G[step%G.size()]; step+=1; wave=t0+26; var a:=randf()*TAU; var p:Vector3=Q[randi()%Q.size()].center()+Vector3(cos(a),0,sin(a))*randf_range(13,21); p.y=0
	if p.distance_to(v.pos)>32: v.gp=p; v.salvo=3; v.ammo=maxi(v.ammo,8)
const TIP:={giu="Luôn để ít nhất hai đội trong vòng cờ, thêm hào hoặc ụ súng ở phía địch tới."}
func _mat(k:String)->String: return "Địch giữ điểm %s quá 40 giây."%(k if k.length()==1 else " hoặc ".join(k.split("")))
var why:=""; var tip:=""; var tan:=[0.0,0.0]
func side(t:int)->int: return range(t,s.pts.size(),2).reduce(func(n,i): return n+s.pop(i),0)
func _tan(d:float)->void: # tran danh nhanh da nga ngu: mat het co, gan het quan thi thua luon, khong keo dai cho het quan luc
	if s.time<240: return
	var own:=[0,0]; for f in s.town.flags: if f.own>=0: own[f.own]+=1
	for t in 2:
		var a:=side(t); var b:=side(1-t); var may:bool=s.ais.any(func(q): return q.t==t) or net!=null and not co # nguoi choi danh voi may thi chi thua khi khong con ai
		if own[t]==0 and own[1-t]>=2 and b>=12 and a<=(8 if may else 0) and a*3<=b:
			if tan[t]<=0: s.say("Địch sắp tan vỡ: giữ thế này thêm 40 giây là thắng",null,Color(1,.84,.42),1-t); s.say("Quân ta sắp tan vỡ: chiếm lại một cờ hoặc gọi thêm quân",null,Color(1,.5,.35),t)
			tan[t]+=d
		else: tan[t]=maxf(0,tan[t]-d*2)
		if tan[t]>=40: end(1-t,"Địch mất hết cờ và gần hết quân." if t!=s.me else "Ta mất hết cờ và gần hết quân."); return
func end(t:int,y:="",m:="")->void:
	if s.over>=0: return
	why=y; tip=m; s.over=t; g.fx.ui("radio",0); if t==0 and cf.get("mode","")=="mission": stars=Story.rate(cf.id,s.time,s.lost[0],s.lost[1]); Cfg.v.star[int(cf.id)]=maxi(stars,Story.stars(cf.id)); Cfg.v.camp=maxi(Cfg.v.camp,cf.id+1); Cfg.save()
func status()->String:
	if M.is_empty(): return ""
	var w:PackedStringArray=M.win.split(":")
	match w[0]:
		"hold": return "Đã giữ %d / %s giây"%[int(hold),w[2]] if hold>0 else ""
		"defend": return "Còn %d:%02d"%[int(float(w[2])-t0)/60,int(float(w[2])-t0)%60]+("  ·  ĐANG MẤT ĐIỂM: %d giây nữa là thua"%int(40-bad) if bad>0 else "")
		"wave": return ("Đợt %d / %s"%[step,w[2]] if step>0 else "Chuẩn bị: %d giây"%int(maxf(0,wave)))+("  ·  đợt sau %d giây"%int(wave) if step>0 and step<int(w[2]) else "")+("  ·  ĐANG MẤT ĐIỂM: %d giây nữa là thua"%int(40-bad) if bad>0 else "")
		"boss": return "Đã diệt %d / %d"%[kills,names(1).size()]
		"raze": return "Đã phá %d / %s"%[maxi(kills,0),w[2]]
		"convoy": return "Đã tới nơi %d / %s  ·  còn %d xe"%[kills,w[2],marked(0).size()]
		"push": return "Giữ %s thêm %d giây"%[w[1][mini(kills,2)],ceil(15-hold)] if hold>0 else "Chiếm %s"%w[1][mini(kills,2)]
		"rescue": return "Đã đón %d / %s  ·  còn %d nhà"%[kills,w[1],tw.x.res.size()+tw.x.nx.size()]
		"crate": return "Ta %d  ·  Địch %d  ·  cần %s thùng"%[kills,tw.x.get("ec",0),w[1]]
		"sig": return "Ta %d giây  ·  Địch %d giây  ·  cần %s"%[int(hold),int(bad),w[1]]
		"out": return "%d / %s đội đã vào vòng"%[kills,w[2]]+("  ·  đủ đội rồi, giữ chỗ chờ xe" if kills>=int(w[2]) and s.time<100 else "")
		"trucks": return "Đã diệt %d / %s xe"%[kills,w[1]]
	return ""
func net_act(k:String)->void: Net.act(g,k)
