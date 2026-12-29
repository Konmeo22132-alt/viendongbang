class_name AI
# Tuong may: gom quan, ghim mat truoc, danh vong suon, xe di cung bo binh, rut khi yeu, dao hao giu diem
var slow:=1.0 # >1: ra lenh cham nhu nguoi moi choi, chi dung khi do do kho
var g; var s:Sim; var t:int; var n:=0; var lv:=1; var post:="war"; var groups:=[]; var mem:={}; var avoid:={}; var nxt:=0.0; var buyt:=0.0; var btm:=0.0; var side:=1.0; var home:Vector3; var weak_:=false; var dig:=-99.0; var log_:={flank=0,retreat=0,assault=0,fail=0,take=0,build=0,regroup=0,ride=0}; var want:=""; var cm:=""; var stl:=""; var fav:=""; var sig:=70.0; var fist:={}; var bars:=[]; var ct:={}; var had:={}; var swt:=0.0; var sfail:=0; var waves:=0.0; var zone:=Vector3.INF
func setup(g_,team:int,level:int,posture:="war")->void: g=g_; s=g.sim; n=team; t=n&1; lv=level; post=posture; home=Biome.gate(n)+Biome.fwd(n)*11; side=1.0 if randf()<.5 else -1.0
# ---------- chi huy: kieu danh rieng (Tuong.T)
func lead(k:String)->void:
	cm=k; stl=k if k!="korvin" else Tuong.CH[randi()%4]; fav="ABC"[randi()%3]; sig=s.time+randf_range(70,100); swt=s.time+randf_range(95,130); s.pts[n]*=randf_range(.9,1.15)
func style()->String: return stl if lv>0 else ""
func act_(txt:String,p,c:=Color(1,.6,.35))->void: # bao cho nguoi choi biet chieu sap toi, de kip doi pho
	s.say(txt,p,c); if randf()<.6 and Tuong.T[cm].act.size()>0: g.war.speak(cm,Tuong.T[cm].act.pick_random())
func huong(p:Vector3)->String: # vi tri noi bang loi: gan diem nao
	var b=null
	for f in s.town.flags: if b==null or f.p.distance_to(p)<b.p.distance_to(p): b=f
	return "điểm %s"%b.name
func _adapt()->void: # Korvin: thay thua hoac het gio thi doi kieu, chon kieu khac che duoc quan nguoi choi
	if cm!="korvin" or lv<1 or s.time<swt and not (log_.fail>sfail and s.time>swt-60): return
	swt=s.time+randf_range(100,135); sfail=log_.fail; var ar:=0; var at:=0; var inf:=0
	for v in s.vehs: ar+=int(v.team!=t and not v.dead and v.kind in ["tank","apc"])
	for q in s.squads: if q.team!=t and not q.alive().is_empty(): inf+=1; at+=int(q.kind=="at")
	var W:={radek=1.0+randf(),ilma=.6+ar*.5+randf(),voss=1.8-at*.7+randf(),brandt=.3+inf*.18+randf()}; W.erase(stl); var b:="radek" if stl!="radek" else "ilma"
	for k in W: if W[k]>W[b]: b=k
	stl=b; fist={}; sig=minf(sig,s.time+25); want=""; g.war.speak("korvin",Tuong.SW[b]); s.say("Korvin đổi sang cách đánh của %s"%Tuong.T[b].nick,null,Color(1,.6,.35))
func _ambush(sq:Array)->void: # Tho San: doi dang giu cho thi nin tieng sung toi khi dich vao gan
	for q in sq:
		var hf:=false
		if style()=="ilma" and q.order=="hold" and not q.ai.has("rest"):
			var c:=P(q); hf=true
			for u in q.alive(): if u.supp>.2 or u.hp<100: hf=false; break
			if hf: for u in s.units: if u.team!=t and u.st==Unit.ALIVE and u.pos.distance_squared_to(c)<961: hf=false; break
			if hf: for v in s.vehs: if v.team!=t and not v.dead and not v.air and v.pos.distance_squared_to(c)<1300: hf=false; break
		if q.hold_fire and not hf and style()=="ilma": for u in q.alive(): u.react=minf(u.react,.1)
		q.hold_fire=hf
