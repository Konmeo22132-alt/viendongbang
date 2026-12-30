class_name Twist
# Dieu dac sac cua tung phan. Nguyen tac: cho nguoi choi mon do choi moi hoac su kien thay duoc, tranh duoc; khong lam cham lenh, khong che man hinh
const AB:={ # ten, can chi diem, huong dan
	open=["NỔ SÚNG",false,"Cả đội bắn cùng lúc, địch choáng vài giây"],art=["Gọi pháo",true,"Sáu quả đạn pháo rơi vào chỗ bạn chỉ"],ice=["Phá băng",true,"Bấm lên mặt hồ. Xe đang chạy trên đó sẽ chìm"],
	north=["Xe đi cầu bắc",false,"Qua rừng: ít địch nhưng nấp kín"],south=["Xe đi cầu nam",false,"Qua làng: đường thoáng, có thiết giáp"],halt=["Dừng đoàn xe",false,"Cả đoàn đứng lại chờ"],
	fire=["Châm lửa",true,"Bấm vào rừng. Gió thổi lửa về phía địch"],breach=["Phá tường",true,"Bấm vào một đoạn tường thành để mở lối"],land=["Chọn bến",true,"Các thuyền sau sẽ cập ở đây"],
	charge=["Gài mìn cầu",true,"Bấm vào một cây cầu, cần có quân ở gần"],boom=["KÍCH NỔ",false,"Sập mọi cầu đã gài, kéo theo xe ở trên"],sluice=["MỞ CỐNG",false,"Nước đập tràn vào chiến hào địch bên sông"],
	drop=["Đánh sập nhà",true,"Bấm vào nhà có vòng cam, nhà đổ đè lô cốt"],gust=["Gọi bão",false,"Địch gần như không thấy gì trong 25 giây"],mil=["Gọi dân quân",false,"Hai đội dân quân tới cửa vào"],dry=["Rút nước hào",false,"Hào cạn, quân qua được ở mọi chỗ"]}
const START:={0:{open=1},3:{ice=3},6:{north=1,south=1,halt=1},7:{open=1},9:{fire=2},13:{art=1},14:{breach=2},15:{land=1},18:{charge=2},21:{drop=3},24:{gust=1,mil=1,art=2,dry=1},25:{gust=2,art=1},26:{charge=1,fire=1},28:{art=1},29:{mil=1}}
var st:=0; var g; var s:Sim; var w; var T:Town; var id:=0; var x:={}; var tk:=0.0; var nodes:={}; var lv:=0.0; var seenlv:=0.0; var nb:={}
func setup(war)->void: w=war; g=war.g; s=g.sim; T=s.town; id=int(w.cf.get("id",-1)); s.tw=self; T.flooded=repath
func begin()->void: # chi goi khi vao tran moi
	x={ab=START.get(id,{}).duplicate(),t=0.0,awake=not id in [0,7]}
	if w.co:
		if w.M.get("dem",false): x.awake=false; x.ab.open=1
		var pw:Dictionary=Cdich.S().pw; if pw.get("phao",0)>0: x.ab.art=int(pw.phao)
		if pw.get("dan",0)>0: x.ab.mil=int(pw.dan)
		if w.M.get("dem",false): for q in s.squads+s.vehs: q.hold_fire=true
	match id:
		0,7:
			for q in s.squads+s.vehs: q.hold_fire=true
		1: x.dir=0; w.wave=45.0
		4: x.gust=35.0
		8:
			x.res=[]; var L:=T.blds.duplicate(); L.sort_custom(func(a,b): return hash(a.id*7919)<hash(b.id*7919))
			for b in L: if x.res.size()<7 and x.res.all(func(p): return p.distance_to(b.center())>22) and b.center().distance_to(Biome.gate(1))>34: x.res.append(_out(b))
			x.kn={}; x.res.sort_custom(func(m,n): return m.distance_to(Biome.gate(0))<n.distance_to(Biome.gate(0))); x.nx=x.res.slice(3); x.res=x.res.slice(0,3); x.nt=34.0
		10: x.crt=30.0; x.cr=[]
		12: x.storm=true
		15: x.lz=30.0; x.boats=[[3.0,["rifle"]],[9.0,["rifle"]],[17.0,["mg","eng"]],[27.0,["at","rifle"]]]
		21: x.tall=[]
		23: x.dm={}; x.prey=[]
func _out(b)->Vector3: var r:Rect2=b.rect(); return T.pos(T.near_free(T.cell(Vector3(r.get_center().x,0,r.end.y+2.5))))
func pack()->Dictionary: return {x=x,lv=lv,holes=T.holes.duplicate(true),br=T.brs.map(func(b): return b.ok),g1=Biome.P.get("g1")}
func unpack(d:Dictionary)->void:
	for k in d.x: x[k]=d.x[k] # ban luu cu thieu khoa moi thi giu gia tri dau tran
	lv=d.lv; seenlv=lv; T.lvl=lv; Biome.P.g1=d.g1; for h in d.holes: T.crack(Vector3(h[0],0,h[1]),h[2])
	for i in T.brs.size(): T.snap(T.brs[i],d.br[i])
	if not T.wf.is_empty(): T.ground.mat.set_shader_parameter("lvl",lv); T.soak(0,T.N)
	for v in s.vehs: if v.dead and T.wet(v.pos): v.hull.visible=false
# ---------- moc noi vao mo phong
func sight(t:int)->float: return .60 if t==1 and x.get("dem",0.0)>s.time else .42 if t==1 and x.get("blind",0.0)>s.time else 1.0
func veiled(u,e)->bool: return u.team==1 and x.get("storm",false) and e.pos.distance_squared_to(x.get("sc",Vector3.INF))<780 and e.pos.distance_squared_to(u.pos)>200
func vhit(v,d:float,from:Vector3,by)->float:
	if id==11 and v.name.begins_with("Bọ Cạp") and d>40:
		var a:=absf(angle_difference(v.yaw,atan2(from.x-v.pos.x,from.z-v.pos.z))); if a<.8: return d*.6
		if x.get("fl",-9.0)<s.time-4: x.fl=s.time; s.say("Trúng sườn %s!"%v.name if a<2.3 else "Trúng đuôi %s!"%v.name,v.pos,Color(1,.85,.4))
		return d*(1.5 if a<2.3 else 2.3)
	if id==23 and v.name=="Bóng Tro" and by!=null:
		var k=[1,by.sq.id] if by is Unit else [0,by.id]; x.dm[k]=x.dm.get(k,0.0)+d
	return d
