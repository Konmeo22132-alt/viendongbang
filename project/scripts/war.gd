class_name War extends Node
# Dieu khien mot tran: luat, do kho, nhiem vu, huong dan, lenh nguoi choi
const DIFF:=["Dễ","Thường","Khó","Rất khó"]
const START:=[[["rifle",20,72],["rifle",34,70],["mg",14,64],["at",38,62],["eng",22,78],["tank",27,82],["apc",27,64]],[["rifle",18,-66],["rifle",33,-70],["mg",10,-60],["at",36,-64],["eng",22,-74],["tank",27,-80],["apc",27,-66]]]
const MIS:=[
	{n="Đặt chân",d="Đội tiền trạm vào thị trấn lúc sáng sớm. Chiếm hai điểm A và B trước khi địch kịp tăng cường.",sky="dawn",lv=0,post="hold",me=[["rifle",20,72],["rifle",32,72],["mg",26,76],["apc",27,64]],en=[["rifle",12,-16],["mg",16,-20],["rifle",58,22],["rifle",20,-60]],pts=[160,60],goal=["Chiếm điểm A","Chiếm điểm B","Giữ cả hai trong 20 giây"],win="hold:AB:20",inc=[1.0,.45]},
	{n="Giữ ngã tư",d="Địch phản công. Đào hào, dựng ụ súng quanh điểm A và cầm cự năm phút.",sky="day",lv=1,post="waves",me=[["rifle",14,-10],["mg",8,-12],["eng",12,-6],["eng",18,-4],["at",16,-8],["truck",24,6]],en=[["rifle",20,-80],["rifle",30,-82]],pts=[330,150],goal=["Giữ điểm A trong 5 phút","Không để mất A quá 40 giây"],win="defend:A:300",own={A=0},inc=[1.1,1.0]},
	{n="Tiếng gầm phía bắc",d="Hai khẩu pháo tự hành địch đang nã vào thị trấn. Pháo bắn là lộ vị trí: tìm vòng đỏ trên bản đồ rồi phá.",sky="dusk",lv=0,post="war",me=[["rifle",20,66],["rifle",34,66],["at",38,62],["tank",27,72],["drone",27,60],["fpv",24,66],["fpv",30,66]],en=[["rifle",-70,-58],["mg",-82,-52],["rifle",14,-30],["sph",-80,-78],["sph",-66,-80]],pts=[380,100],goal=["Phá hai khẩu pháo tự hành"],win="kill:sph",inc=[1.2,.35]},
	{n="Cắt đường tiếp tế",d="Đêm nay bốn xe tải địch sẽ qua đường lớn. Phục kích chúng, hoặc phá thẳng kho.",sky="night",lv=2,post="war",me=[["rifle",20,60],["at",32,60],["at",24,64],["mg",30,66],["eng",27,70],["apc",27,62]],en=[["rifle",20,-50],["mg",32,-48],["rifle",12,-18],["apc",27,-60]],pts=[280,150],goal=["Diệt 4 xe tải tiếp tế, hoặc phá kho địch"],win="trucks:4",works=[["depot",12,-46]],inc=[1.0,.8]},
	{n="Viễn Đông Băng",d="Tổng tấn công. Phá sở chỉ huy địch ở rìa bắc thị trấn.",sky="storm",lv=2,post="war",me=START[0],en=[["rifle",18,-66],["rifle",33,-60],["mg",10,-24],["at",36,-64],["eng",20,-40],["tank",27,-76],["apc",27,-60]],pts=[520,280],goal=["Phá sở chỉ huy địch"],win="hq",works=[["bunker",16,-52],["nest",36,-50]],inc=[1.25,.95]}]
