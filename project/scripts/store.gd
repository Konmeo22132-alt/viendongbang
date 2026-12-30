class_name Store
# Luu / tai tran: chi luu trang thai, khong luu luoi tam giac
static func path(s:String)->String: return "user://tran_%s.sav"%s
static func has(s:String)->bool: return FileAccess.file_exists(path(s))
static func label(s:String)->String: return "Lưu nhanh" if s=="nhanh" else "Ô %s"%s
static func info(s:String)->String:
	if not has(s): return "trống"
	var f:=FileAccess.open(path(s),FileAccess.READ); if f==null: return "không đọc được"
	var h=f.get_var(); return "%s · %s"%[h.get("title","?"),h.get("when","")] if h is Dictionary else "không đọc được"
const UF:=["id","team","w","pos","yaw","tyaw","hp","st","fl","ammo","mags","supp","prone","bleed","gren","rock","dip","kills","hidef"]
const VF:=["id","team","kind","name","pos","yaw","tyaw","hp","mhp","ammo","order","dest","path","pi","bat","alt","auto","gp","hold_fire","dead","rid","xp","x0","kl","sk","so"]
static func pack(g)->Dictionary:
	var s:Sim=g.sim; var o:={time=s.time,tickets=s.tickets,pts=s.pts,lost=s.lost,stat=s.stat,skill=s.skill,inc=s.inc,bleed=s.bleed,limit=s.limit,aided=s.aided,vid=s.vid,uid=s.uid,cam=[g.rig.tf,g.rig.tsize,g.rig.tyaw]}
	o.flags=s.town.flags.map(func(f): return [f.own,f.prog]); o.u=[]; o.v=[]; o.q=[]; o.b=[]; o.w=[]; o.p=[]; o.t=[]
	for u in s.units:
		var a:={sq=u.sq.id,ride=u.ride.id if u.ride else -1,slot=[u.slot[0],u.slot[1],u.slot[2],u.slot[3].id if u.slot[3] else -1,u.slot[4]] if u.slot else null}; for k in UF: a[k]=u.get(k)
		o.u.append(a)
	for q in s.squads: o.q.append({id=q.id,team=q.team,kind=q.kind,name=q.name,dest=q.dest,order=q.order,hf=q.hold_fire,face=q.face,jobs=q.jobs.map(func(i): return i.id),guard=q.ai.get("guard",""),vt=[q.rid,q.xp,q.x0,q.kl,q.sk,q.so]})
	for v in s.vehs:
		var a:={nest=v.nest.id if v.nest else -1,home=v.home.id if v.home else -1}; for k in VF: a[k]=v.get(k)
		o.v.append(a)
	for b in s.town.blds:
		var ch:={}
		for k in b.pan: if b.pan[k][0]==9 or b.pan[k][1]<b.maxhp: ch[k]=[b.pan[k][0],b.pan[k][1]]
		o.b.append([Array(b.top),ch])
	for i in s.works.items: o.w.append([i.id,i.team,i.k,i.p,i.yaw,i.done,i.prog,i.hp])
	for i in s.town.props.size(): if s.town.props[i].hp<=0: o.p.append(i)
	for i in s.town.trees.size(): if s.town.trees[i].fall>0: o.t.append([i,s.town.trees[i].dir])
	return o