func quiet()->bool: return not x.get("awake",true) or id==1 and w.t0<43 or w.M.post=="war" and s.time<50 # cho nguoi choi kip bay tran
func on_cmd(c:Array)->void: if not x.get("awake",true) and (c[0] in ["atk","fire","raze"] or c[0]=="hold" and not c[2]): wake()
func wake()->void:
	if x.awake: return
	x.awake=true; x.ab.erase("open"); if w.co: x.dem=s.time+210; s.say("Nổ súng! Địch bị bất ngờ.",null,Color(1,.8,.4)); g.fx.ui("radio",-2)
	for q in s.squads+s.vehs: q.hold_fire=false
	for u in s.units: if u.team==1 and u.st==Unit.ALIVE: u.supp=1.25
# ---------- nut bam
func btns()->Array: return x.ab.keys().filter(func(k): return x.ab[k]>0)
func use(k:String,p:=Vector3.INF)->bool: # false: chua dung duoc, da bao ly do
	if x.ab.get(k,0)<=0 or s.over>=0: return false
	var no:=func(m): s.say(m,null,Color(1,.65,.4)); return false
	match k:
		"open": wake(); return true
		"art": strike(p,6,7.0)
		"ice":
			if not T.onice(p) or T.wd(p)<3: return no.call("Hãy bấm lên mặt băng, xa bờ một chút")
			x.get_or_add("ic",[]).append([s.time+1.6,p]); s.say("Băng sắp vỡ!",p,Color(.6,.85,1))
		"north","south","halt": convoy(k); return true
		"fire":
			var b:=-1; var bd:=81.0
			for i in T.trees.size(): var d:float=T.trees[i].p.distance_squared_to(p); if d<bd and T.trees[i].fall==0 and T.trees[i].k<8 and absf(T.trees[i].p.x)<94 and not nb.has(i): bd=d; b=i
			if b<0: return no.call("Hãy bấm vào chỗ có cây")
			for i in T.trees.size(): if T.trees[i].p.distance_to(T.trees[b].p)<6: light(i)
			s.say("Rừng bắt lửa, gió thổi về phía địch",p,Color(1,.6,.3))
		"breach":
			var L=g.works.items.filter(func(i): return i.k=="wall" and i.p.distance_to(p)<7); if L.is_empty(): return no.call("Hãy bấm vào tường thành")
			strike(L[0].p,3,1.5); x.get_or_add("wl",[]).append([s.time+3.2,L[0].p])
		"land": x.lz=clampf(p.z,-70,70); s.say("Thuyền sẽ cập ở đây",Vector3(bank(x.lz),0,x.lz),Color(.6,.85,1)); return true
		"charge":
			var b=near_br(p); if b==null or not b.ok or x.get("chg",[]).has(T.brs.find(b)): return no.call("Hãy bấm vào một cây cầu còn nguyên")
			if not s.squads.any(func(q): return q.team==0 and not q.alive().is_empty() and q.center().distance_to(b.p)<24): return no.call("Cần một đội bộ binh ở gần cây cầu đó")
			x.get_or_add("chg",[]).append(T.brs.find(b)); x.ab.boom=1; s.say("Đã gài mìn. Chờ xe lên cầu rồi bấm KÍCH NỔ",b.p,Color(1,.8,.4))
		"boom":
			for i in x.chg:
				var b=T.brs[i]; for v in s.vehs: if not v.dead and not v.air and T.bridge(v.pos)==b: sink(v)
				for u in s.units: if u.st==Unit.ALIVE and T.bridge(u.pos)==b: s.hurt(u,200,b.p,null)
				for j in 4: g.fx.explosion(b.p+Vector3(randf_range(-1,1)*b.len*.4,0,randf_range(-1,1)*b.w*.3),6); g.fx.debris(b.p,Vector3(0,3,0),40,Color(.4,.3,.2),.4,7)
				g.fx.sound("boom0",b.p,4); T.snap(b,false); x.get_or_add("fix",[]).append([s.time+45,i])
			x.chg=[]; x.ab.boom=0; x.ab.charge=2; repath(); return true
		"sluice": x.flood=s.time+26; x.slt=s.time+95; s.say("Cống mở! Nước tràn vào hào địch.",null,Color(.5,.85,1)); g.fx.ui("radio",-2)
		"drop":
			var b=null; for q in T.blds: if not q.collapsed and q.rect().grow(3).has_point(Vector2(p.x,p.z)): b=q
			if b==null or b.fl<3: return no.call("Hãy bấm vào một toà nhà cao")
			topple(b)
		"gust": x.blind=s.time+25; s.say("Bão nổi lên, địch mù trong 25 giây",null,Color(.7,.9,1))
		"mil": for i in 2: militia(Biome.gate(st)+Biome.fwd(st)*(6+i*5))
		"dry": x.dryt=1; s.say("Hào quanh sở chỉ huy đang cạn",null,Color(.6,.85,1))
	x.ab[k]-=1; return true
func strike(p:Vector3,n:int,r:float)->void:
	s.say("Pháo ta đang bắn",p,Color(.6,.85,1)); g.fx.ui("radio",-4)
	for i in n: var a:=randf()*TAU; var q:=p+Vector3(cos(a),0,sin(a))*sqrt(randf())*r; q.y=.1; var t:=s.time+2.4+i*.45; s.falls.append([t-.32,q]); s.shells.append([t,q,"arty",null,null])
func militia(p:Vector3)->void: s.spawn(st,"rifle",T.pos(T.near_free(T.cell(p))),"Dân quân %d"%(x.get_or_add("mn",0)+1)); x.mn+=1
func near_br(p:Vector3):
	var b=null
	for q in T.brs: if q.p.distance_to(p)<q.len*.5+3 and (b==null or q.p.distance_to(p)<b.p.distance_to(p)): b=q
	return b
func convoy(k:String)->void:
	x.way=k
	for v in w.marked(0):
		if k=="halt": v.path=PackedVector3Array(); v.pi=0; v.order="hold"; continue
		var m:=Vector3(3,0,-44) if k=="north" else Vector3(5,0,46); var P:=T.vpath(v.pos,m) if v.pos.x<m.x-4 else PackedVector3Array(); P.append_array(T.vpath(m if P.size()>0 else v.pos,w.dest())); v.path=P; v.pi=0; v.order="move"; v.gp=null; v.dest=w.dest()
	if k!="halt" and not x.has("sc_"+k): # trinh sat soi truoc con duong da chon
		x["sc_"+k]=s.time+40; s.say("Trinh sát đang soi đường %s"%("bắc" if k=="north" else "nam"),null,Color(.6,.85,1))