const SKY:={day=[Color(1,.90,.76),.91,Color(.66,.72,.88),.56,Color(1,1,1)],dawn=[Color(1,.82,.66),.88,Color(.68,.71,.87),.57,Color(1,.98,.97)],dusk=[Color(1,.74,.50),.84,Color(.62,.63,.80),.54,Color(1,.97,.93)],night=[Color(.70,.78,1),.44,Color(.50,.56,.76),.52,Color(.88,.92,1)],storm=[Color(.86,.90,1),.55,Color(.70,.76,.90),.72,Color(.93,.96,1)]}
var g; var s:Sim; var cf:={}; var M:={}; var net=null; var t0:=0.0; var hold:=0.0; var bad:=0.0; var step:=0; var chk:=0.0; var done:=[]; var wave:=0.0; var kills:=0; var tut:Tutor; var saved:=false
func start(c:Dictionary)->void:
	s=g.sim; cf=c; var d:=-1; var data=null
	if c.get("mode","")=="load":
		data=Store.read(c.slot); if data==null: g.info="Không đọc được bản lưu"; g.state="menu"; cf={}; c={}
		else: cf=data.cf; c=cf
	if g.auto=="ft" and OS.get_environment("PLAN")!="luu" and not OS.has_environment("CF"): c.mode="tutorial"
	var md:String=c.get("mode","menu"); d=c.get("diff",1); sky("day")
	var cl:bool=md=="net" and Net.live and not Net.live.host; s.me=int(cl); Sim.COL=[Color(.80,.14,.10),Color(.16,.36,.85)] if cl else [Color(.16,.36,.85),Color(.80,.14,.10)]
	for h in [[0,Vector3(12,0,83)],[1,Vector3(12,0,-86)]]: g.works.clear(h[1],6); if data==null: g.works.add(h[0],"hq",h[1],PI if h[0]==0 else 0.0,true)
	match md:
		"mission":
			M=MIS[c.id]; sky(M.sky); s.pts=[float(M.pts[0]),float(M.pts[1])]; s.inc=M.inc.duplicate(); s.skill=[1.0,[.55,.7,.82,.95][M.lv]]; s.bleed=0.0; done.resize(M.goal.size()); done.fill(false)
			if data==null:
				put(0,M.me); put(1,M.en); for k in M.get("own",{}): setflag(k,M.own[k])
				for w in M.get("works",[]): g.works.clear(Vector3(w[1],0,w[2]),5); g.works.add(1,w[0],Vector3(w[1],0,w[2]),0.0,true)
				if M.win=="kill:sph": for v in s.vehs: if v.kind=="sph" and v.team==1: v.ai.set=1 # giu tran dia, may khong keo di
				if M.win.begins_with("hold"): setflag("A",1); setflag("B",1)
			ai(1,M.lv,M.post)
		"tutorial":
			s.bleed=0; s.pts=[420.0,0.0]; s.inc=[1.0,0.0]; s.skill=[1.3,.3]; if data==null: put(0,[["rifle",20,72],["eng",32,74],["apc",27,66]])
			tut=Tutor.new(); tut.w=self; tut.g=g
		"net":
			net=Net.live; s.pts=[320.0,320.0]
			if net.host: put(0,START[0]); put(1,START[1])
			net.begin(self)
		_:
			s.skill=[1.0,[.5,.78,.95,1.08][d]]; s.inc=[[1.25,1.0,1.0,1.0][d],[.62,.85,1.05,1.25][d]]
			if g.auto=="ai":
				s.both_ai=true; if not OS.has_environment("REAL"): s.skill=[1.0,1.0]; s.inc=[1.0,1.0]
			if data==null: put(0,START[0]); put(1,START[1])
			if g.auto!="trailer": ai(1,d)
			if s.both_ai: ai(0,int(OS.get_environment("DIFF0")) if OS.has_environment("DIFF0") else d)
	if g.auto=="ai" and md=="mission": s.both_ai=true; ai(0,2); if M.win.begins_with("defend"): s.ais[-1].zone=Vector3(16,0,-8)
	if data: Store.unpack(g,data.st); unpack(data.war)
	elif md=="mission":
		var c0:=Vector3.ZERO; for q in g.roster(): c0+=(q.center() if q is Squad else q.pos)/g.roster().size()
		look(c0)
	else: look(Vector3(27,0,-62 if s.me==1 else 62))
	if md=="menu": g.rig.tf=Vector3(6,0,6); g.rig.focus=g.rig.tf; g.rig.tsize=64; g.rig.size=64
	elif data==null: s.say({mission="Nhiệm vụ: "+M.get("n",""),tutorial="Huấn luyện bắt đầu"}.get(md,"Giữ A, B, C để rút cạn quân lực của địch"),null,Color(.95,.72,.30))