func _counter()->void: # Tho San: mat diem thi gom quan danh lai
	for f in s.town.flags:
		if had.get(f.name,-1)==t and f.own!=t and f.own>=0 and ct.is_empty() and style()=="ilma" and (zone==Vector3.INF or f.p.distance_to(zone)<=40): ct={f=f,t=s.time+16}; act_("Địch đang gom quân giành lại điểm %s"%f.name,f.p)
		if f.own>=0: had[f.name]=f.own
	if ct.is_empty() or s.time<ct.t: return
	s.pts[n]+=70; for w in groups: if w.st!="assault" and w.st!="flank": w.f=ct.f; w.st="new"
	ct={}
func _fist(vs:Array)->void: # Bua Thep: gom xe mot cho roi cung huc
	if style()!="voss": return
	if fist.is_empty():
		if s.time<sig: return
		var V:=vs.filter(func(v): return not v.ai.has("rest") and not v.ai.has("lift")); if V.size()<2: sig=s.time+12; return
		var b=null; var bs:=1e9
		for f in s.town.flags:
			if zone!=Vector3.INF and f.p.distance_to(zone)>40: continue
			var x:float=f.p.distance_to(home)+(60.0 if f.own==t else 0.0)+randf()*30; if x<bs: bs=x; b=f
		if b==null: sig=s.time+60; return
		var a:=free_(b.p+(home-b.p).limit_length(46)); fist={m=V.slice(0,4),f=b,a=a,t=s.time,go=false}; act_("Tiếng động cơ dồn về %s: xe địch sắp húc vào!"%huong(b.p),a)
		for v in fist.m:
			for w in groups: w.m.erase(v)
			v.ai.fist=1; _to(v,a)
		return
	fist.m=fist.m.filter(func(v): return not v.dead)
	if not fist.go and (s.time-fist.t>30 or s.time-fist.t>9 and fist.m.all(func(v): return v.pos.distance_to(fist.a)<14)):
		fist.go=true; fist.t=s.time
		for v in fist.m: _to(v,fist.f.p)
	elif fist.go and s.time-fist.t>5:
		for v in fist.m: if v.order=="hold" and v.pos.distance_to(fist.f.p)>14: _to(v,fist.f.p)
	if fist.m.is_empty() or fist.go and s.time-fist.t>45: for v in fist.m: v.ai.erase("fist")
	if fist.m.is_empty() or fist.go and s.time-fist.t>45: fist={}; sig=s.time+randf_range(80,115)
func _barrage()->void: # Nhac Truong: ban vao chỗ quan dong, bao truoc bang vong do
	for b in bars.duplicate(): if s.time>b[1]+4: bars.erase(b)
	if style()!="brandt" or s.time<sig or g.war.M.get("shell",false) or s.both_ai and t==0: return
	var bp:=Vector3.INF; var bs:=3.5
	for k in mem: if k>=0 and s.time-mem[k][1]<4:
		var n:=0.0; for j in mem: if j>=0 and mem[j][0].distance_squared_to(mem[k][0])<120: n+=1
		for u in s.units: if u.team==t and u.st==Unit.ALIVE and u.pos.distance_squared_to(mem[k][0])<200: n=0; break
		if n>bs: bs=n; bp=mem[k][0]
	if bp==Vector3.INF: sig=s.time+4; return
	bp.y=0; sig=s.time+[150.0,125.0,100.0,80.0][lv]*randf_range(.85,1.2); var t1:=s.time+8.0; bars.append([bp,t1]); act_("Pháo địch đang lấy phần tử: rời khỏi vòng đỏ!",bp,Color(1,.4,.3)); g.fx.ui("radio",-2)
	for i in [2,3,3,4][lv]: var a:=randf()*TAU; var q:=bp+Vector3(cos(a),0,sin(a))*sqrt(randf())*9.0; q.y=.1; s.falls.append([t1+i*.9-.32,q]); s.shells.append([t1+i*.9,q,"phao",null,null])
	s.falls.sort_custom(func(a,b): return a[0]<b[0])