func topple(b)->void:
	var c:Vector3=b.center(); c.y=0; T.collapse(b); s.say("Nhà đang đổ!",c,Color(1,.7,.35)); x.get_or_add("tp",[]).append([s.time+1.3,b.id])
func sink(v)->void: # xe chim, khong de lai xac chay
	v.dead=true; s.lose(v.team,{tank=8,sph=6,apc=5,truck=2}.get(v.kind,1)); for q in v.cargo.duplicate(): for u in q.m: if u.st==Unit.RIDE: u.st=Unit.ALIVE; u.pos=v.pos; s.die(u,"blown")
	v.cargo.clear(); v.snd.stop(); PhysicsServer3D.free_rid(v.body); T.bodies.erase(v.body); g.fx.plume(v.pos,7,8,Color(.72,.84,.92,.9)); g.fx.sound("boom1",v.pos,-4)
	var h:Node3D=v.hull; var tn:=s.create_tween().set_parallel(true); tn.tween_property(h,"position:y",-4.0,2.4).set_ease(Tween.EASE_IN); tn.tween_property(h,"rotation:x",.6,2.0); tn.chain().tween_callback(func(): h.visible=false)
	s.say(("%s địch chìm rồi!" if v.team==1 else "Mất %s, xe chìm!")%v.name,v.pos,Color(.6,.9,.6) if v.team==1 else Color(1,.4,.3))
func bank(z:float)->float: # mep bo dong cua con song phia tay
	var a:=-85.0
	while a<0 and T.wd(Vector3(a,0,z))>-1.2: a+=.8
	return a
func repath()->void: # duong cu co the da ngap hoac dut
	for q in s.squads: if q.order!="hold" and not q.alive().is_empty() and q.ride==null: s.assign(q)
	for v in s.vehs: if not v.dead and not v.air and v.pi<v.path.size() and not v.auto:
		var c:Vector3=v.path[-1]; v.path=T.vpath(v.pos,c); v.pi=0
# ---------- moi khung
func tick(d:float)->void:
	if x.is_empty(): return
	g.fx.gust=1.0 if x.get("blind",0.0)>s.time else 0.0
	if x.has("boats"): _boats()
	if x.has("cr"): _crates()
	if x.has("bn"): _flames(d)
	if absf(seenlv-lv)>.01: seenlv=move_toward(seenlv,lv,d*1.2); T.ground.mat.set_shader_parameter("lvl",seenlv)
	tk-=d; if tk>0: return
	tk=.5; var P:=s.units.filter(func(u): return u.st==Unit.ALIVE and u.team==0); var E:=s.units.filter(func(u): return u.st==Unit.ALIVE and u.team==1)
	if not x.awake:
		if s.both_ai and s.time>5: wake(); return
		for q in s.squads+s.vehs: q.hold_fire=true
		if s.lost[1]>0 or s.stat.shots>0 or E.any(func(u): return u.hp<100 or P.any(func(p): return p.pos.distance_squared_to(u.pos)<81)): wake()
	for q in x.get("ic",[]).duplicate(): if q[0]<=s.time:
		x.ic.erase(q); T.crack(q[1],7.5); g.fx.plume(q[1],10,10,Color(.80,.92,1,.9)); g.fx.sound("boom0",q[1],0); g.fx.debris(q[1],Vector3(0,4,0),50,Color(.8,.92,1),.5,7); g.fx.shake=.5
		for v in s.vehs: if v.team==0 and not v.dead and not v.air and v.pi<v.path.size(): v.path=T.vpath(v.pos,v.path[-1]); v.pi=0
	if T.holes.size()>0 or T.brs.any(func(b): return not b.ok) or lv>0: _drown()
	match id:
		1: _waves()
		3,18: _trucks()
		4: _gust()
		5: for f in T.flags: if f.own==0 and not x.get("mf",[]).has(f.name): x.get_or_add("mf",[]).append(f.name); militia(f.p+Vector3(3,0,3)); s.say("Dân làng %s cầm súng theo ta: thêm một đội dân quân"%f.name,f.p,Color(.6,.9,.6))
		6:
			for k in ["north","south"]: if x.get("sc_"+k,0.0)>s.time:
				for q in E+s.vehs.filter(func(v): return v.team==1 and not v.dead): if q.pos.x<66 and (q.pos.z<0)==(k=="north"): q.seen=maxf(q.seen,1.2)
		7: _depots(E)
		8: _rescue(P,E)
		9: _fire()
		12:
			var L:Array=w.marked(0); if L.size()>0 and x.storm:
				var c:=Vector3.ZERO; for v in L: c+=v.pos/L.size()
				x.sc=c if not x.has("sc") else x.sc.move_toward(c,2.0)
				for i in 9: var a:=randf()*TAU; var q:Vector3=x.sc+Vector3(cos(a),0,sin(a))*randf_range(19,28); var z=g.fx.puff(q+Vector3(0,randf_range(.5,4),0),randf_range(9,15),Color(.96,.86,.68,.62),randf_range(2.8,4.4),Vector3(-sin(a),.12,cos(a))*5.0,.45); z.dr=.05
		13: for t in [60,120,180,240]: if w.t0>=t and x.get("an",0)<t: x.an=t; x.ab.art=x.ab.get("art",0)+1; s.say("Ăng ten xong %d%%: thêm một lượt gọi pháo"%(t/3),null,Color(.6,.9,.6)); g.fx.ui("radio",-4)
		16: _rise()
		17: _guns(P,E)
		19:
			if T.flags[0].own==0 and not x.has("slt"): x.slt=0.0; x.ab.sluice=1; s.say("Đã chiếm cửa cống: có thể MỞ CỐNG",T.flags[0].p,Color(.6,.9,.6))
			elif x.get("slt",0.0)>0 and x.slt<s.time: x.slt=0.0; x.ab.sluice=1
			var on:bool=x.get("flood",0.0)>s.time; if on and lv<13 or not on and lv>0: _lvl(clampf(lv+(1.3 if on else -.9),0,13))
			if on: for i in g.works.items.duplicate(): if i.team==1 and T.wd(i.p)+lv>0 and i.k!="hq":
				if i.v!=null: s.hurt_v(i.v,60,i.p,null)
				else: g.works.hurt(i,60)
		20: _yield(P)
		22: if not x.has("met"):
			var tr:Array=w.marked(0); var so:=s.squads.filter(func(q): return q.team==0 and q.id>=3 and not q.alive().is_empty())
			for v in tr: if not x.has("met") and so.any(func(q): return q.center().distance_to(v.pos)<16):
				x.met=1; s.pts[0]+=150; s.say("Hai cánh quân đã gặp nhau! Thêm 150 điểm, cả đội hồi sức",v.pos,Color(.6,.95,.6)); g.fx.ui("radio",0)
				for u in P: u.hp=100.0; u.mags=maxi(u.mags,s._mags(u.w))
				for q in s.vehs: if q.team==0 and not q.dead: q.hp=minf(q.mhp,q.hp+q.mhp*.5)
		23: _hunt()
		25: _chase(P); _don()
		26: _flee()
		27: _lamp()
		29: _four()
		24: if x.get("dryt",0)==1: _lvl(maxf(-8,lv-.6)); if lv<=-8: x.dryt=2
	if x.get("blind",0.0)>s.time: # gio cuon sat dat, mong va nhanh de khong che quan ta
		for i in 8: var R:float=g.rig.size; var z=g.fx.puff(g.rig.focus+Vector3(randf_range(-.4,1.3)*R,randf_range(.4,2.5),randf_range(-1.0,.7)*R),randf_range(6,11),Color(.62,.60,.60,.34) if Biome.cur!="bang" else Color(.66,.73,.86,.60),randf_range(1.4,2.2),Vector3(-15,.2,8),.5); z.dr=.02
	for q in x.get("wl",[]).duplicate(): if q[0]<=s.time: x.wl.erase(q); for i in g.works.items.duplicate(): if i.k=="wall" and i.p.distance_to(q[1])<4.8: g.works.destroy(i)
	for q in x.get("tp",[]).duplicate(): if q[0]<=s.time:
		x.tp.erase(q); var r:Rect2=T.blds[q[1]].rect().grow(8.0)
		for v in s.vehs: if not v.dead and not v.air and r.has_point(Vector2(v.pos.x,v.pos.z)): s.hurt_v(v,900 if v.kind!="hmg" else v.mhp+1,v.pos,null)
		for i in g.works.items.duplicate(): if i.v==null and i.k!="hq" and r.has_point(Vector2(i.p.x,i.p.z)): g.works.hurt(i,900)
		for u in s.units: if u.st==Unit.ALIVE and not u.bld and r.grow(-3).has_point(Vector2(u.pos.x,u.pos.z)): s.hurt(u,90,T.blds[q[1]].center(),null)
	for q in x.get("fix",[]).duplicate(): if q[0]<=s.time: x.fix.erase(q); T.snap(T.brs[q[1]],true); s.say("Địch đã bắc lại cầu",T.brs[q[1]].p,Color(1,.6,.35))