static func unpack(g,o:Dictionary)->void:
	var s:Sim=g.sim; for k in ["time","tickets","pts","lost","stat","skill","inc","bleed","limit","aided"]: s.set(k,o[k])
	var T:Town=s.town; var pw_:=s.puppet; s.puppet=true # khong sinh hau qua phu khi dung lai
	for i in o.p: var p=T.props[i]; if p.hp>0: raze(T,p)
	for q in o.t: T.fell(q[0],q[1]); T.trees[q[0]].fall=.98
	for i in o.b.size():
		var b:Building=T.blds[i]; var e=o.b[i]; if e[1].is_empty() and e[0].min()==b.fl: continue
		for k in e[1]: b.pan[k][0]=e[1][k][0]; b.pan[k][1]=e[1][k][1]
		for k in b.ns: b.top[k]=e[0][k]
		b.collapsed=b.top.max()==0; b.fix_stairs(); for f in b.fl+1: b.build(f)
		b.phys(); b.nav()
		for k in b.ns:
			if b.top[k]==0: T.rubble(b,k)
			elif b.top[k]<b.fl: T.spill(b,k)
	for q in o.w: var i:Dictionary=s.works.add(q[1],q[2],q[3],q[4],q[5],q[0]); i.prog=q[6]; i.hp=q[7]
	s.puppet=pw_; s.squads.clear(); s.units.clear(); var vm:={}; var qm:={}
	for a in o.v:
		if a.dead and a.kind in ["hmg","drone","fpv"]: continue
		var v:Vehicle=s.spawn(a.team,a.kind,a.pos,a.name); for k in VF: if k!="dead" and a.has(k): v.set(k,a[k])
		vm[a.id]=v; if a.nest>=0: v.nest=s.works.by_id(a.nest); if v.nest: v.nest.v=v
		if a.home>=0: v.home=s.works.by_id(a.home)
		if a.dead: v.dead=true; var m:=MB.variant({burn=1.0,snow_amt=0.0}); v.hull.material_override=m; v.tur.material_override=m; v.hull.position=v.pos; v.hull.rotation.y=v.yaw; v.snd.stop(); T.block(v.pos,2.4,5.4,v.yaw,1.4)
	for a in o.q:
		var q:=Squad.new(); q.id=a.id; q.team=a.team; q.seat=a.team; q.kind=a.kind; q.name=a.name; q.dest=a.dest; q.order=a.order; q.hold_fire=a.hf; q.face=a.face; s.squads.append(q); qm[a.id]=q; for i in a.jobs: var w=s.works.by_id(i); if w: q.jobs.append(w)
		if a.guard!="": q.ai.guard=a.guard
		if a.has("vt"): q.rid=a.vt[0]; q.xp=a.vt[1]; q.x0=a.vt[2]; q.kl=a.vt[3]; q.sk=a.vt[4]; q.so=a.vt[5] if a.vt.size()>5 else 0
	for a in o.u:
		var u:=Unit.new(); for k in UF: u.set(k,a[k])
		u.sq=qm[a.sq]; u.sq.m.append(u); s.units.append(u); u.play({0:"idle",1:"wounded",2:"die_back",3:"idle"}[u.st]); if u.st==Unit.DEAD: u.t=9
		if u.st!=Unit.DEAD: s._where(u)
		if a.ride>=0 and vm.has(a.ride): u.ride=vm[a.ride]; u.sq.ride=u.ride; if not u.ride.cargo.has(u.sq): u.ride.cargo.append(u.sq)
		if a.slot and u.st==Unit.ALIVE: s.take(u,a.slot[1],a.slot[0],a.slot[2],T.blds[a.slot[3]] if a.slot[3]>=0 else null,a.slot[4])
	for q in s.squads: if q.order!="hold" and q.jobs.is_empty() and q.ride==null and not q.alive().is_empty(): s.assign(q)
	s.vid=maxi(s.vid,o.vid); s.uid=o.uid
	for i in o.flags.size(): var f=T.flags[i]; f.own=o.flags[i][0]; f.prog=o.flags[i][1]; f.node.material_override=MB.variant({team_col=Sim.COL[f.own] if f.own>=0 else Color(.75,.75,.75),snow_amt=0.0})
	g.rig.tf=o.cam[0]; g.rig.focus=o.cam[0]; g.rig.tsize=o.cam[1]; g.rig.tyaw=o.cam[2]; T.nav_dirty=true
static func raze(T:Town,p:Dictionary)->void:
	p.hp=0
	if p.k=="car": p.n.material_override=MB.variant({burn=1.0}); return
	p.n.queue_free(); PhysicsServer3D.free_rid(p.b); T.bodies.erase(p.b); T.block(p.p,2.7 if p.k=="fence" else 2.4,0.0 if p.k=="fence" else 2.0,p.yaw,0.0)
static func save(g,slot:String)->bool:
	if g.war.net or g.sim.pts.size()>2 or g.state=="menu" or g.sim.over>=0: return false
	var f:=FileAccess.open(path(slot),FileAccess.WRITE); if f==null: return false
	f.store_var({title=g.war.title(),when=Time.get_datetime_string_from_system(false,true).substr(0,16)}); f.store_var({v=2,cf=g.war.cf,war=g.war.pack(),st=pack(g)}); f.close(); return true
static func read(slot:String):
	var f:=FileAccess.open(path(slot),FileAccess.READ); if f==null: return null
	f.get_var(); var d=f.get_var(); if not d is Dictionary: return null
	if d.get("v",0)==1: # ban do da ve lai: chi giu ban luu tren thi tran tuyet cu
		if d.cf.get("mode","")=="mission" or d.cf.get("map","bang")!="bang": return null
	return d