func P(q)->Vector3: return q.center() if q is Squad else q.pos
func pw(q)->float: return q.alive().size()*1.0 if q is Squad else {tank=9.0,apc=5.0,hmg=3.0,sph=1.0}.get(q.kind,0.0)*(.3+.7*q.hp/q.mhp)
func enemy(p:Vector3,r:float)->float: # suc dich quanh p theo tri nho, khong nhin xuyen man suong
	var n:=0.0
	for k in mem: if mem[k][0].distance_squared_to(p)<r*r: n+=mem[k][2]
	return n
func mine(p:Vector3,r:float)->float:
	var n:=0.0
	for q in s.squads+s.vehs: if q.team==t and (q is Squad or not q.dead) and P(q).distance_squared_to(p)<r*r: n+=pw(q)
	return n
func free_(p:Vector3)->Vector3: return s.town.pos(s.town.near_free(s.town.cell(p.clamp(Vector3(-90,0,-90),Vector3(90,0,90)))))
func think()->void:
	if s.time<nxt: return
	nxt=s.time+[4.0,2.6,1.9,1.5][lv]*slow
	for u in s.units: if u.team!=t and u.st==Unit.ALIVE and u.seen>0: mem[u.id]=[u.pos,s.time,1.0,u.w]
	for v in s.vehs: if v.team!=t and not v.dead and v.seen>0 and not v.air: mem[-1-v.id]=[v.pos,s.time,{tank=9.0,apc=5.0,hmg=3.0}.get(v.kind,1.0),-1]
	for k in mem.keys(): if s.time-mem[k][1]>(14.0 if k>=0 else 30.0): mem.erase(k)
	var sq:=s.squads.filter(func(q): return q.seat==n and not q.alive().is_empty() and q.ride==null and q.ai.get("viec",0.0)<s.time); var vs:=s.vehs.filter(func(v): return v.seat==n and not v.dead and not v.auto and v.kind in ["tank","apc"] and not v.ai.has("hunt") and v.ai.get("viec",0.0)<s.time and not v.ai.has("fist"))
	if cm!="": _adapt(); _ambush(sq); _barrage()
	_rest(sq,vs)
	if post=="static": # giu cho, thinh thoang goi them mot doi danh lai
		if s.pts[n]>170 and s.pop(n)<24:
			var q=s.buy(n,["rifle","rifle","at","mg"].pick_random())
			if q: var L:=s.town.flags.filter(func(f): return f.name!="C"); s.order_move([q],L.pick_random().p,true)
		return
	_engineers(sq.filter(func(q): return q.kind=="eng" and not q.ai.has("rest")))
	if cm!="": _counter(); _fist(vs); vs=vs.filter(func(v): return not v.ai.has("fist"))
	_support(); _groups(sq,vs); if s.time>buyt: _buy(sq,vs)
# ---------- don vi yeu thi lui ve hoi phuc
func _rest(sq:Array,vs:Array)->void:
	for q in sq:
		var full:float=Sim.KIND[q.kind][1].size(); var k:float=q.alive().size()/full
		if q.ai.has("rest"):
			if k>=.8 or s.time>q.ai.rest+(38 if k>.4 else 60) or s.pts[n]<30 and s.time>q.ai.rest+22: q.ai.erase("rest")
		elif lv>0 and post!="static":
			var sup:=0.0; for u in q.alive(): sup+=u.supp/q.alive().size()
			var low:bool=q.alive().all(func(u): return u.mags<=1 and u.w!=3)
			if k<=.45 or low or (sup>.85 and enemy(P(q),34)>mine(P(q),24)*2.0): _back(q)
	for v in vs:
		if v.ai.has("rest"):
			if v.hp>v.mhp*.85 or s.time>v.ai.rest+55: v.ai.erase("rest")
		elif lv>0 and v.hp<v.mhp*.40: _back(v)
func _back(q)->void:
	q.ai.rest=s.time; log_.retreat+=1; var b:=home; var bs:=P(q).distance_to(home)
	for i in s.works.items: if i.team==t and i.done and i.k==("rally" if q is Squad else "repair"): var d:float=i.p.distance_to(P(q)); if d<bs: bs=d; b=i.p+Vector3(5,0,5)
	for w in groups: w.m.erase(q)
	s.order_move([q],free_(b+Vector3(randf_range(-7,7),0,randf_range(-4,4)))); q.order="retreat" if q is Squad else "move"
	if lv>1 or t==0: s.cover_back(q)