func _lvl(v:float)->void: lv=v; T.level(v)
func _drown()->void: # xe tren ho bang, cau gay thi chim; nuoc lut thi day vao bo, chi dich bi hai
	for v in s.vehs: if not v.dead and not v.air and v.kind!="hmg" and T.wet(v.pos):
		if lv<=0 or v.team==1: sink(v)
		else: var q:=T.pos(T.near_free(T.cell(v.pos))); v.pos=v.pos.move_toward(q,2.5)
	for u in s.units: if u.st==Unit.ALIVE and u.pos.y<1 and not u.bld and T.wet(u.pos):
		if T.hole(u.pos) and u.team==1: s.die(u,"die_front"); continue
		u.pos=u.pos.move_toward(T.pos(T.near_free(T.cell(u.pos))),1.6); u.path.clear(); u.pi=0; if u.team==1: u.supp=1.2; s.hurt(u,14,u.pos,null)
func _waves()->void: # dot tan cong luan phien bac, dong, tay; bao truoc bang mui ten
	var D:=[[-4,-91],[91,0],[-91,0]]; var n:int=w.step+(1 if w.wave<24 else 0); x.dir=(maxi(1,n)-1)%3; if w.wave<24 or w.step==0: Biome.P.g1=D[x.dir]
	if w.wave<24 and x.get("said",-1)<w.step: x.said=w.step; s.say("Đợt tới từ phía %s"%["bắc","đông","tây"][x.dir],Biome.gate(1),Color(1,.7,.35)); g.fx.ui("radio",-4)
func _trucks()->void: for v in s.vehs: if v.team==1 and v.auto and not v.dead: v.seen=maxf(v.seen,1.2) # doan xe luon hien de nguoi choi can gio
func _gust()->void:
	if x.get("blind",0.0)>s.time: return
	if x.has("bon"): x.erase("bon"); x.gust=s.time+50
	if s.time>=x.gust: x.blind=s.time+25; x.bon=1; s.say("Gió giật! Địch gần như không thấy gì: tiến lên!",null,Color(.7,.9,1)); g.fx.ui("radio",-2)
func _depots(E:Array)->void:
	var L=g.works.items.filter(func(i): return i.k=="depot" and i.team==1).map(func(i): return i.p)
	for p in x.get("dep",[]): if not L.has(p): for i in 9: var a:=randf()*TAU; s.shells.append([s.time+.5+i*.5,p+Vector3(cos(a),.02,sin(a))*randf_range(2,15),"shell" if i%3 else "arty",null,null])
	if x.has("dep") and L.size()<x.dep.size(): s.say("Đạn trong kho nổ dây chuyền, lùi ra!",null,Color(1,.7,.35))
	x.dep=L