func look(p:Vector3)->void: g.rig.tf=p*Vector3(1,0,1); g.rig.focus=g.rig.tf
func title()->String: return "Nhiệm vụ %d: %s"%[cf.id+1,M.n] if cf.get("mode","")=="mission" else ("Huấn luyện" if cf.get("mode","")=="tutorial" else "Đánh nhanh, %s"%DIFF[cf.get("diff",1)])
func ai(t:int,lv:int,post:="war")->void: var a:=AI.new(); a.setup(g,t,lv,post); s.ais.append(a); if post=="hold": a.zone=Vector3(30,0,0); a.post="static" if lv==0 else "hold"
func put(t:int,L:Array)->void: for q in L: s.spawn(t,q[0],Vector3(q[1],0,q[2]))
func setflag(n:String,t:int)->void: for f in s.town.flags: if f.name==n: f.own=t; f.prog=1.0 if t==0 else -1.0; f.node.material_override=MB.variant({team_col=Sim.COL[t],snow_amt=0.0})
func sky(k:String)->void:
	var c:Array=SKY[k]; var r:Rig=g.rig; r.sun.light_color=c[0]; r.sun.light_energy=c[1]; r.env.ambient_light_color=c[2]; r.env.ambient_light_energy=c[3]; g.fx.tone(c[4])
func pack()->Dictionary: return {t0=t0,hold=hold,bad=bad,step=step,done=done,wave=wave,kills=kills,tut=tut.i if tut else 0}
func unpack(d:Dictionary)->void:
	for k in ["t0","hold","bad","step","done","wave","kills"]: set(k,d[k])
	if tut: tut.i=d.tut
# ---------- lenh
func pick(t:int,a:Array)->Array:
	var o:=[]
	for e in a:
		if e[0]: if e[1]>=0 and e[1]<s.squads.size() and s.squads[e[1]].team==t and not s.squads[e[1]].living().is_empty(): o.append(s.squads[e[1]])
		if not e[0]: for v in s.vehs: if v.id==e[1] and v.team==t and not v.dead and not v.auto: o.append(v)
	return o
func run(t:int,c:Array)->bool:
	var L:Array=pick(t,c[1]) if c.size()>1 and c[1] is Array else []
	match c[0]:
		"move": s.order_move(L,c[2],c[3],c[4],c[5])
		"atk":
			var e=null
			if c[2]=="u": for u in s.units: if u.id==c[3] and u.team!=t: e=u
			if c[2]=="v": for v in s.vehs: if v.id==c[3] and v.team!=t: e=v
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
				elif not q.alive().is_empty(): q.jobs.clear(); q.dest=q.center(); q.face=s.threat(t,q.dest); s.assign(q,q.alive()[0].fl)
		"hold": for q in L: q.hold_fire=c[2]
		"retreat": s.order_move(L,Vector3(27,0,80 if t==0 else -80)); for q in L: q.order="retreat"
		"fire":
			for q in L: if q is Vehicle and q.kind!="truck":
				if q.kind=="fpv":
					var e=null; var bd:=6.0; for x in s.vehs+s.units: if x.team!=t and s.valid(x) and x.pos.distance_to(c[2])<bd: bd=x.pos.distance_to(c[2]); e=x
					if e: q.dive=e
				elif not q.air: q.gp=c[2]; q.salvo=0
		"buy": return s.buy(t,c[1])!=null
		"build":
			if not Works.K.has(c[1]) or c[1]=="hq": return false
			return s.build_order(pick(t,c[4]),t,g.works.place(t,c[1],c[2],c[3]))
	return true