# ---------- nhom chien dau
func _pick(p:Vector3)->Dictionary:
	var best={}; var bs:=1e9
	for f in s.town.flags:
		if zone!=Vector3.INF and f.p.distance_to(zone)>40: continue
		var sc:float=f.p.distance_to(p)*.5+enemy(f.p,30)*(2.2 if lv>1 else 1.2)+randf()*14-(16.0 if f.name==fav and cm!="" else 0.0)
		if weak_: sc+=f.p.distance_to(home)*.8
		if f.own==t: sc+=20 if enemy(f.p,26)>mine(f.p,22) else 75
		for w in groups: if w.f==f: sc+=34
		for o in s.ais: if o!=self and o.t==t: for w in o.groups: if w.f==f: sc+=16 # hai may chia nhau muc tieu
		if avoid.get(f.name,-99.0)>s.time: sc+=55
		if sc<bs: bs=sc; best=f
	return best
func _groups(sq:Array,vs:Array)->void:
	var busy:={}
	for w in groups:
		w.m=w.m.filter(func(q): return (q is Squad and not q.alive().is_empty() and q.ride==null) or (q is Vehicle and not q.dead)); for q in w.m: busy[q]=1
	groups=groups.filter(func(w): return w.m.size()>0)
	if lv>0: # thua quan thi gom ca lai thanh mot mui, khong danh le
		var a:=0.0; var b:=0.0
		for q in s.squads+s.vehs:
			if q is Vehicle and q.dead: continue
			if q.team==t: a+=pw(q)
			else: b+=pw(q)
		var ws:=weak_; weak_=a<b*(.92 if weak_ else .66)
		if weak_ and not ws and s.time>dig+70 and post=="war": # lui han ve gan so chi huy, bu quan, cho du luc
			dig=s.time+100; log_.pull=log_.get("pull",0)+1; groups=[]; busy={}
			for q in sq+vs: if not q.ai.has("rest") and q.kind!="eng": q.ai.erase("guard"); _to(q,home*.8+Vector3(randf_range(-16,16),0,randf_range(-10,10)))
		if dig>s.time:
			if weak_: return
			dig=s.time-30
	for q in sq: if q.ai.has("guard"): for f in s.town.flags: if f.name==q.ai.get("guard","") and (f.own!=t and enemy(f.p,26)<1 or weak_): q.ai.erase("guard")
	var idle:=(sq+vs).filter(func(q): return not busy.has(q) and not q.ai.has("rest") and not q.ai.has("guard") and q.kind!="eng" and not (q is Squad and q.ai.get("wait",0.0)>s.time))
	for q in idle: # nhap vao nhom dang gom, neu khong thi lap nhom moi
		var hit=null
		for w in groups: if w.st in ["gather","new"] and w.m.size()<(5 if lv>0 else 3) and (hit==null or q is Vehicle and not w.m.any(func(x): return x is Vehicle)): hit=w
		if hit: hit.m.append(q); _to(q,hit.a)
		elif groups.size()<(1 if weak_ else (3 if lv<2 else 2)): var f=_pick(P(q)); if not f.is_empty(): groups.append({m=[q],f=f,st="new",t=s.time,a=Vector3.ZERO,p0=0.0,sd=side,wp=Vector3.ZERO}); side=-side
	for w in groups: _run(w)