func _rescue(P:Array,E:Array)->void: # ai o gan mot minh thi go cua duoc; hai ben cung co mat thi khong ai duoc
	if s.time>x.nt and x.nx.size()>0: # cac nha sang den dan, moi 30 giay mot nha
		x.nt=s.time+30; var h2:Vector3=x.nx.pop_front(); x.res.append(h2); s.say("Thêm một nhà vừa thắp đèn cầu cứu",h2,Color(.6,.9,1)); g.fx.ui("radio",-4)
	for p in x.res.duplicate():
		var a:=P.any(func(u): return u.pos.distance_squared_to(p)<81); var b:=E.any(func(u): return u.pos.distance_squared_to(p)<81); var k:float=x.kn.get(p,0.0)
		k=k+.5 if a and not b else (k-.2 if b and not a else (k if a else move_toward(k,0,.25))); x.kn[p]=k
		if k>=5: x.res.erase(p); w.kills+=1; s.pts[0]+=70; s.say("Đã đón một gia đình: thêm 70 điểm",p,Color(.6,.95,.6)); g.fx.ui("click",-2)
		elif k<=-5: x.res.erase(p); s.say("Địch đã bắt một gia đình",p,Color(1,.5,.35)); g.fx.ui("radio",-2)
	if s.time>x.get("rn",75.0) and x.res.size()>0: # dich lung nha, moi lan mot doi, co bao
		x.rn=s.time+32; var Q:=s.squads.filter(func(q): return q.team==1 and q.alive().size()>2 and not q.ai.has("nha")); if Q.is_empty(): return
		var h:=Biome.gate(1); var q=Q[0]; var L:Array=x.res.duplicate(); L.sort_custom(func(m,n): return m.distance_to(h)<n.distance_to(h)); q.ai.nha=1; q.ai.viec=s.time+60; s.order_move([q],L[0],true); s.say("Địch đang tới một căn nhà",L[0],Color(1,.7,.35))
func pushed(k:int,L:String)->void: # lay duoc mot khoi pho: tiep vien ra tan noi, dich phan cong mot lan
	var f=T.flags["ABC".find(L[k])]; s.pts[0]+=110; g.fx.ui("radio",0); if k>=L.length()-1: return
	var p:Vector3=f.p-(Biome.gate(1)-Biome.gate(0)).normalized()*9; for i in 2: var q=s.spawn(0,["rifle","mg","at"][(k+i)%3],T.pos(T.near_free(T.cell(p+Vector3(i*5-2,0,i*3))))); q.order="hold"
	s.say("Đã vào %s: giữ 15 giây. Hai đội tiếp viện tới nơi, sau đó là %s."%[L[k],L[k+1]],f.p,Color(.6,.95,.6))
	for kk in ["rifle","rifle","mg","at"]: var q=s.spawn(1,kk,T.pos(T.near_free(T.cell(Biome.gate(1)+Vector3(randf_range(-6,6),0,randf_range(-4,4)))))); s.order_move([q],T.flags["ABC".find(L[k+1])].p,true)
func _don()->void: # hai xe don cua ta tu chay vao bai rut, khong tinh vao so doi, khong bi pha
	var L:=s.vehs.filter(func(v): return v.name=="Xe đón" and not v.dead)
	for v in L: v.hp=v.mhp
	if s.time<86 or x.has("don"): return
	x.don=1; if not L.is_empty(): return
	for i in 2: var p:Vector3=w.dest()+Vector3(4,0,-4+i*8); var v:Vehicle=s.spawn(0,"truck",Vector3(94,0,69+i*7),"Xe đón"); v.auto=true; v.yaw=-PI/2; v.path=PackedVector3Array([p]); v.pi=0; v.order="move"; v.why="Chờ đón quân"
	s.say("Hai xe đón đang vào bãi rút",w.dest(),Color(.6,.95,.6)); g.fx.ui("radio",-2)
func _chase(P:Array)->void: # vong vay khep dan: cu 38 giay hai doi lao vao cho dong quan nhat
	if s.time<x.get("cn",48.0) or P.is_empty(): return
	x.cn=s.time+38; x.ck=x.get("ck",0)+1; var c:=Vector3.ZERO; for u in P: c+=u.pos/P.size()
	var G:=[Vector3(-90,0,-18),Vector3(0,0,-90),Vector3(-90,0,-18),Vector3(9,0,90)]; var p:Vector3=G[x.ck%4]; if s.pop(1)>38: return
	for i in 2: var q=s.spawn(1,["rifle","mg","rifle","at"][(x.ck+i)%4],T.pos(T.near_free(T.cell(p*.97+Vector3(i*6-3,0,0))))); q.ai.viec=s.time+45; s.order_move([q],c,true)
	s.say("Quân Radek ập vào từ phía %s"%["tây","bắc","tây","nam"][x.ck%4],p,Color(1,.65,.35)); g.fx.ui("radio",-4)
const WAY:=[[56,-60],[14,-44],[-34,-28],[-34,22],[-4,48],[8,88]]
func _flee()->void: # xe chi huy chay tung chang, dung lai o moi moc
	var V:Array=w.marked(1); if x.has("bn"): _fire()
	for v in V: v.ai.hunt=1; v.seen=maxf(v.seen,1.2 if s.time>60 else v.seen)
	if V.is_empty() or V[0].name!="Xe chỉ huy Ilma": return
	var B=V[0]; if not x.has("wy"): x.wy=0; x.wt=60.0
	if B.hp<B.mhp*.55 and not x.has("kh"): # trung don nang: tha khoi, bo cho dung va chay tiep
		x.kh=1; x.wt=s.time; s.cover_back(B); s.say("Xe chỉ huy thả khói và bỏ chạy",B.pos,Color(1,.65,.35)); g.fx.ui("radio",-2)
	if s.time<x.wt or x.wy>=WAY.size(): return
	var p:=Vector3(WAY[x.wy][0],0,WAY[x.wy][1])
	if B.pos.distance_to(p)<9:
		x.wy+=1; x.wt=s.time+24
		if x.wy<WAY.size(): s.say("Xe chỉ huy dừng lại, đi tiếp sau 24 giây",B.pos,Color(1,.75,.4)); g.fx.ui("radio",-4)
	elif B.pi>=B.path.size() or not x.has("go") or x.go!=x.wy:
		if x.get("go",-1)!=x.wy: s.say("Xe chỉ huy đang chạy",B.pos,Color(1,.65,.35))
		x.go=x.wy; x.wt=s.time+3; for i in V.size(): s.order_move([V[i]],p+Vector3(0,0,-i*5))