# ---------- luat
var lt:=-1.0
func _process(d:float)->void:
	if g.state=="menu" or s.puppet: return
	d=s.time-lt if lt>=0 else 0.0; lt=s.time # tinh theo gio cua tran
	for a in s.ais: if s.over<0: a.think()
	if tut and (g.auto!="ft" or OS.get_environment("PLAN")=="hl"): tut.tick(d)
	if M.is_empty() or s.over>=0: return
	t0+=d; chk-=d; if chk>0: return
	chk=.5; var w:PackedStringArray=M.win.split(":"); var F:={}; for f in s.town.flags: F[f.name]=f.own
	match w[0]:
		"hold": done[0]=F.A==0; done[1]=F.B==0; hold=hold+.5 if done[0] and done[1] else 0.0; if hold>=float(w[2]): end(0)
		"defend":
			wave-=.5; bad=bad+.5 if F.A==1 else maxf(0,bad-.25); if bad>=40: end(1)
			if wave<=0: wave=52; step+=1; s.pts[1]+=110+step*45; s.say("Đợt tấn công %d"%step,null,Color(1,.6,.35))
			if t0>=float(w[2]): done[0]=true; done[1]=true; end(0)
		"kill":
			if w[1]=="sph": shelling()
			if not s.vehs.any(func(v): return v.kind==w[1] and v.team==1 and not v.dead): done[0]=true; end(0)
		"trucks":
			kills=0; for v in s.vehs: kills+=int(v.kind=="truck" and v.team==1 and v.dead)
			if kills>=int(w[1]) or not g.works.items.any(func(i): return i.k=="depot" and i.team==1): done[0]=true; end(0)
		"hq": if not g.works.items.any(func(i): return i.k=="hq" and i.team==1): done[0]=true; end(0)
	if s.over<0 and (not g.works.items.any(func(i): return i.k=="hq" and i.team==0) or g.roster().is_empty() and s.pts[0]<140): end(1)
func shelling()->void: # hai khau thay nhau ban quay roi, moi loat 3 qua, lech de nguoi choi kip tan ra
	if t0<wave or t0<15: return
	var G:=s.vehs.filter(func(v): return v.kind=="sph" and v.team==1 and not v.dead); var Q:=s.squads.filter(func(q): return q.team==0 and not q.alive().is_empty())
	if G.is_empty() or Q.is_empty(): return
	if step==0: s.say("Chọn một drone cảm tử (Ong) rồi bấm chuột phải vào pháo có vòng đỏ. Mỗi chiếc đủ phá một khẩu.",null,Color(.95,.72,.30))
	var v=G[step%G.size()]; step+=1; wave=t0+26; var a:=randf()*TAU; var p:Vector3=Q[randi()%Q.size()].center()+Vector3(cos(a),0,sin(a))*randf_range(13,21); p.y=0
	if p.distance_to(v.pos)>32: v.gp=p; v.salvo=3; v.ammo=maxi(v.ammo,8)
func end(t:int)->void:
	if s.over>=0: return
	s.over=t; g.fx.ui("radio",0); if t==0 and cf.get("mode","")=="mission": Cfg.v.camp=maxi(Cfg.v.camp,cf.id+1); Cfg.save()
func status()->String:
	if M.is_empty(): return ""
	var w:PackedStringArray=M.win.split(":")
	match w[0]:
		"hold": return "Đã giữ %d / %s giây"%[int(hold),w[2]] if hold>0 else ""
		"defend": return "Còn %d:%02d"%[int(300-t0)/60,int(300-t0)%60]+("  ·  MẤT ĐIỂM A: %d giây nữa là thua"%int(40-bad) if bad>0 else "")
		"trucks": return "Đã diệt %d / %s xe"%[kills,w[1]]
	return ""
func net_act(k:String)->void: Net.act(g,k)