func _to(q,p:Vector3,atk:=false,fl:=-1)->void: s.order_move([q],free_(p+Vector3(randf_range(-6,6),0,randf_range(-6,6))) if fl<0 else p,atk,fl)
func _run(w:Dictionary)->void:
	var f=w.f; var inf:Array=w.m.filter(func(q): return q is Squad); var veh:Array=w.m.filter(func(q): return q is Vehicle); var c:=Vector3.ZERO; for q in w.m: c+=P(q)/w.m.size()
	var pow_:=0.0; for q in w.m: pow_+=pw(q)
	match w.st:
		"new":
			var d:Vector3=(home-f.p)*Vector3(1,0,1); w.a=free_(f.p+d.normalized()*minf(44,d.length()*.55)); w.st="gather"; w.t=s.time; log_.regroup+=1
			for q in w.m: _to(q,w.a)
			_lift(inf,w.a)
		"gather":
			var near:Array=w.m.filter(func(q): return P(q).distance_to(w.a)<17); var need:=[1,2,3,3][lv] as int; if f.own==t: need=1
			elif weak_: need+=1
			if near.size()>=need and near.size()>=w.m.size()*.65 or s.time-w.t>[14.0,30.0,42.0,40.0][lv]:
				if s.time-w.t<70 and lv>0 and pow_<enemy(f.p,30)*.8: return # chua du suc thi cho them
				w.p0=maxf(1,pow_); w.t=s.time; var d:Vector3=((f.p-w.a)*Vector3(1,0,1)).normalized(); var sd:Vector3=Vector3(d.z,0,-d.x)*w.sd
				if enemy(f.p+sd*26,18)>enemy(f.p-sd*26,18): sd=-sd # chon suon it dich hon
				w.st="flank" if lv>0 and inf.size()>1 and style()!="voss" else "assault"; w.wq=free_(f.p-sd*33-d*3); w.wp=free_(f.p+sd*31-d*4); w.fk=[]; log_.assault+=1
				if w.st=="flank":
					log_.flank+=1; inf.sort_custom(func(a,b): return int(a.kind=="mg" or a.kind=="at")>int(b.kind=="mg" or b.kind=="at"))
					for i in inf.size():
						if style()=="radek" and inf.size()>1: w.fk.append(inf[i]); _to(inf[i],w.wp if i%2 else w.wq) # hai canh cung luc
						elif i<maxi(1,inf.size()/2): _to(inf[i],f.p-d*27,true) # to hoa luc ghim mat truoc
						else: w.fk.append(inf[i]); _to(inf[i],w.wp)
					for v in veh: _to(v,f.p-d*31,true)
					if style()=="radek" and s.time>sig: sig=s.time+80; act_("Địch chia làm hai cánh, đang vòng quanh %s"%huong(f.p),f.p)
				else: for q in w.m: _to(q,f.p,true)
		"flank":
			var ready:bool=w.fk.all(func(q): return q.alive().is_empty() or P(q).distance_to(w.wp)<11 or P(q).distance_to(w.get("wq",w.wp))<11 or q.order=="hold")
			if ready or s.time-w.t>34:
				w.st="assault"; w.t=s.time
				for q in w.fk: if w.m.has(q): _to(q,f.p,true)
				for v in veh: v.ai.hold=s.time+5
		"assault":
			if f.own==t and enemy(f.p,24)<=pow_*.5: w.st="hold"; w.t=s.time; log_.take+=1; _garrison(w,inf); return
			for v in veh: # xe chi tien khi bo binh da o phia truoc
				if v.ai.get("hold",0.0)<s.time and v.order=="hold": var lead:=inf.any(func(q): return P(q).distance_to(f.p)<P(v).distance_to(f.p)-3) or inf.is_empty() or lv==0 or style()=="voss"; if lead: v.ai.hold=s.time+6; _to(v,P(v).lerp(f.p,.45),true)
			for q in inf: if q.order=="hold" and P(q).distance_to(f.p)>11: _to(q,f.p,true)
			if pow_<w.p0*(.42 if lv<3 else .5) and enemy(f.p,30)>pow_ or s.time-w.t>110: # thua thi rut, nho cho mat quan, doi huong
				log_.fail+=1; avoid[f.name]=s.time+75; var d:Vector3=(home-f.p)*Vector3(1,0,1); w.a=free_(c+d.normalized()*34); w.f=_pick(c); w.st="gather"; w.t=s.time; w.sd=-w.sd
				for q in w.m: _to(q,w.a)
		"hold":
			if s.time-w.t>9 or f.own!=t: w.f=_pick(c); w.st="new"