func lit()->String: return "BCA"[int(s.time/45)%3] if s.time>20 else "B"
func _lamp()->void: # den hieu doi cho moi 45 giay
	var k:=lit(); if x.get("lk","")!=k:
		x.lk=k; x.ln=0; for f in T.flags: if f.name==k: s.say("Đèn hiệu %s đang sáng"%k,f.p,Color(1,.85,.4)); g.fx.ui("radio",-2)
	for f in T.flags: if f.name==k:
		if f.own==0: w.hold+=.5
		elif f.own==1: w.bad+=.5
		if s.time>x.ln: # dich cung chay theo den
			x.ln=s.time+18; var Q:=(s.squads.filter(func(q): return q.team==1 and q.alive().size()>1)+s.vehs.filter(func(v): return v.team==1 and not v.dead and v.kind in ["tank","apc"])).filter(func(q): return (q.center() if q is Squad else q.pos).distance_to(f.p)>14)
			for q in Q.slice(0,5): q.ai.viec=s.time+15; s.order_move([q],f.p+Vector3(randf_range(-7,7),0,randf_range(-7,7)),true)
func _four()->void: # ha tuong nao thi dung duoc bai cua tuong do
	for n in ["Radek","Ilma","Voss","Brandt"]: if not x.get("dn",[]).has(n) and not s.vehs.any(func(v): return v.name==n and not v.dead):
		x.get_or_add("dn",[]).append(n); g.fx.ui("radio",0); s.pts[0]+=80
		match n:
			"Radek": x.ab.mil=x.ab.get("mil",0)+2; s.say("Hạ Radek: thêm hai lượt gọi dân quân",null,Color(.62,.84,1))
			"Ilma": x.eye=s.time+90; s.say("Hạ Ilma: thấy hết quân địch trong 90 giây",null,Color(1,.72,.35))
			"Voss": var v=s.spawn(0,"tank",Biome.gate(0),"Búa Thép"); s.order_move([v],Biome.gate(0)+Biome.fwd(0)*18); s.say("Hạ Voss: chiếc tăng Búa Thép về phe ta",v.pos,Color(1,.80,.42))
			"Brandt": x.ab.art=x.ab.get("art",0)+3; w.M.shell=false; s.say("Hạ Brandt: thêm ba lượt gọi pháo, trời đã yên",null,Color(.5,.95,.65))
	if x.get("eye",0.0)>s.time: for u in s.units+s.vehs: if u.team==1: u.seen=maxf(u.seen,1.0)
func light(i:int)->void:
	var t=T.trees[i]; if t.fall>0 or t.k>=8 or nb.has(i) or absf(t.p.x)>94 or absf(t.p.z)>94 or x.get_or_add("bn",{}).size()>=60: return
	x.bn[i]=s.time+15; var W:=(Biome.gate(1)-Biome.gate(0)).normalized(); var o:=[]
	for j in T.trees.size(): var d:Vector3=T.trees[j].p-t.p; if j!=i and T.trees[j].fall==0 and d.length_squared()<90 and d.normalized().dot(W)>-.15: o.append(j)
	nb[i]=o
func _fire()->void:
	var B:Dictionary=x.get("bn",{}); if B.is_empty(): return
	for i in B.keys():
		var p:Vector3=T.trees[i].p; if not nb.has(i): nb[i]=[]
		if B[i]<s.time: B.erase(i); T.fell(i,Vector3(randf()-.5,0,randf()-.5)); T.ground.scorch(p,2.6); continue
		if B[i]<s.time+12: for j in nb[i]: if randf()<.11: light(j)
	for u in s.units: if u.st==Unit.ALIVE:
		for i in B: if T.trees[i].p.distance_squared_to(u.pos)<20: u.supp=minf(1.2,u.supp+.4); s.hurt(u,8.0 if u.team==1 else 2.0,u.pos,null); break
func _flames(d:float)->void: # lua lien tan cay, khoi den bat theo gio, chi ve cay trong man hinh
	var n:=0; var F=g.fx; var W:=(Biome.gate(1)-Biome.gate(0)).normalized()
	for i in x.bn:
		var t=T.trees[i]; if t.p.distance_to(g.rig.focus)>g.rig.size*1.15: continue
		n+=1; if n>26: return
		var k:=clampf((s.time-x.bn[i]+15)/3.0,.25,1.0); var h:float=t.s
		if randf()<d*7: F.flame(t.p+Vector3(randf_range(-1.3,1.3),h*randf_range(.45,1.0),randf_range(-1.3,1.3)),randf_range(3.2,5.4)*k,randf_range(.7,1.2),W*1.6+Vector3(0,2.2,0))
		if randf()<d*1.3: F.puff(t.p+Vector3(0,h*1.05,0),8.0*k,Color(.17,.155,.15,.72),randf_range(4,6.5),W*3.2+Vector3(0,2.6,0),.3).lit=.7
		if randf()<d*3: F.flash(Vector3(t.p.x,.2,t.p.z),13*k,Color(.42,.17,.035),.4,2)
		if randf()<d*2: F.ember(t.p+Vector3(0,h*.8,0),1)
func _crates()->void:
	if s.time>=x.crt and x.cr.size()<2:
		x.crt=s.time+34; var p:=Vector3.ZERO
		for i in 40: p=Vector3(randf_range(-40,48),0,randf_range(-40,40)); if T.free_at(p) and T.bld_at(p)==null and T._open(p,2.5) and x.cr.all(func(c): return c[0].distance_to(p)>20): break
		x.cr.append([p,s.time+12.0]); s.say("Dù tiếp tế sắp rơi, tới trước địch!",p,Color(.6,.9,1)); g.fx.ui("radio",-4)
		var a:=s.squads.filter(func(q): return q.team==1 and q.alive().size()>2 and q.kind=="rifle"); if a.size()>0: a.sort_custom(func(m,n): return m.center().distance_to(p)<n.center().distance_to(p)); a[0].ai.viec=s.time+40; s.order_move([a[0]],p,true)
	for c in x.cr.duplicate():
		if not nodes.has(c[0]): nodes[c[0]]=_crate(); s.add_child(nodes[c[0]])
		var h:=maxf(0,c[1]-s.time)*2.6; var n:Node3D=nodes[c[0]]; n.position=c[0]+Vector3(sin(s.time)*h*.05,h,0); n.get_child(1).visible=h>0
		if h>0: continue
		for o in s.units+s.vehs: if (o is Unit and o.st==Unit.ALIVE or o is Vehicle and not o.dead and not o.air) and o.pos.distance_squared_to(c[0])<22:
			x.cr.erase(c); n.queue_free(); nodes.erase(c[0]); s.pts[o.team]+=60 if o.team==0 else 30; w.kills+=int(o.team==0); x.ec=x.get("ec",0)+int(o.team==1); s.say("Ta lấy được thùng tiếp tế: thêm 60 điểm" if o.team==0 else "Địch lấy mất thùng tiếp tế",c[0],Color(.6,.95,.6) if o.team==0 else Color(1,.55,.35)); g.fx.ui("click",-2); break