func _garrison(w:Dictionary,inf:Array)->void: # de lai mot doi giu diem vua chiem
	if inf.size()<2 or post=="waves": return
	var n:=0
	for q in s.squads: n+=int(q.team==t and q.ai.get("guard","")==w.f.name and not q.alive().is_empty())
	if n>0: return
	inf.sort_custom(func(a,b): return int(a.kind=="mg")*3-a.alive().size()*.2>int(b.kind=="mg")*3-b.alive().size()*.2); var q:Squad=inf[0]; q.ai.guard=w.f.name; w.m.erase(q); var tp:Vector3=w.f.p+Vector3(randf_range(-5,5),0,randf_range(-5,5)); var fl:=-1
	for b in s.town.blds: if not b.collapsed and b.center().distance_to(w.f.p)<24 and randf()<.5: tp=b.center(); fl=mini(1,b.fl-1); break
	s.order_move([q],tp,true,fl)
func _lift(inf:Array,p:Vector3)->void: # thiet giap ranh cho bo binh di xa
	if lv<1: return
	for q in inf:
		if P(q).distance_to(p)<70: continue
		for v in s.vehs: if v.seat==n and v.kind=="apc" and not v.dead and v.cargo.is_empty() and not v.ai.has("rest") and not v.ai.has("lift") and v.pos.distance_to(P(q))<22 and s.vehs_wait(v,q)==0:
			if s.board(q,v):
				v.ai.lift=p; v.ai.lt=s.time; log_.ride+=1; for w in groups: w.m.erase(v)
			break
func _support()->void:
	for v in s.vehs:
		if v.seat!=n or v.dead: continue
		if v.ai.has("lift"):
			var full:bool=v.cargo.size()>0 and v.cargo.all(func(q): return q.alive().is_empty())
			if full and v.order=="hold" and v.pos.distance_to(v.ai.lift)>12 and not v.ai.has("go"): v.ai.go=1; s.order_move([v],v.ai.lift)
			elif v.cargo.size()>0 and (v.pos.distance_to(v.ai.lift)<13 or v.hp<v.mhp*.5 or enemy(v.pos,30)>4 or v.ai.has("go") and v.order=="hold"): s.eject(v); v.ai.erase("lift"); v.ai.erase("go")
			elif s.time-v.ai.lt>50: s.eject(v); v.ai.erase("lift"); v.ai.erase("go")
		elif v.kind=="drone" and v.order=="hold" or v.kind=="drone" and v.pi>=v.path.size(): var w=groups.pick_random() if groups.size()>0 else null; var p:Vector3=(w.f.p if w else s.town.flags.pick_random().p)+Vector3(randf_range(-16,16),0,randf_range(-16,16)); s.order_move([v],p)
		elif v.kind=="fpv" and v.dive==null:
			var b=null; var bs:=1e9
			for e in s.vehs: if e.team!=t and not e.dead and not e.air and e.seen>0: var d:float=e.pos.distance_to(v.pos)*(1.0 if e.kind!="truck" else 1.6); if d<bs: bs=d; b=e
			if b: v.dive=b
			elif v.pi>=v.path.size(): s.order_move([v],home*.35+s.town.flags.pick_random().p*.6)
			if v.bat<14 and b==null: for e in s.units: if e.team!=t and e.st==Unit.ALIVE and e.seen>0 and not e.bld: v.dive=e; break
		elif v.kind=="sph" and v.order=="hold" and v.pos.distance_to(home)>26 and not v.ai.has("set"): v.ai.set=1; s.order_move([v],home+Vector3(-14,0,0))