func _crate()->Node3D:
	var r:=Node3D.new(); var m:=MB.new(); m.box(Vector3(0,.6,0),Vector3(1.6,1.2,1.2),Color(.46,.36,.22,0),1); m.box(Vector3(0,.6,0),Vector3(1.66,.18,1.26),Color(.16,.36,.85,0),7); var a:=MeshInstance3D.new(); a.mesh=m.mesh(); r.add_child(a)
	var c:=CylinderMesh.new(); c.top_radius=.7; c.bottom_radius=3.0; c.height=1.5; c.radial_segments=10; c.rings=1; var b:=MeshInstance3D.new(); b.mesh=c; var mt:=StandardMaterial3D.new(); mt.albedo_color=Color(.92,.88,.78); mt.cull_mode=BaseMaterial3D.CULL_DISABLED; b.material_override=mt; b.position.y=5.5; r.add_child(b); return r
func _boats()->void:
	for i in x.boats.size():
		var b:Array=x.boats[i]; if b[1]==null or s.time<b[0]: continue
		if b.size()<3: b.append(clampf(x.lz+[-7,7,0,14][i%4],-74,74))
		var e:=bank(b[2])-3.0; var u:float=(s.time-b[0])/9.0; if not nodes.has(i): nodes[i]=_boat(); s.add_child(nodes[i])
		var n:Node3D=nodes[i]; n.position=Vector3(lerpf(-97,e,1-pow(1-minf(u,1),2)),.12+sin(s.time*2+i)*.06,b[2]); n.rotation.y=PI/2
		if randf()<.3 and u<1: g.fx.puff(n.position-Vector3(3.6,0,0),2.0,Color(.86,.92,.95,.5),1.4)
		if u>=1:
			for k in b[1]: var q=s.spawn(0,k,T.pos(T.near_free(T.cell(Vector3(e+7,0,b[2]))))); s.order_move([q],Vector3(e+13,0,b[2]+randf_range(-4,4)))
			b[1]=null; s.say("Thuyền %d đã cập bến"%(i+1),Vector3(e,0,b[2]),Color(.6,.85,1)); g.fx.ui("radio",-6); if x.boats.all(func(q): return q[1]==null): x.ab.erase("land")
func _boat()->Node3D:
	var m:=MB.new(); var c:=Color(.26,.32,.27,0); m.box(Vector3(0,.15,0),Vector3(2.4,.4,7.0),c.darkened(.3),2); for q in [-1.25,1.25]: m.box(Vector3(q,.6,0),Vector3(.18,.9,7.0),c,2)
	m.box(Vector3(0,.6,-3.45),Vector3(2.6,.9,.18),c,2); m.box(Vector3(0,.75,3.6),Vector3(2.5,1.2,.16),c.lightened(.1),2,63,Basis(Vector3.RIGHT,.5)); m.box(Vector3(0,1.1,-2.7),Vector3(1.3,1.1,1.1),c.lightened(.05),2)
	var n:=MeshInstance3D.new(); n.mesh=m.mesh(); return n
func _rise()->void: # nuoc len thu hep loi cua dich
	if w.t0>45 and lv<24:
		if lv==0: s.say("Nước đang lên: hai lối ngoài sắp ngập, địch chỉ còn con đê giữa",null,Color(.5,.85,1)); g.fx.ui("radio",-2)
		if int(s.time*2)%4==0: _lvl(minf(24,lv+.7))
func _guns(P:Array,E:Array)->void:
	for v in s.vehs: if v.kind=="sph" and v.team==1 and not v.dead:
		var a:=P.filter(func(u): return u.pos.distance_squared_to(v.pos)<100).size(); var b:=E.filter(func(u): return u.pos.distance_squared_to(v.pos)<120).size()
		if a<2 or b>=a: continue
		v.team=0; v.seat=0; v.gp=null; v.salvo=0; v.dive=null; v.ammo=24; v.hp=maxf(v.hp,v.mhp*.7); v.ai={}; v.hold_fire=false; v.path=PackedVector3Array(); v.pi=0; v.order="hold"; s.marks.erase(v.id); var mt:=MB.variant({team_col=Sim.COL[0],snow_amt=.45}); v.hull.material_override=mt; v.tur.material_override=mt
		s.say("Đã chiếm khẩu %s! Chọn nó, bấm Bắn vào rồi chỉ mục tiêu."%v.name,v.pos,Color(.6,.95,.6)); g.fx.ui("radio",0)
		if not x.has("ctr"): x.ctr=1; for k in ["tank","apc"]: var q=s.spawn(1,k,Biome.gate(1)); s.order_move([q],v.pos,true); q.ai.hunt=1
		if x.ctr==1: x.ctr=2; s.say("Tăng địch đang quay lại đòi pháo",Biome.gate(1),Color(1,.6,.35))
func _yield(P:Array)->void:
	for q in s.squads: if q.team==1:
		var L:Array=q.alive(); if L.is_empty() or L.size()*2>q.m.size()+1 or not L.any(func(u): return u.supp>.75) or not L.all(func(u): return P.any(func(p): return p.pos.distance_squared_to(u.pos)<520)): continue
		var c:Vector3=q.center(); for u in L: s.drop(u); u.st=Unit.DEAD; u.why="Đầu hàng"; u.play("wounded"); s.lost[1]+=1; s.lose(1,1); s.pts[0]+=20
		s.say("%d lính địch đầu hàng: thêm %d điểm"%[L.size(),L.size()*20],c,Color(.6,.95,.6)); g.fx.ui("click",-2)
func _hunt()->void:
	var B=null; for v in s.vehs: if v.name=="Bóng Tro" and not v.dead: B=v
	if B==null: x.prey=[]; return
	B.ai.hunt=1; if s.time<x.get("hn",65.0): return
	x.hn=s.time+7; var b=null; var bs:=0.0
	for k in x.dm: x.dm[k]*=.93; var q=_who(k); if q!=null and x.dm[k]>bs: bs=x.dm[k]; b=k
	if b==null: return
	var q=_who(b); if x.prey!=b: s.say("Bóng Tro chuyển sang săn %s. Dụ nó vào mìn!"%q.name,B.pos,Color(1,.6,.35)); g.fx.ui("radio",-3)
	x.prey=b; s.order_move([B],q.center() if q is Squad else q.pos,true)
func _who(k:Array):
	if k[0]==1: for q in s.squads: if q.id==k[1] and q.team==0 and not q.alive().is_empty(): return q
	if k[0]==0: for v in s.vehs: if v.id==k[1] and v.team==0 and not v.dead and not v.air: return v
	return null
# ---------- cho man hinh: [vi tri, ban kinh, mau, chu]
func marks()->Array:
	var o:=[]; if x.is_empty(): return o
	var B:=Color(.45,.85,1); var O:=Color(1,.65,.25)
	match id:
		1: if w.wave<24: o.append([Biome.gate(1)*.93,5.0,Color(1,.35,.25),"ĐỢT TỚI"])
		7: for p in x.get("dep",[]): o.append([p,15.0,Color(1,.5,.25,.5),""])
		8: for p in x.res: var k:float=x.kn.get(p,0.0); o.append([p,3.0,B if k>=0 else O,"dân làng" if absf(k)<.3 else ("đang đón %d%%"%int(k*20) if k>0 else "địch đang bắt %d%%"%int(-k*20))])
		10: for c in x.cr: o.append([c[0],3.0,B,"tiếp tế" if s.time>c[1] else "%d giây"%ceil(c[1]-s.time)])
		12: if x.has("sc"): o.append([x.sc,27.0,Color(1,.82,.5,.8),""])
		15: if x.ab.has("land"): o.append([Vector3(bank(x.lz)+2,0,x.lz),4.0,B,"bến"])
		17: for v in s.vehs: if v.kind=="sph" and v.team==1 and not v.dead and s.marks.has(v.id): o.append([v.pos,10.0,B,"vào gần để chiếm"])
		18: for b in T.brs: o.append([b.p,6.0,O if x.get("chg",[]).has(T.brs.find(b)) else B,"đã gài mìn" if x.get("chg",[]).has(T.brs.find(b)) else ("cầu" if b.ok else "cầu gãy")])
		19: if not x.has("slt"): o.append([T.flags[0].p,4.0,B,"cửa cống"])
		21: if x.ab.get("drop",0)>0: for b in T.blds: if not b.collapsed and b.fl>=3 and g.works.items.any(func(i): return i.k=="bunker" and i.team==1 and b.rect().grow(8).has_point(Vector2(i.p.x,i.p.z))): o.append([Vector3(b.center().x,0,b.center().z),7.0,O,"có thể đánh sập"])
		25: o.append([w.dest(),18.0,B,"bãi rút"])
		26:
			o.append([w.dest(),8.0,Color(1,.4,.3),"lối thoát của địch"]); for b in T.brs: o.append([b.p,6.0,O if x.get("chg",[]).has(T.brs.find(b)) else B,"đã gài mìn" if x.get("chg",[]).has(T.brs.find(b)) else ("cầu" if b.ok else "cầu gãy")])
		27: for f in T.flags: if f.name==lit(): o.append([f.p,8.0,Color(1,.85,.35),"đang sáng: %d giây"%(45-int(s.time)%45)])
		28: if w.wave<=20 and w.step<6: o.append([Biome.gate(1)*.93,5.0,Color(1,.35,.25),"ĐỢT TỚI"])
		29: for v in w.marked(1): o.append([v.pos,6.0,Color(1,.4,.3),v.name])
		23: if x.prey.size()>0: var q=_who(x.prey); if q!=null: o.append([q.center() if q is Squad else q.pos,5.0,Color(1,.35,.25),"đang bị săn"])
	for q in x.get("ic",[]): o.append([q[1],7.5,Color(1,.4,.3),"băng sắp vỡ"])
	return o
func note()->String:
	if x.is_empty(): return ""
	if w.M.get("dem",false): return "Địch đang ngủ. Vào vị trí rồi bấm NỔ SÚNG" if not x.get("awake",true) else ("Đêm tối, địch nhìn gần: còn %d giây"%int(x.dem-s.time) if x.get("dem",0.0)>s.time else "Trời đã sáng: địch nhìn rõ trở lại")
	match id:
		0,7: return "Địch đang ngủ. Vào vị trí rồi bấm NỔ SÚNG" if not x.awake else ""
		1: return "Chuẩn bị: đợt đầu sau %d giây"%int(w.wave) if w.step==0 else ("Đợt tới từ phía %s sau %d giây"%[["bắc","đông","tây"][x.dir],int(w.wave)] if w.wave<24 else "")
		4,24: if x.get("blind",0.0)>s.time: return "ĐỊCH ĐANG MÙ: còn %d giây"%ceil(x.blind-s.time)
	match id:
		4: return "Gió giật sau %d giây"%ceil(x.gust-s.time) if x.gust>s.time else ""
		6: return "Chọn đường cho đoàn xe" if not x.has("way") else {north="Đoàn xe: cầu bắc",south="Đoàn xe: cầu nam",halt="Đoàn xe đang chờ"}[x.way]
		25: return "Đưa 4 đội bất kỳ vào vòng xanh. Xe đón tự tới sau %d giây"%ceil(100-s.time) if s.time<100 else "Xe đón đã tới. Đưa 4 đội bất kỳ vào vòng xanh"
		26: return "Xe chỉ huy xuất phát sau %d giây"%ceil(60-s.time) if s.time<60 else ("Xe chỉ huy đang dừng: %d giây"%ceil(x.wt-s.time) if x.get("wt",0.0)-s.time>4 else "Xe chỉ huy đang chạy")
		27: return "Đèn %s đang sáng, đổi sau %d giây"%[lit(),45-int(s.time)%45]
		12: return "Bão cát che đoàn xe: địch chỉ thấy ta khi ở sát"
		13: return "Ăng ten %d%%"%mini(100,int(w.t0/3))
		16: return "Nước đang lên" if lv>0 and lv<24 else ("Hai lối ngoài đã ngập" if lv>=24 else "")
		19: return "Nước đang tràn" if x.get("flood",0.0)>s.time else ("Chiếm cửa cống ở điểm A" if not x.has("slt") else "")
		23: var q=_who(x.prey) if x.prey.size()>0 else null; return "Bóng Tro đang săn %s"%q.name if q!=null else ""
	return ""