# ---------- cong binh
func _engineers(en:Array)->void:
	if lv<1: return
	for q in en:
		if q.jobs.size()>0 or s.time<q.ai.get("next",0.0): continue
		q.ai.next=s.time+9; var pl:=[]; var cnt:={}
		for i in s.works.items: if i.seat==n: cnt[i.k]=cnt.get(i.k,0)+1
		var fr=null; var bs:=1e9
		for f in s.town.flags: if f.own==t and enemy(f.p,30)<3: var d:float=f.p.distance_to(P(q)); if d<bs: bs=d; fr=f
		if cnt.get("depot",0)<1+int(lv>1) and s.pts[n]>190: pl=_try("depot",home+Vector3(-22,0,0),24)
		elif fr and cnt.get("rally",0)<1 and s.pts[n]>170: pl=_try("rally",fr.p.lerp(home,.35),18)
		elif fr:
			var d:Vector3=((-home-fr.p)*Vector3(1,0,1)).normalized(); var sd:=Vector3(d.z,0,-d.x); var o:Vector3=fr.p+d*13; var tr:=0
			for i in s.works.items: tr+=int(i.team==t and i.k=="trench" and i.p.distance_to(fr.p)<24)
			if tr<4 and s.pts[n]>40:
				pl=s.works.place(n,"trench",o-sd*7,o+sd*7); if pl.is_empty(): pl=s.works.place(n,"bags",o-sd*5.4-d*3,o+sd*5.4-d*3)
			elif cnt.get("nest",0)<lv+1 and s.pts[n]>130: pl=_try("nest",fr.p+d*8+sd*randf_range(-8,8),10,d)
			elif lv>1 and cnt.get("wire",0)<9 and s.pts[n]>90: pl=s.works.place(n,"wire",o+d*7-sd*7,o+d*7+sd*7)
			elif lv>1 and cnt.get("mine",0)<8 and s.pts[n]>120: pl=s.works.place(n,"mine",fr.p+d*17-sd*4,fr.p+d*17+sd*4)
			elif cnt.get("medic",0)<1 and s.pts[n]>240: pl=_try("medic",fr.p.lerp(home,.5),18)
			elif cnt.get("repair",0)<1 and s.pts[n]>280: pl=_try("repair",home+Vector3(18,0,0),24)
		if pl.size()>0: log_.build+=1; s.build_order([q],n,pl)
func _try(k:String,p:Vector3,r:float,d:=Vector3.ZERO)->Array:
	for i in 14:
		var q:=p+Vector3(randf_range(-r,r),0,randf_range(-r,r))*(i/14.0); var o:=s.works.place(n,k,q,q+d*3); if o.size()>0: return o
	return []
# ---------- mua quan theo tinh hinh
func _buy(sq:Array,vs:Array)->void:
	buyt=s.time+[7.0,3.5,2.5,2.0][lv]*slow; if post=="hold" and s.pop(n)>int(s.cap(n)*.6): return
	if s.pts[n]<200 and sq.any(func(q): return q.ai.has("rest")): return # danh diem bu quan truoc
	var K:={}
	for q in sq: K[q.kind]=K.get(q.kind,0)+1
	for v in s.vehs: if v.seat==n and not v.dead and not v.auto: K[v.kind]=K.get(v.kind,0)+1
	var arm:=0; var sf:=0
	for k in mem: if k<0: arm+=int(mem[k][2]>4); sf+=int(mem[k][2]<=4)
	if want=="":
		var L:=[["rifle",4.0-K.get("rifle",0)*.7],["mg",2.0-K.get("mg",0)*.8],["at",1.2+arm*1.6-K.get("at",0)*1.1],["apc",1.6-K.get("apc",0)*1.3],["tank",1.9-K.get("tank",0)*1.0]]
		if lv>0: L.append(["eng",2.6-K.get("eng",0)*2.6]); L.append(["drone",1.3-K.get("drone",0)*1.6])
		if lv>0: L.append(["fpv",arm*1.3+sf*.4-K.get("fpv",0)*1.5])
		if lv>1 and not (s.mild and t==1 and s.vehs.any(func(v): return v.kind=="sph" and v.team==1 and not v.dead)): L.append(["sph",1.6-K.get("sph",0)*1.7]) # ca phe dich chi mot khau
		if cm!="": var B:Dictionary=Tuong.T[stl].buy; for q in L: q[1]+=B.get(q[0],0.0)
		var best:=-1e9
		for q in L: var x:float=q[1]+randf()*1.6; if x>best: best=x; want=q[0]
		if (sq.size()+K.get("eng",0))<3 and want in ["tank","sph","drone"]: want="rifle"
	if s.buy(n,want)!=null: want=""
	elif s.pop(n)>=s.cap(n)-3: want=""
