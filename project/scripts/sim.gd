class_name Sim extends Node3D
static var COL:=[Color(.16,.36,.85),Color(.80,.14,.10)]; static var CS:=COL # COL mau phe, CS mau tung ghe
const TR:=[Color(1,.75,.35)*1.6,Color(.45,1,.5)*1.5]
const NAMES:=["Sói","Ưng","Báo","Gấu","Cáo","Hổ","Quạ","Diều","Lửng","Cú"]
const KIND:={rifle=["Bộ binh",[1,1,1,1,2,4],140],mg=["Hỏa lực",[2,2,1,1],130],at=["Chống tăng",[3,3,1],130],eng=["Công binh",[1,1,1,1],110],truck=["Xe tiếp tế",[],90],apc=["Thiết giáp",[],220],tank=["Xe tăng",[],380],sph=["Pháo tự hành",[],340],drone=["Drone trinh sát",[],70],fpv=["Drone cảm tử",[],60],hmg=["Ụ súng máy",[],0]}
const VK:={tank=[1000.0,7.5,1.15,Vector3(3.3,2.2,6.4),30,"Tăng"],apc=[480.0,10.0,1.4,Vector3(2.7,2.3,6.8),400,"BTR"],sph=[420.0,6.5,1.1,Vector3(3.2,2.4,6.2),24,"Pháo"],truck=[170.0,10.5,1.6,Vector3(2.3,2.6,6.2),0,"Xe tải"],hmg=[240.0,0.0,0.0,Vector3(.9,1.3,.9),9999,"Ụ"],drone=[30.0,13.0,3.0,Vector3(.8,.4,.8),0,"Mắt"],fpv=[18.0,20.0,3.0,Vector3(.6,.3,.6),1,"Ong"]}
var tw=null; var town:Town; var fx:FX; var ground:Ground; var rig:Rig; var units:Array[Unit]=[]; var squads:Array[Squad]=[]; var vehs:Array[Vehicle]=[]; var mm:MultiMesh; var time:=0.0; var tick:=0.0; var cur:=0; var tickets:=[250.0,250.0]; var pts:=[320.0,320.0]; var over:=-1; var msgs:=[]; var ai_t:=2.0; var wrecks:=[]; var both_ai:=false; var stat:={shots=0,hits=0,downs=0,dead=0,healed=0,heli=0}; var spc:PhysicsDirectSpaceState3D; var rq:=PhysicsRayQueryParameters3D.new(); var taken:={}; var shells:=[]; var dmgt:=0.0; var works:Works; var me:=0; var seat:=0; var tmax:=250.0; var nbars:=[]; var pings:=[]; var puppet:=false; var netq:=[]; var rec:=false; var skill:=[1.0,1.0]; var inc:=[1.0,1.0]; var bleed:=1.0; var limit:=46; var rules:={}; var ais:=[]; var lost:=[0,0]
func _ready()->void:
	mm=MultiMesh.new(); mm.transform_format=1; mm.use_colors=true; mm.use_custom_data=true; mm.mesh=SoldierMesh.mesh; mm.instance_count=260; mm.visible_instance_count=0; mm.custom_aabb=AABB(Vector3(-110,-5,-110),Vector3(220,60,220))
	var x:=MultiMeshInstance3D.new(); x.multimesh=mm; add_child(x); spc=get_world_3d().direct_space_state; rq.collision_mask=1
func net_ev(e:Array)->void: if rec: netq.append(e)
var quiet:=false
func say(s:String,p=null,c:=Color(.9,.9,.88),team:=-1)->void:
	if quiet: return
	if rec: netq.append(["m",s,p,c,team])
	if team>=10 and team-10!=seat or team>=0 and team<10 and team!=me: return # 10+n: chi noi voi ghe n
	if msgs.size()>0 and msgs[-1][1]==s and time-msgs[-1][0]<4: msgs[-1][0]=time; return # khong lap dong giong nhau
	msgs.append([time,s,p,c]); if msgs.size()>7: msgs.pop_front()
func spawn(seat_:int,kind:String,p:Vector3,name:="")->Object:
	var team:=seat_&1
	if vet and team==0 and name=="" and (kind in Doi.INF or kind in Doi.VEH): name=Doi.name(kind,squads.map(func(q): return q.name)+vehs.map(func(v): return v.name))
	if VK.has(kind):
		var c:Array=VK[kind]; var v:=Vehicle.new(); v.team=team; v.seat=seat_; v.kind=kind; v.pos=p; v.id=vid; vid+=1; v.yaw=Biome.face(seat_); v.tyaw=v.yaw; v.name=name if name!="" else "%s %d"%[c[5],v.id+1]; v.mhp=c[0]; v.hp=v.mhp; v.dest=p; v.next=randf(); v.ammo=c[4]; v.air=kind=="drone" or kind=="fpv"; v.bat=170.0 if kind=="drone" else 80.0; v.alt=19.0 if kind=="drone" else 9.0; if v.air: v.pos.y=v.alt
		_vnode(v); vehs.append(v); return v
	var q:=Squad.new(); q.team=team; q.seat=seat_; q.kind=kind; q.id=squads.size(); q.name=name if name!="" else "%s %d"%[NAMES[q.id%10],q.id+1]; q.dest=p; q.born=time; squads.append(q)
	for i in KIND[kind][1].size():
		var u:=Unit.new(); u.sq=q; u.team=team; u.w=KIND[kind][1][i]; u.id=uid; uid+=1; u.pos=town.pos(town.near_free(town.cell(p+Vector3((i%3)*1.7-1.7,0,(i/3)*1.8)))); u.yaw=Biome.face(seat_); u.tyaw=u.yaw; u.ammo=_mag(u.w); u.mags=_mags(u.w); u.play("idle"); u.next=randf()*.3; units.append(u); q.m.append(u)
	return q
var vid:=0
func _vnode(v:Vehicle)->void:
	var k:=v.kind; var mt:=MB.variant({team_col=CS[v.seat],snow_amt=.45 if not v.air else 0.0}); v.hull=MeshInstance3D.new(); v.hull.mesh=MB.msh("truck" if k=="truck" else k+"_hull"); v.hull.material_override=mt; v.tur=MeshInstance3D.new(); v.hull.add_child(v.tur); add_child(v.hull); v.hull.position=v.pos
	if k in ["tank","apc","sph","hmg"]: v.tur.mesh=MB.msh(k+"_turret"); v.tur.material_override=mt; v.tur.position={tank=Vector3(0,1.32,.15),apc=Vector3(0,1.84,.55),sph=Vector3(0,1.42,-.7),hmg=Vector3(0,.78,0)}[k]
	var z:Vector3=VK[k][3]; v.body=town.solid(v.pos+Vector3(0,z.y*.5,0),z,v.yaw,v)
	v.snd=AudioStreamPlayer.new(); v.snd.bus="SFX"; add_child(v.snd)
	if k!="hmg": var s:AudioStreamWAV=fx.snd["loop_engine"]; s.loop_mode=1; s.loop_end=int(s.get_length()*s.mix_rate); v.snd.stream=s; v.snd.volume_db=-60; v.snd.pitch_scale=.9 if k=="tank" else 1.25; v.snd.play()
func _mag(w:int)->int: return [0,30,100,1,30][w]
func _mags(w:int)->int: return [0,9,5,0,7][w]
func pop(t:int)->int:
	var n:=0
	for u in units: n+=int(u.sq.seat==t and (u.st==Unit.ALIVE or u.st==Unit.RIDE))
	for v in vehs: n+=(1 if v.air else 4)*int(v.seat==t and not v.dead and not v.auto and v.kind!="hmg")
	return n
func buy(t:int,k:String):
	var c:int=KIND[k][2]; if pts[t]<c or pop(t)>=cap(t) or c<=0: return null
	pts[t]-=c; var F:=Biome.fwd(t); var p:=Biome.gate(t)+Vector3(F.z,0,F.x)*randf_range(-3,3); var f:Vector3=works.spawn_at(t) if works and not VK.has(k) else Vector3.INF; var fwd:=f!=Vector3.INF
	if fwd: p=f
	var s=spawn(t,k,p); s.goal=null; say("%s %s đã tới"%[KIND[k][0],s.name],p,Color(.9,.9,.88),10+t); if t==seat: fx.ui("radio")
	order_move([s],p+F*3 if fwd else Biome.gate(t)+F*19); return s
# ---------- nhin & ban
func ray(a:Vector3,b:Vector3,ex:Array[RID]=[])->Dictionary: rq.from=a; rq.to=b; rq.exclude=ex; return spc.intersect_ray(rq)
var smokes:=[] # man khoi: [tam, ban kinh, luc bat dau, luc tan]. Khoi chan tam nhin cua ca hai phe
func smoked(a:Vector3,b:Vector3)->bool:
	for q in smokes:
		if time<q[2]+1.0 or time>q[3]: continue
		var c:Vector3=q[0]+Vector3(0,1.2,0); var p:=Geometry3D.get_closest_point_to_segment(c,a,b); if p.distance_squared_to(c)<q[1]*q[1]: return true
	return false
func smoke(p:Vector3,r:float,life:float)->void: smokes.append([p,r,time,time+life]); net_ev(["sk",p,r,life])
func cover_back(q)->void: # rut lui thi nem khoi che, moi doi 40 giay mot lan
	if q.smk>time or q is Vehicle and not q.kind in ["tank","apc"] or q is Squad and q.alive().is_empty(): return
	q.smk=time+40; var c:Vector3=q.center() if q is Squad else q.pos; c.y=0; var d:=threat(q.team,c); if d==Vector3.ZERO: d=Biome.fwd(q.seat)
	var sd:=Vector3(d.z,0,-d.x)
	for k in [-1,1]:
		var p:Vector3=c+d*7+sd*k*4.5; smoke(p,5.2,13.0)
		if q is Squad: fx.tracer(c+Vector3(0,1.5,0),p,Color(.75,.76,.78),true,0,18.0)
	fx.sound("crack",c,-12)
func _smokes()->void:
	if smokes.is_empty(): return
	if time>smokes[0][3]+2: smokes.pop_front(); return
	for q in smokes: if time>q[2]+.7 and time<q[3]-1.5 and randf()<(.55 if time<q[2]+3 else .32): var a:=randf()*TAU; fx.puff(q[0]+Vector3(cos(a),0,sin(a))*sqrt(randf())*q[1]*.8+Vector3(0,randf_range(.6,2.2),0),randf_range(4.5,6.5),Color(.86,.87,.88,.80),randf_range(2.6,3.8),Vector3(randf_range(-.4,.8),.25,randf_range(-.4,.4)),.4)
func reach(q)->float: # tam ban xa nhat cua mot don vi, 0 la khong ban thang
	if q is Vehicle: return {tank=78.0,apc=78.0,hmg=72.0}.get(q.kind,0.0)
	var o:=0.0; for u in q.alive(): o=maxf(o,[0,58,70,62,50][u.w])
	return o+(12.0 if q.kind=="mg" and q.sk>=3 else 0.0)
func los(a:Vector3,b:Vector3,o)->bool:
	if not smokes.is_empty() and smoked(a,b): return false
	var r:=ray(a,b); if r.is_empty(): return true
	if not o is Vehicle: return false
	var q=town.bodies.get(r.rid); return is_same(q,o) or o.nest!=null and is_same(q,o.nest)
func valid(t)->bool: return t!=null and ((t is Unit and t.st==Unit.ALIVE) or (t is Vehicle and not t.dead))
func acquire(u,rng:float,av:bool)->void:
	var best=null; var bs:=1e9; var c:=[]; var ep:Vector3=u.eye(); if tw: rng*=tw.sight(u.team)
	for e in units:
		if e.team!=u.team and e.st==Unit.ALIVE: var d:float=e.pos.distance_squared_to(u.pos); if d<rng*rng: c.append([d*(1.0 if e.seen>0 else 1.3)*(3.0 if av else 1.0)*(.5 if e==u.tgt else 1.0),e])
	for e in vehs:
		if e.team!=u.team and not e.dead and not e.air: var d:float=e.pos.distance_squared_to(u.pos); if d<rng*rng*1.4: c.append([d*((.08 if e.kind!="hmg" else .5) if av else (1.3 if e.soft() else 7.0)),e])
	if tw and tw.id==12: c=c.filter(func(q): return not tw.veiled(u,q[1]))
	c.sort_custom(func(a,b): return a[0]<b[0])
	for i in mini(7,c.size()):
		var e=c[i][1]
		if los(ep,e.chest() if e is Vehicle else e.eye(),e): e.seen=3.5; if best==null: best=e; bs=c[i][0]; if i>2: break
	if best!=u.tgt: u.react=randf_range(.25,.8)
	u.tgt=best; u.tgt_t=time
func suppress(p:Vector3,r:float,a:float,team:int)->void:
	for e in units: if e.team!=team and e.st==Unit.ALIVE and absf(e.pos.y-p.y)<2.5: var d:=Vector2(e.pos.x-p.x,e.pos.z-p.z).length(); if d<r: e.supp=minf(1.3,e.supp+a*(1-d/r*.6))
func shoot(u,from:Vector3,t,dmg:float,acc:float,big:=false)->void: # mot vien dan
	stat.shots+=1; var to:Vector3=t.chest() if t is Vehicle or not t.cov else t.eye()-Vector3(0,.1,0); var d:=from.distance_to(to); var p:=acc*float(skill[u.team])*clampf(1.25-d/75.0,.12,1)
	if t is Unit:
		if t.prone: p*=.55
		if t.dip<-.4: p*=.24 if u is Vehicle or u.dip>-.4 or d>12 else .8
		if t.bld: p*=.42
		elif t.cov>0 and town_cover(t.pos,from)>0: p*=.38
		if not t.path.is_empty() and t.pi<t.path.size(): p*=.62
	else: p*=2.5 if not t.soft() else (1.6 if t.kind=="truck" else (.55 if t.nest and t.nest.k=="nest" else .22))
	var hit:=randf()<p; var end:=to
	if not hit: var s:=d*.028+.35; end=to+Vector3(randf_range(-s,s),randf_range(-s*.6,s*.5),randf_range(-s,s)); end=from+(end-from)*1.6
	else: end=from+(to-from)*1.02
	var ex:Array[RID]=[]
	if u is Vehicle:
		ex.append(u.body); if u.nest and u.nest.body.is_valid(): ex.append(u.nest.body)
	var r:=ray(from,end,ex); var k:=0; var at:Vector3=end
	if not r.is_empty():
		at=r.position; k=2; var o=town.bodies.get(r.rid)
		if hit and not is_same(o,t) and not (t is Vehicle and t.nest!=null and is_same(o,t.nest)): hit=false
		if o is Building:
			var sm=o.smap[r.shape] if r.shape<o.smap.size() else null
			if sm: o.hit(sm[0],sm[1],sm[2],.7 if not big else 13.0)
		elif o is Dictionary and o.has("hp"): town.hurt_prop(o,3.0 if not big else 16.0,from)
	elif not hit and end.y<0: at=from+(end-from)*(from.y/(from.y-end.y)); k=1
	fx.tracer(from,at,TR[u.team],big,k)
	if hit: 
		stat.hits+=1
		if t is Vehicle: 
			if big or t.soft() or t.kind in ["apc","sph"] and randf()<.12: hurt_v(t,dmg*(.5 if t.kind=="tank" else (.6 if t.soft() else 1.0)),from,u)
			else: fx.impact(at,3)
		else: hurt(t,dmg*randf_range(.7,1.4),from,u)
	suppress(to,2.6,(.10 if not big else .2)*(1.6 if ranked(u,"mg",2) else 1.0),u.team)
func town_cover(p:Vector3,from:Vector3)->int: # 0 khong, 1 che thap, 2 tuong
	var d:=(from-p); d.y=0; d=d.normalized(); var b:=0; if town.trench(p): return 1
	for k in [.75,1.3]:
		var c:=town.cell(p+d*k); var h:=town.gh(c.x,c.y)
		if h>1.6: return 2
		if h>.5: b=1
	return b
func hurt(u:Unit,d:float,from:Vector3,by)->void:
	if u.st!=Unit.ALIVE or puppet: return
	if ranked(u,"eng",3): d*=.75
	u.hp-=d; u.supp=minf(1.3,u.supp+.4); if u.hp>0: ground.blood(u.pos,.35); if not u.prone and u.act<=0: u.pose="flinch"
	if u.hp>0: return
	drop(u); if by: by.kills+=1; if by.team!=u.team: gain(by,6,true)
	ground.blood(u.pos+Vector3(randf()-.5,0,randf()-.5)*.6,randf_range(.5,.9)); fx.puff(u.chest(),.55,Color(.42,.05,.04,.8),.45,Vector3(0,.3,0),.3)
	if d<140 and randf()<.55:
		u.st=Unit.DOWN; u.bleed=randf_range(35,75); u.play("wounded"); u.why="Bị thương, cần cứu"; stat.downs+=1
		say("%s: có người bị thương!"%u.sq.name,u.pos,Color(1,.75,.4),10+u.sq.seat)
	else: die(u,"blown" if d>140 else ("die_back" if randf()<.5 else "die_front"))
func drop(u:Unit)->void:
	free_slot(u); u.path.clear(); u.act=0; if u.carried: u.carried.help=null; u.carried=null
	if u.help is Unit and u.help.help==u: u.help.help=null
	u.help=null
func lose(t:int,n:float)->void: tickets[t]=maxf(0,tickets[t]-n)
func die(u:Unit,c:String)->void:
	u.st=Unit.DEAD; u.why="Tử trận"; stat.dead+=1; lose(u.team,1); lost[u.team]+=1; if c!="": u.play(c)
	else: u.play("die_back"); u.t=9
	if u.sq.living().is_empty(): say("Mất liên lạc với %s"%u.sq.name,u.pos,Color(1,.4,.3),10+u.sq.seat)
func hurt_v(v:Vehicle,d:float,_from:Vector3,by)->void:
	if v.dead or puppet: return
	if tw: d=tw.vhit(v,d,_from,by)
	if v.sk>=3: d*=.8
	if by and v.hp>0 and v.hp<=d and by.team!=v.team: gain(by,{tank=30.0,apc=22.0,sph=22.0,hmg=12.0,truck=10.0}.get(v.kind,5.0),true)
	v.hp-=d; fx.flash(v.pos+Vector3(0,1.5,0),1.6,Color(2.2,1.1,.3),.12)
	if d>60: fx.spark(v.pos+Vector3(0,1.6,0),26,10); fx.puff(v.pos+Vector3(0,2,0),3,Color(.2,.19,.18,.8),2.5,Vector3(0,1.6,0))
	if v.hp>0 and v.hp<v.mhp*.4 and fmod(v.hp,7)<3: fx.puff(v.pos+Vector3(0,2,0),2.5,Color(.2,.19,.18,.7),4,Vector3(0,1.6,0))
func kill_v(v:Vehicle)->void:
	v.dead=true; lose(v.team,{tank=8,sph=6,apc=5,truck=2,hmg=1,drone=0,fpv=0}[v.kind]); net_ev(["vk",v.id]); var fo:bool=fx.on; fx.on=false; _boom(v); fx.on=fo
func _boom(v:Vehicle)->void:
	if not puppet: eject(v,true)
	if v.soft() and v.kind!="truck":
		fx.explosion(v.pos,3.6 if v.air else 5.0,not v.air); fx.sound("grenade",v.pos); fx.debris(v.pos,Vector3.ZERO,14,Color(.2,.2,.19),.2); v.snd.stop(); v.hull.queue_free(); PhysicsServer3D.free_rid(v.body); town.bodies.erase(v.body)
		if v.nest and not v.nest.gone and not puppet: v.nest.v=null; works.destroy(v.nest)
		if v.team==me: say("Mất %s"%v.name,v.pos,Color(1,.6,.4),10+v.seat)
		return
	fx.explosion(v.pos,13 if v.kind!="truck" else 9); fx.sound("boom0",v.pos,4); ground.crater(v.pos,2.6,.6); ground.scorch(v.pos,5); var m:=MB.variant({burn=1.0,snow_amt=0.0}); v.hull.material_override=m; v.tur.material_override=m; v.snd.stop(); fx.fires.append([v.pos+Vector3(0,1.6,0),0.0,.24,4.2])
	for i in 5: get_tree().create_timer(.5+i*randf_range(.5,.9),false).timeout.connect(func(): fx.ball(v.pos+Vector3(randf_range(-1,1),2.2,randf_range(-1,1)),randf_range(2.2,3.6),1.6,0,randf_range(-1,1)); fx.spark(v.pos+Vector3(0,2,0),12,7); fx.sound("grenade",v.pos,-6)); splash(v.pos+Vector3(0,.6,0),5,90,null)
	fx.ember(v.pos+Vector3(0,1.5,0),26)
	if v.kind in ["tank","sph","apc"]: fx.jet(v.pos+Vector3(0,1.5,0),1.7 if v.kind!="apc" else .9,1.0 if v.kind!="apc" else .7)
	if v.kind=="tank": 
		var tw:=create_tween(); var p0:=v.tur.position; var r0:=v.tur.rotation; tw.tween_method(func(k:float): v.tur.position=p0+Vector3(1.9*k,7*k*(1-k)-.35*k,-1.2*k); v.tur.rotation=r0+Vector3(.9*sin(k*PI)+.16*k,k*2.2,.35*k),0.0,1.0,1.25)
	town.block(v.pos,2.4,5.4,v.yaw,1.4); town.nav_dirty=true; say("Mất %s!"%v.name,v.pos,Color(1,.4,.3),10+v.seat); say("Đã diệt %s địch"%v.name,v.pos,Color(.6,.9,.6),1-v.team)
func splash(p:Vector3,r:float,dmg:float,by)->void:
	if puppet: return
	for u in units:
		if u.st==Unit.DEAD or u.st==Unit.RIDE: continue
		var d:=u.pos.distance_to(p); if d>r*1.9: continue
		if u.st==Unit.ALIVE: u.supp=minf(1.4,u.supp+1.1*(1-d/(r*1.9)))
		if d<r and (d<1.6 or los(p+Vector3(0,.6,0),u.chest(),u)):
			var k:=dmg*(1.15-d/r)*(.6 if u.prone else 1.0)*(.3 if u.dip<-.4 and not town.trench(p) else 1.0)
			if u.st==Unit.DOWN: u.bleed-=k*.5
			else:
				hurt(u,k,p,by); if u.st==Unit.ALIVE and k>35 and u.act<=0: u.act=1.6; u.acta="dazed"
	for v in vehs: if not v.dead and v.pos.distance_to(p)<r*.8: hurt_v(v,dmg*(.10 if not v.soft() else .7),p,by)
var mild:=false # danh voi may: phao dich yeu hon, ban tung loat 3 qua roi nghi (loai dan "phao")
func explode(p:Vector3,kind:String,by)->void:
	var c:Array={shell=[11.0,4.8,190.0,155.0,"boom0",2.6],ac=[3.6,2.0,42.0,34.0,"grenade",.8],rpg=[7.0,3.2,120.0,115.0,"boom1",1.7],gren=[5.0,3.4,105.0,30.0,"grenade",1.2],arty=[12.5,6.4,200.0,185.0,"boom0",3.0],phao=[10.5,3.8,95.0,95.0,"boom0",2.2],mine=[8.0,2.4,70.0,60.0,"boom1",1.7],fpv=[6.0,3.0,110.0,95.0,"boom1",1.3]}[kind]
	fx.explosion(p,c[0]); fx.sound(c[4],p,2 if kind=="shell" else -1); if p.y<1.8: ground.crater(p,c[5]); ground.scorch(p,c[5]*1.4)
	net_ev(["x",p,kind]); splash(p,c[1],c[2],by); town.blast(p,c[1]*.75,c[3])
	if kind in ["arty","mine","phao"]: for v in vehs: if not v.dead and not v.air and v.pos.distance_to(p)<3.4: hurt_v(v,{arty=330,mine=520,phao=130}[kind]*randf_range(.8,1.2),p,by)
func fire_shell(by,from:Vector3,to:Vector3,kind:String,sp:float,ex:Array[RID],t)->void:
	var d:=to-from; var r:=ray(from,from+d*1.25,ex); var at:=from+d*1.25; var o=null
	if not r.is_empty(): at=r.position; o=town.bodies.get(r.rid)
	elif at.y<0: at=from+(at-from)*(from.y/(from.y-at.y))
	fx.tracer(from,at,Color(1,.7,.35)*2.2,true,0,sp); shells.append([time+from.distance_to(at)/sp,at-d.normalized()*.25,kind,by,o])
	if kind=="rpg":
		var bk:=-(at-from).normalized()
		for i in 6: fx.puff(from+bk*(.6+i*.55),1.2+i*.22,Color(.9,.9,.92,.7),1.6,bk*(4-i*.3))
		fx.muzzle(from+bk*.6,bk,1.7,false)
	if t: suppress(at,6,.5,by.team)
# ---------- cho nap
func free_slot(u:Unit)->void: if u.slot: taken.erase(u.slot[1]); u.slot=null
func take(u:Unit,k:Vector3i,p:Vector3,dir:Vector3,b=null,f:=0)->void: free_slot(u); u.slot=[p,k,dir,b,f]; taken[k]=u
func windows(b:Building,f:int,face:Vector3)->Array:
	var a:=[]
	for s in 4:
		for i in b.cnt(s):
			if f<b.top[b.sec(s,i)] and b.pan[b.key(f,s,i)][0] in [1,3,9]: 
				for o in ([1.5] if not b.gable else [1.2,1.9]): var p:=b.pt(s,i*3+o,f*b.H,.85); a.append([b.out(s).dot(face)*-14.0,p,b.out(s)])
	return a
func cover_spots(c:Vector3,r:float,face:Vector3)->Array:
	var a:=[]; var o:=town.cell(c); var n:=int(r/.6)
	for y in range(-n,n+1,1): for x in range(-n,n+1,1):
		if (x+y)&1 and not (n<13 and town.trench(town.pos(Vector2i(clampi(o.x+x,1,318),clampi(o.y+y,1,318))))): continue
		var q:=Vector2i(o.x+x,o.y+y); if q.x<1 or q.y<1 or q.x>318 or q.y>318 or town.gh(q.x,q.y)>0: continue
		var p:=town.pos(q); var d:=Vector2(p.x-c.x,p.z-c.z).length(); if d>r: continue
		var k:=town_cover(p,p+face*20); var s:=d*1.1
		if town.fl2[q.y*320+q.x]&1: s-=17
		elif k==1: s-=9
		elif k==2: # goc tuong: ho mot ben
			var sd:=face.cross(Vector3.UP); var e:=mini(town_cover(p+sd*.9,p+sd*.9+face*20),town_cover(p-sd*.9,p-sd*.9+face*20)); s-=7.0 if e==0 else -2.0
		a.append([s,p,face,Vector3i(q.x,0,q.y)])
	a.sort_custom(func(m,n2): return m[0]<n2[0]); return a
func threat(team:int,p:Vector3)->Vector3:
	var b:=1e9; var d:=Biome.fwd(team)
	for e in units: if e.team!=team and e.st==Unit.ALIVE and e.seen>0: var x:=e.pos.distance_squared_to(p); if x<b and x>4: b=x; d=(e.pos-p)*Vector3(1,0,1)
	return d.normalized()
var nguoi:=OS.get_environment("NGUOI") # do do kho: may phe ta ra lenh nhu nguoi choi, "cu" chuot phai chi chay, "moi" vua di vua ban
func order_move(sel:Array,p:Vector3,attack:=false,floor_:=-1,face:=Vector3.ZERO)->void:
	var n:=0
	for s in sel:
		var off:=Vector3((n%3)*5-5 if n else 0,0,(n/3)*5)*(1 if sel.size()>1 else 0); n+=1
		if s is Vehicle and s.kind=="hmg": continue
		if s is Vehicle and s.air: s.path=PackedVector3Array([(p+off)*Vector3(1,0,1)+Vector3(0,s.alt,0)]); s.pi=0; s.dest=p; s.dive=null; s.order="move"; continue
		if s is Squad: s.jobs.clear(); if s.ride: s.ride=null; for u in s.m: if u.st==Unit.RIDE: _off(u)
		if s is Vehicle: s.path=town.vpath(s.pos,p+off*1.3); s.pi=0; s.order="attack" if attack else "move"; s.gp=null; s.dest=p; continue
		s.order="attack" if attack else "move"; s.atk=null
		if nguoi!="" and s.team==0: s.order="attack" if nguoi=="moi" else "move"; s.mem=nguoi=="moi"
		s.dest=p+off; var fd:=face if face!=Vector3.ZERO else threat(s.team,p); s.face=fd; assign(s,floor_)
func assign(s:Squad,floor_:=-1)->void:
	var b:=town.bld_at(s.dest); var al:=s.alive(); var c:Array; var f:=0; for u in al: u.job=null
	if b:
		f=clampi(floor_,0,maxi(0,b.top.max()-1)) if floor_>=0 else 0; c=windows(b,f,s.face); for q in c: q[0]+=q[1].distance_to(Vector3(s.dest.x,f*b.H,s.dest.z))*.8
		c.sort_custom(func(m,n): return m[0]<n[0])
	else: c=cover_spots(s.dest,7.0,s.face)
	for u in al: free_slot(u)
	var used:Array[Vector3]=[]; var i:=0; var gap:=1.7 if b==null else .6
	for u in al:
		while i<c.size():
			var q=c[i]; i+=1; var k:Vector3i=q[3] if q.size()>3 else Vector3i(int(q[1].x*2),int(q[1].y*2)+1000,int(q[1].z*2)); if taken.has(k): continue
			var ok:=true
			for z in used: if z.distance_squared_to(q[1])<gap*gap: ok=false; break
			if ok: take(u,k,q[1],q[2],b,f); used.append(q[1]); break
		go(u,u.slot[0] if u.slot else s.dest,b if u.slot else null,f if u.slot else 0); u.why="Theo lệnh"
func go(u:Unit,p:Vector3,b=null,f:=0)->void: # ghep duong di co cau thang
	u.pi=0; u.path=PackedVector3Array(); u.prone=false; var a:=u.pos
	if u.bld and u.fl>0:
		if b==u.bld and f==u.fl: _cor(u,a,p,f*b.H); return
		var g:Building=u.bld; _cor(u,a,g.stairs+Vector3(0,u.fl*g.H,0),u.fl*g.H); u.path.append(g.stairs); a=g.stairs
	if b and f>0: u.path.append_array(town.path(a,b.stairs)); u.path.append(b.stairs); u.path.append(b.stairs+Vector3(0,f*b.H,0)); _cor(u,b.stairs+Vector3(0,f*b.H,0),p,f*b.H)
	else: u.path.append_array(town.path(a,p)); if b: u.path.append(p)
func _cor(u:Unit,a:Vector3,p:Vector3,y:float)->void:
	var z:float=u.slot[3].corr(a) if u.slot and u.slot[3] else (u.bld.corr(a) if u.bld else a.z)
	if absf(a.x-p.x)>2: u.path.append(Vector3(a.x,y,z)); u.path.append(Vector3(p.x,y,z))
	u.path.append(p)
# ---------- linh suy nghi
func think(u:Unit)->void:
	u.next=time+randf_range(.24,.34); u.supp=maxf(0,u.supp-(.055 if not ranked(u,"rifle",2) else .10))
	if u.act>0: return
	var moving:=u.pi<u.path.size(); var W:=u.w; var rng:float=[0,58,70,62,50][W]; if ranked(u,"mg",3): rng+=12
	if not valid(u.tgt) or time-u.tgt_t>.7: acquire(u,rng+8,W==3 and u.rock>0)
	u.cov=1 if u.slot and not moving else 0
	if u.carried or u.help: _aid(u); return
	if u.sq.ride: _board(u); return
	if u.sq.jobs.size()>0 and not moving and u.supp<.5 and _job(u): return
	if W==4 or (u.supp<.3 and randf()<.2):
		var bw=null; var bd:float=30.0 if W==4 else 9.0
		for o in units: if o.team==u.team and o.st==Unit.DOWN and o.help==null and absf(o.pos.y-u.pos.y)<1: var d:=o.pos.distance_to(u.pos); if d<bd: bd=d; bw=o
		if bw and (not moving or W==4) and u.sq.order!="retreat": u.help=bw; bw.help=u; u.why="Cứu đồng đội bị thương"; go(u,bw.pos,bw.bld,bw.fl); return
	if moving:
		if u.supp>.95 and u.sq.order!="retreat" and not u.bld and randf()<.35: u.prone=true; u.why="Bị ghìm, nằm xuống bò"
		elif u.supp<.5: u.prone=false
		if u.sq.order=="attack" and valid(u.tgt) and u.supp<.9 and u.tgt.seen>0 and u.pos.distance_to(u.tgt.pos)<rng*.8 and not u.bld and dung_ban(u): _engage(u,rng); u.why="Dừng bắn khi tiến công"; if u.stuck<time: u.stuck=time+(randf_range(3.5,7) if not u.sq.mem else randf_range(3.6,4.8)); if u.stuck-time<(1.2 if not u.sq.mem else 2.0): u.burst=0; u.react=1.3 if not u.sq.mem else 1.9
		return
	if u.sq.order!="hold" and u.sq.alive().all(func(x): return x.pi>=x.path.size()): u.sq.order="hold"
	var exposed:=valid(u.tgt) and u.bld==null and town_cover(u.pos,u.tgt.pos)==0
	if (u.supp>.45 or exposed) and time-u.last_cov>5 and u.bld==null:
		u.last_cov=time; var fd:Vector3=((u.tgt.pos-u.pos)*Vector3(1,0,1)).normalized() if valid(u.tgt) else u.sq.face; var c:=cover_spots(u.pos,8,fd if fd!=Vector3.ZERO else Vector3.FORWARD)
		for q in c.slice(0,14): if q[0]<0 and not taken.has(q[3]) and q[1].distance_to(u.pos)>.8: take(u,q[3],q[1],q[2]); go(u,q[1]); u.why="Tự tìm chỗ nấp"; return
		if exposed: u.prone=true; u.why="Không có chỗ nấp, nằm bắn"
	if u.supp>.92: u.why="Bị áp chế"; u.burst=0; return
	if not u.sq.hold_fire: _engage(u,rng)
	if not valid(u.tgt) and u.rel<=0: u.why="Cảnh giới"; if u.slot: u.tyaw=atan2(u.slot[2].x,u.slot[2].z)
func dung_ban(u:Unit)->bool: # lenh chuot phai: khong dung lai khi dang nin sung, sap toi noi, hoac dich o sau lung (dang lui)
	if not u.sq.mem: return true
	if u.sq.hold_fire: return false
	var a:Vector3=(u.sq.dest-u.pos)*Vector3(1,0,1); return a.length()>9 and a.normalized().dot(((u.tgt.pos-u.pos)*Vector3(1,0,1)).normalized())>-.2
func _engage(u:Unit,rng:float)->void:
	if u.rel>0 or u.react>0 or u.burst>0 or u.cd>0: return
	if u.sq.atk and valid(u.sq.atk) and los(u.eye(),u.sq.atk.chest(),u.sq.atk): u.tgt=u.sq.atk
	var t=u.tgt; if not valid(t): return
	if u.ammo<=0 and u.mags<=0 and u.w!=3: u.why="Hết đạn, cần tiếp tế"; return
	var d:float=u.pos.distance_to(t.pos); if d>rng: return
	var dr:Vector3=t.pos-u.pos; u.tyaw=atan2(dr.x,dr.z)
	if u.w!=3 and d<(24 if not ranked(u,"rifle",1) else 34) and d>7 and u.gren>0 and t is Unit and (t.cov or t.bld) and absf(t.pos.y-u.pos.y)<4 and randf()<.10: u.gren-=1; u.act=1.1; u.acta="throw"; u.pend=[time+.55,t.pos]; u.why="Ném lựu đạn"; return
	if u.w==3:
		if u.rock<=0: u.why="Hết tên lửa, cần tiếp tế"; return
		if t is Vehicle or t.bld or randf()<.06:
			u.rock-=1; u.why="Bắn RPG"; var a:=u.eye(); var s:=d*(.02 if not ranked(u,"at",2) else .009); var to:Vector3=t.chest()+Vector3(randf_range(-s,s),randf_range(-s*.5,s*.5),randf_range(-s,s)); fire_shell(u,a,to,"rpg",75,[],t); fx.sound("rpg",a); fx.flash(a,1.4,Color(1,.7,.35)); u.cd=.6; u.rel=5.5 if not ranked(u,"at",1) else 4.0; u.play("fire",true); return
		return
	if t is Vehicle and not t.soft() and (u.w!=2 or t.kind=="tank"): return
	if los(u.eye(),t.eye() if t is Unit else t.chest(),t): u.burst=randi_range(5,9) if u.w==2 else randi_range(1,4); u.why="Bắn %s"%("xe địch" if t is Vehicle else "địch cách %d m"%int(d)); t.seen=3.5
	else: u.tgt=null
func _aid(u:Unit)->void:
	if u.pi<u.path.size(): return
	if u.carried:
		var o:Unit=u.carried; u.carried=null; u.help=o; o.help=u; u.act=5.0 if u.w==4 else 8.0; u.acta="heal"; u.why="Đang băng bó"; o.play("wounded"); return
	var o:Unit=u.help
	if o==null or o.st!=Unit.DOWN: u.help=null; return
	if u.acta=="heal" and u.act<=0 and u.pos.distance_to(o.pos)<2: revive(o); gain(u,4); u.help=null; u.acta=""; if u.sq: assign_one(u); assign_one(o); return
	if u.pos.distance_to(o.pos)>2.2: u.help=null; o.help=null; return
	var fd:=threat(u.team,o.pos)
	if o.bld==null and town_cover(o.pos,o.pos+fd*20)==0:
		var c:=cover_spots(o.pos,10,fd)
		if c.size() and c[0][0]<-1: u.carried=o; go(u,c[0][1]); u.why="Kéo thương binh vào chỗ nấp"; o.play("dragged"); return
	u.act=5.0 if u.w==4 else 8.0; u.acta="heal"; u.why="Đang băng bó"
func revive(o:Unit)->void: o.st=Unit.ALIVE; o.hp=55; o.play("get_up"); o.act=.9; o.acta="get_up"; o.help=null; stat.healed+=1
func assign_one(u:Unit)->void:
	if u.slot: go(u,u.slot[0],u.slot[3],u.slot[4]); return
	for q in cover_spots(u.sq.dest,8,threat(u.team,u.sq.dest)): if not taken.has(q[3]): take(u,q[3],q[1],q[2]); go(u,q[1]); return
func crushed(b:Building,r:=Rect2(),f:=0)->void:
	if puppet: return
	if r.size==Vector2.ZERO: r=b.rect()
	for u in units: if u.slot and u.slot[3]==b and u.slot[4]>=f and r.has_point(Vector2(u.slot[0].x,u.slot[0].z)): free_slot(u); u.path.clear(); u.pi=0
	for u in units: if u.bld==b and u.st!=Unit.DEAD and r.grow(.4).has_point(Vector2(u.pos.x,u.pos.z)):
		if u.fl<f: u.supp=1.3; u.act=1.6; u.acta="dazed"; continue
		drop(u); u.bld=null; u.fl=0; u.pos.y=0; if randf()<.75 or u.st==Unit.DOWN: u.hp=0; die(u,"die_front")
		else: u.hp=30; u.act=2; u.acta="dazed"
func upd(u:Unit,d:float)->void:
	if u.st==Unit.DEAD: u.anim(d); return
	if u.st==Unit.RIDE: u.pos=u.ride.pos; u.yaw=u.ride.yaw; return
	u.dip=move_toward(u.dip,(-.95 if u.st!=Unit.ALIVE or not u.prone else -1.1) if u.bld==null and town.trench(u.pos) else 0.0,d*3.4)
	u.seen-=d
	if u.st==Unit.DOWN:
		if u.help==null or u.help.acta!="heal": u.bleed-=d
		u.anim(d); if u.bleed<=0: drop(u); die(u,"")
		return
	if time>u.next: var _z:=Do.b(); think(u); Do.e("nghi",_z)
	u.react-=d; u.cd-=d; u.flash-=d
	if u.pend and time>=u.pend[0]:
		var q:Vector3=u.pend[1]+Vector3(randf_range(-1.4,1.4),0,randf_range(-1.4,1.4)); shells.append([time+1.5,q+Vector3(0,.15,0),"gren",u,null]); fx.tracer(u.eye(),q,Color(.12,.12,.1),true,0,u.pos.distance_to(q)/1.3); u.pend=null
	if u.act>0:
		u.act-=d; if u.clip!=u.acta: u.play(u.acta)
		if u.acta=="heal" and u.help: var h:Vector3=u.help.pos-u.pos; u.tyaw=atan2(h.x,h.z)
		if u.act<=0 and u.acta!="heal": u.acta=""
		u.turn(d,6.5); u.anim(d); return
	if u.rel>0:
		u.rel-=d; if u.rel<=0: u.ammo=_mag(u.w) if u.mags>0 or u.w==3 else 0; u.mags=maxi(0,u.mags-1)
	if u.burst>0 and u.cd<=0:
		if not valid(u.tgt): u.burst=0
		else:
			u.burst-=1; u.ammo-=1; u.cd=.10 if u.w!=2 else .085; var f:=Vector3(sin(u.yaw),0,cos(u.yaw)); var a:=u.eye()+f*.75+Vector3(0,-.12,0)
			shoot(u,a,u.tgt,34 if u.w!=2 else 30,(.30 if u.w!=2 else .19)*(1.25 if ranked(u,"rifle",3) else 1.0)*(1-.6*minf(1,u.supp))); fx.muzzle(a,f,1.25 if u.w!=2 else 1.6,u.burst%3==0); fx.brass(a-f*.45,Vector3(-f.z,0,f.x)); fx.sound(("mg%d"%(randi()%2)) if u.w==2 else "rifle%d"%(randi()%3),a,-9); u.flash=.12
			if u.ammo<=0: u.burst=0; u.rel=2.2 if u.w!=2 else (4.5 if not ranked(u,"mg",1) else 3.0); u.why="Thay đạn"
			elif u.burst<=0: u.cd=randf_range(.5,1.5) if u.w!=2 else randf_range(.5,1.0)
	var fire:=u.flash>0 or u.burst>0; var halted:bool=u.pi<u.path.size() and u.sq.order=="attack" and u.stuck-time>(1.2 if not u.sq.mem else 2.0) and valid(u.tgt) and dung_ban(u) and not u.carried and u.help==null
	if u.pi>=u.path.size() or halted: u.vel=move_toward(u.vel,0,d*16)
	if u.prone!=u.wasp: u.wasp=u.prone; u.pose="go_prone" if u.prone else ""
	if u.pi<u.path.size() and not halted:
		var g:=u.path[u.pi]; var v:=g-u.pos; var stair:=absf(v.y)>.3; var L:=v.length(); var sp:=5.2*(1-.15*minf(1,u.supp))
		if u.carried: sp=1.5
		elif u.prone: sp=.9
		elif stair: sp=2.0
		elif u.bld: sp=3.0
		if not u.bld and town.wired(u.pos): sp*=.22
		var last:=u.pi>=u.path.size()-1; u.vel=move_toward(u.vel,sp if not last or u.carried else minf(sp,1.4+L*2.6),d*(13.0 if u.vel>sp else 9.5)); sp=u.vel
		if L<=sp*d+.02:
			u.pos=g; u.pi+=1; _where(u)
			if u.pi>=u.path.size(): _arrive(u)
		else:
			var dv:=v/L*sp*d; u.pos+=dv; u.step+=sp*d; if not stair: u.tyaw=atan2(v.x,v.z)+(PI if u.carried else 0.0)
			if u.step>.62: u.step=0; _where(u); if not u.bld: var sd:=Vector3(cos(u.yaw),0,-sin(u.yaw))*(.13 if randi()%2 else -.13); ground.track(u.pos+sd,u.yaw,.17 if not u.prone else .55,.34 if not u.prone else .7,.10,.03)
		if u.carried: u.carried.pos=u.pos+Vector3(sin(u.yaw),0,cos(u.yaw))*1.0; u.carried.yaw=u.yaw+PI
		u.play("drag" if u.carried else ("crawl" if u.prone else ("run" if sp>3.3 or u.clip=="run" and sp>2.4 and not stair and not u.bld else "crouch_walk")))
	elif u.pose!="":
		u.play(u.pose); if u.ended(): u.pose=""
	elif u.rel>0 and u.w!=3 or u.rel>1.5: u.play("reload")
	elif u.supp>.92: u.play("cower" if not u.prone else "prone")
	elif u.prone: u.play("prone_fire" if fire else "prone")
	elif u.bld or u.dip<-.5 or (u.slot and u.cov and town_cover(u.pos,u.pos+Vector3(sin(u.tyaw),0,cos(u.tyaw))*9)==2): u.play("fire" if fire else "aim")
	elif valid(u.tgt) or u.supp>.1: u.play("crouch_fire" if fire else "crouch_aim")
	else: u.play("crouch" if u.slot else "idle")
	u.turn(d,8.0); u.anim(d,clampf(u.vel/float(SoldierMesh.clips[u.clip].v),.35,1.5) if float(SoldierMesh.clips[u.clip].v)>0 else 1.0)
func _where(u:Unit)->void:
	u.bld=town.bld_at(u.pos); u.fl=int((u.pos.y+.5)/2.8) if u.bld else 0; if u.bld==null: u.pos.y=0
func _arrive(u:Unit)->void: u.path.clear(); u.pi=0; if u.slot: u.tyaw=atan2(u.slot[2].x,u.slot[2].z); u.next=time
# ---------- xe
func vthink(v:Vehicle)->void:
	v.next=time+.35
	if v.kind=="truck" or v.kind=="sph": return
	if v.kind=="hmg": v.crewed=units.any(func(u): return u.team==v.team and u.st==Unit.ALIVE and u.pos.distance_squared_to(v.pos)<49); v.why="Có lính giữ" if v.crewed else "Trống, cần lính tới gần"
	if not valid(v.tgt) or time-v.tgt_t>.8: acquire(v,78 if v.kind!="hmg" else 72,v.kind=="tank")
	if v.pi>=v.path.size() and v.order!="hold": v.order="hold"
func muzzle(v:Vehicle)->Vector3: return v.tur.global_transform*({tank=Vector3(0,.34,4.9),sph=Vector3(0,2.2,5.1),hmg=Vector3(0,.14,1.8)}.get(v.kind,Vector3(0,.24,2.6)))
func _vpose(v:Vehicle,f:Vector3)->void:
	v.hull.position=v.pos-f*v.rec*.35; v.hull.rotation=Vector3(v.pitch-v.rec*.05,v.yaw,sin(time*21+v.id)*.0025*(1+v.sp*.4)); v.tur.rotation.y=v.tyaw-v.yaw
	PhysicsServer3D.body_set_state(v.body,PhysicsServer3D.BODY_STATE_TRANSFORM,Transform3D(Basis(Vector3.UP,v.yaw),v.pos+Vector3(0,VK[v.kind][3].y*.5,0)))
	if v.kind=="hmg": return
	var db:=-13.0-Vector2(v.pos.x-rig.focus.x,v.pos.z-rig.focus.z).length()*.35-maxf(0,rig.size-26)*.1+v.sp*.5; v.snd.volume_db=clampf(db,-60,-6); v.snd.pitch_scale=(.8 if v.kind in ["tank","sph"] else 1.1)+v.sp*.05
func upv(v:Vehicle,d:float)->void:
	if v.dead: return
	if v.hp<=0: kill_v(v); return
	if v.air: _air(v,d); return
	v.seen-=d; v.cd-=d; v.mcd-=d; v.wait-=d
	if time>v.next: vthink(v)
	var mv:=0.0; var top:float=VK[v.kind][1]*(1.2 if v.kind=="apc" and v.sk>=1 else 1.0)
	if v.pi<v.path.size():
		var g:=v.path[v.pi]; var a:=g-v.pos; a.y=0; var L:=a.length(); var ty:=atan2(a.x,a.z); var df:=absf(angle_difference(v.yaw,ty)); v.yaw=rotate_toward(v.yaw,ty,d*float(VK[v.kind][2])*(1.0 if df<1 else 1.4)); mv=top*clampf(1.15-df*1.5,0.0,1.0)*(1.0 if v.pi<v.path.size()-1 else clampf(L/5,.25,1)); if L<1.7: v.pi+=1
		var stop:=v.order=="attack" and valid(v.tgt) and v.tgt is Vehicle and v.pos.distance_to(v.tgt.pos)<60
		for o in vehs: if o!=v and not o.air and o.kind!="hmg" and (o.pos-v.pos).dot(Vector3(sin(v.yaw),0,cos(v.yaw)))>0 and o.pos.distance_to(v.pos)<7.5 and (o.dead or o.id<v.id or o.team!=v.team): stop=not o.dead or stop
		for u in units: if u.team==v.team and u.st!=Unit.DEAD and v.wait<0: var q:Vector3=u.pos-v.pos; if q.length()<5.5 and q.normalized().dot(Vector3(sin(v.yaw),0,cos(v.yaw)))>.8 and u.st==Unit.ALIVE: 
			if u.pi>=u.path.size() and u.act<=0 and not u.bld: var sd:=Vector3(cos(v.yaw),0,-sin(v.yaw)); go(u,u.pos+sd*signf(q.dot(sd)+.01)*4); u.why="Tránh xe"
		if stop: mv=0
	for o in vehs: # day xe ra khoi nhau
		if o==v or o.air or v.kind=="hmg" or o.dead and o.soft(): continue
		var q:Vector3=v.pos-o.pos; q.y=0; var L2:=q.length()
		if L2<(5.0 if o.kind!="hmg" else 1.0): v.pos+=(q/L2 if L2>.1 else Vector3.RIGHT)*d*(4.0 if o.dead else 2.5)
	var ps:=v.sp; v.sp=move_toward(v.sp,mv,d*5); v.pitch=lerpf(v.pitch,clampf((ps-v.sp)*1.2/maxf(d,.001)*.006,-.05,.05),d*6); var f:=Vector3(sin(v.yaw),0,cos(v.yaw)); v.pos+=f*v.sp*d
	if v.sp>.1:
		v.trk+=v.sp*d
		if v.trk>.5:
			v.trk=0; works.crush(v.pos+f*2.4,v.team); if town.nav_dirty and v.hp<=0: return
			var sd:=Vector3(f.z,0,-f.x)*(1.42 if v.kind in ["tank","sph"] else 1.22)
			for s in [-1,1]: ground.track(v.pos+sd*s-f*2,v.yaw,.6 if v.kind in ["tank","sph"] else .36,.62,.16,.13)
			if randf()<.35: fx.puff(v.pos-f*3.4+Vector3(0,.4,0),1.7,Color(.93,.93,.96,.4),1.1)
			if randf()<.25: fx.puff(v.pos-f*3.3+Vector3(0,1.5,0),1.1,Color(.25,.24,.23,.5),1.4,Vector3(0,1,0))
			for s in [-1.2,0,1.2]:
				var c:=town.cell(v.pos+f*3.4+Vector3(f.z,0,-f.x)*s); var h:=town.gh(c.x,c.y); if h==1.0: for p in town.props: if p.k=="fence" and p.hp>0 and p.p.distance_to(v.pos+f*3.2)<3: town.hurt_prop(p,99,v.pos)
			for u in units: if u.team!=v.team and u.st!=Unit.DEAD and u.pos.y<1 and u.pos.distance_to(v.pos+f*2)<1.6 and not u.bld: u.hp=0; drop(u); die(u,"blown"); ground.blood(u.pos,1.1)
	# thap phao
	var aim=null; var g2=v.gp
	if g2: aim=g2
	elif valid(v.tgt) and not v.hold_fire: aim=v.tgt.chest()
	var ty2:=v.yaw; if aim: ty2=atan2(aim.x-v.pos.x,aim.z-v.pos.z)
	if v.kind=="sph": _arty(v,d); return
	if v.kind=="truck" or v.kind=="hmg" and not v.crewed: aim=null
	v.tyaw=rotate_toward(v.tyaw,ty2,d*(.95 if v.kind=="tank" else 2.2)); v.rec=move_toward(v.rec,0,d*1.4)
	_vpose(v,f)
	if aim==null or absf(angle_difference(v.tyaw,ty2))>.05: return
	var ex:Array[RID]=[v.body]; var m:=muzzle(v)
	if v.kind=="tank":
		if v.cd<=0 and v.ammo>0 and (g2 or v.tgt is Vehicle or v.tgt.bld or randf()<.02) and (g2 or los(v.eye(),aim,v.tgt) or v.tgt is Unit):
			var s:=m.distance_to(aim)*(.010 if v.sk<2 else .005); fire_shell(v,m,aim+Vector3(randf_range(-s,s),randf_range(-s,s)*.5,randf_range(-s,s)),"shell",190,ex,true); v.cd=6.5 if v.sk<1 else 5.3; v.ammo-=1; v.rec=1; v.why="Nã pháo"; fx.sound("cannon",m,5); var md:=(m-v.pos).normalized(); fx.muzzle(m,md,5.2,false); for sd in [-1,1]: fx.muzzle(m,(md*.45+Vector3(md.z,0,-md.x)*sd).normalized(),2.8,false)
			if v.gp and randf()<.0: v.gp=null
	elif v.kind=="hmg":
		if v.cd<=0 and not g2 and valid(v.tgt):
			var ex2:Array[RID]=[v.body]; if v.nest and v.nest.body.is_valid(): ex2.append(v.nest.body)
			if not ray(v.pos+Vector3(0,1.2,0),aim,ex2).is_empty() and not los(v.eye(),v.tgt.eye(),v.tgt): v.cd=.6; v.tgt=null; return
			v.mb-=1; v.cd=.11 if v.mb>0 else 1.2; if v.mb<=0: v.mb=10
			shoot(v,m,v.tgt,40,.21,false); fx.sound("mg0",m,-5); fx.muzzle(m,(aim-m).normalized(),1.7,v.mb%2==0); v.why="Đang bắn"
	elif v.cd<=0 and v.ammo>0 and (g2 or los(v.eye(),aim if v.tgt is Vehicle else v.tgt.eye(),v.tgt)):
		v.mb-=1; v.ammo-=1; v.cd=.16 if v.mb>0 else 1.6
		if v.mb<=0: v.mb=6
		var s:=m.distance_to(aim)*(.016 if v.sk<2 else .009); if randi()%2: fire_shell(v,m,aim+Vector3(randf_range(-s,s),randf_range(-s,s)*.6,randf_range(-s,s)),"ac" if randf()<.45 else "none",230,ex,true)
		elif valid(v.tgt) and not g2: shoot(v,m,v.tgt,46,.24,true)
		fx.sound("mg0",m,-3); fx.muzzle(m,(aim-m).normalized(),2.0,v.mb%2==0); v.why="Bắn pháo tự động"
	if v.kind=="tank" and v.mcd<=0 and valid(v.tgt) and v.tgt is Unit and not g2:
		v.mb-=1; v.mcd=.09 if v.mb>0 else 1.3; if v.mb<=0: v.mb=8
		shoot(v,m-(m-v.eye()).normalized()*3,v.tgt,30,.20); fx.sound("mg1",m,-9)
var flagt:=0.0
func flags_(d:float)->void:
	var own:=[0,0]
	for f in town.flags:
		var n:=[0,0]; for u in units: if u.st==Unit.ALIVE and u.pos.distance_squared_to(f.p)<144: n[u.team]+=1
		var t:=0 if n[0]>n[1] else (1 if n[1]>n[0] else -1)
		if t>=0 and mini(n[0],n[1])*3<=n[t]:
			var g:=1.0 if t==0 else -1.0; f.prog=clampf(f.prog+g*d*(.05+.012*mini(n[t],8)),-1,1)
			if absf(f.prog)>=1 and f.own!=t: f.own=t; f.node.material_override=MB.variant({team_col=COL[t],snow_amt=0.0}); say("Ta chiếm điểm %s"%f.name,f.p,Color(.55,.75,1),t); say("Địch chiếm điểm %s"%f.name,f.p,Color(1,.45,.35),1-t); fx.ui("radio"); net_ev(["fo",town.flags.find(f),t]); taken_by(f,t)
			elif f.own>=0 and f.own!=t and f.prog*g>0: f.own=-1; net_ev(["fo",town.flags.find(f),-1]); f.node.material_override=MB.variant({team_col=Color(.75,.75,.75),snow_amt=0.0})
		if f.own>=0: own[f.own]+=1
	economy(d,own)
var fast:=DisplayServer.get_name()=="headless" and OS.get_environment("AUTO")!="net"; var prof:=[0,0,0,0]
func _process(d:float)->void:
	if puppet: pup(d); return
	if fast: # chay thu khong man hinh: buoc co dinh, lap nhieu buoc moi khung
		for i in maxi(1,int(Engine.time_scale)): step(.066); ground.q=[[],[],[]]; fx.puffs.clear(); fx.trs.clear(); fx.glows.clear(); fx.sparks.clear(); fx.chunks.clear(); fx.fires.clear(); fx.sq.clear(); fx.rings.clear(); fx.smold.clear(); fx.jets.clear(); fx.embers.clear()
	else: var _t:=Do.b(); step(minf(d,.08)); Do.e("sim",_t)
func pup(d:float)->void: # may khach: noi suy theo tin cua may chu
	time+=d; _smokes(); var k:=1-exp(-d*11)
	for u in units:
		if u.st==Unit.DEAD: u.anim(d); continue
		if u.np!=Vector3.INF:
			var o:=u.pos; u.pos=u.pos.lerp(u.np,k); u.yaw=lerp_angle(u.yaw,u.tyaw,k); var m:=u.pos.distance_to(o); u.vel=lerpf(u.vel,m/maxf(d,.001),k); u.step+=m
			if u.step>.62: u.step=0; if not u.bld and u.st==Unit.ALIVE: var sd:=Vector3(cos(u.yaw),0,-sin(u.yaw))*(.13 if randi()%2 else -.13); ground.track(u.pos+sd,u.yaw,.17 if not u.prone else .55,.34 if not u.prone else .7,.10,.03)
		var cv:=float(SoldierMesh.clips[u.clip].v); u.anim(d,clampf(u.vel/cv,.35,1.5) if cv>0 else 1.0)
	for v in vehs:
		if v.dead or v.np==Vector3.INF: continue
		v.pos=v.pos.lerp(v.np,k); v.yaw=lerp_angle(v.yaw,v.ny,k); v.tyaw=lerp_angle(v.tyaw,v.nt,k); var f:=Vector3(sin(v.yaw),0,cos(v.yaw))
		if v.air: v.hull.position=v.pos; v.hull.rotation=Vector3(v.sp*.018,v.yaw,sin(time*3+v.id)*.04); v.snd.pitch_scale=2.6+v.sp*.03; v.snd.volume_db=clampf(-19.0-Vector2(v.pos.x-rig.focus.x,v.pos.z-rig.focus.z).length()*.4-maxf(0,rig.size-26)*.12,-60,-14); continue
		_vpose(v,f); v.trk+=v.sp*d
		if v.trk>.5 and v.sp>.1: v.trk=0; var sd:=Vector3(f.z,0,-f.x)*(1.42 if v.kind in ["tank","sph"] else 1.22); for z in [-1,1]: ground.track(v.pos+sd*z-f*2,v.yaw,.6 if v.kind in ["tank","sph"] else .36,.62,.16,.13)
	for f in town.flags: f.node.rotation.y=.6+sin(time*2.1+f.p.x)*.16
	if dmgt<time: dmgt=time+4; _prune()
	_draw_units(d)
var nhe:=Net.web() or OS.has_environment("NHE"); var nl:=0
func step(d:float)->void:
	time+=d; _smokes(); var t0:=Time.get_ticks_usec(); fx.on=rec; fx.out=netq; works.adv(d); if time>raze_t: raze_t=time+.5; razing()
	var _t:=Do.b()
	if nhe and d<.045: # may yeu: linh ngoai man hinh cap nhat cach khung, moi lan gap doi thoi gian
		var c:=rig.focus; var R:=rig.size*rig.size*1.7; nl=1-nl
		for i in units.size():
			if i>=units.size(): break
			if units[i].pos.distance_squared_to(c)<R: upd(units[i],d)
			elif i&1==nl: upd(units[i],d*2)
	else:
		for u in units: upd(u,d)
	Do.e("linh",_t)
	prof[0]+=Time.get_ticks_usec()-t0; t0=Time.get_ticks_usec()
	for v in vehs.duplicate():
		upv(v,d); if v.kind=="truck" and not v.dead: _truck(v,d)
	while falls.size()>0 and falls[0][0]<=time: var w=falls.pop_front(); fx.tracer(w[1]+Vector3(9,62,-14),w[1],Color(1,.75,.5)*1.4,true,0,205); fx.sound("rpg",w[1],-4,.2)
	fx.on=false; prof[1]+=Time.get_ticks_usec()-t0; t0=Time.get_ticks_usec()
	if dmgt<time: dmgt=time+4; _prune()
	var k:=0
	while k<shells.size():
		var s=shells[k]
		if time>=s[0]:
			shells.remove_at(k)
			if s[2]=="none":
				fx.impact(s[1],2)
				if s[4] is Building: s[4].blast(s[1],1.0,9)
			else: explode(s[1],s[2],s[3])
			var bv=s[4] if s[4] is Vehicle else (s[4].v if s[4] is Dictionary and s[4].has("wk") else null)
			if bv and not s[2] in ["arty","phao"]: hurt_v(bv,{shell=560,rpg=390,fpv=430,ac=26,gren=20,none=15}[s[2]]*randf_range(.75,1.25)*(1.0 if bv.kind=="tank" else 1.3)*(.35 if s[2] in ["ac","none"] and bv.kind=="tank" else 1.0)*(1.3 if s[2]=="rpg" and ranked(s[3],"at",3) else 1.0),s[1],s[3])
		else: k+=1
	if over<0:
		flagt+=d # dem quan quanh co 5 lan moi giay la du
		for f in town.flags: f.node.rotation.y=.6+sin(time*2.1+f.p.x)*.16
		if flagt>=.2: flags_(flagt); flagt=0.0
		prof[2]+=Time.get_ticks_usec()-t0; prof[3]+=1
		if bleed>0: for t in 2: if tickets[t]<=0: over=1-t; fx.ui("radio",0)
	if not fast: _t=Do.b(); _draw_units(d); Do.e("velinh",_t)
	else: _marks()
func _marks()->void:
	for v in vehs: # nho cho phao dich vua lo, de con lan ra ma danh
		if v.kind!="sph" or v.team==me: continue
		if v.dead: marks.erase(v.id)
		elif v.seen>0: marks[v.id]=[v.pos,time]
	for k in marks.keys(): if time-marks[k][1]>60: marks.erase(k)
func _draw_units(dt:=.016)->void:
	var n:=0; var dead:=0
	for i in range(units.size()-1,-1,-1):
		var u:=units[i]
		if u.st==Unit.DEAD: dead+=1; if dead>110: continue
		if u.st==Unit.RIDE: continue
		if u.team!=me and u.st==Unit.ALIVE and u.seen<=0 and not both_ai and time>.5: continue
		if n>=260: break
		var b=u.bld; if b and b.reveal<u.fl: continue
		mm.set_instance_transform(n,Transform3D(u.sway(dt).scaled(Vector3.ONE*1.1),u.pos+Vector3(0,u.dip,0))); mm.set_instance_color(n,CS[u.sq.seat]); mm.set_instance_custom_data(n,Color(u.ca,u.cb,u.blend(),u.w if u.acta!="dig" or u.act<=0 else 5)); n+=1
	mm.visible_instance_count=n
	_marks()
	for v in vehs: if is_instance_valid(v.hull): v.hull.visible=v.team==me or v.dead or v.seen>0 or both_ai or v.nest!=null

# ---------- kinh te: ben dang thua duoc bu mot phan de tran dau khong troi ve mot phia
var caps:=[] # quan toi da rieng tung ghe (che do hai nguoi), rong thi dung limit
func cap(n:int)->int: return caps[n] if n<caps.size() else limit
var aided:=[0,0] # so lan da nhan vien binh khan cap
var rt:=[0.0,0.0,0.0,0.0] # diem moi giay cua tung ghe, de hien o bang mua
func economy(d:float,own:Array)->void:
	for n in pts.size(): # moi ghe mot vi diem rieng
		var t:=n&1; var gap:float=(tickets[1-t]-tickets[t])/maxf(60,tickets[0]+tickets[1]); var big:=pop(n)/float(cap(n)); rt[n]=(1.9+.35*own[t]*(.6 if pts.size()>2 else 1.0))*(1+clampf(gap*1.8,-.2,.9))*(1.55-1.15*big)*inc[n]; pts[n]=minf(1500,pts[n]+d*rt[n])
	for t in 2:
		var a0:int=aided[t]
		if aided[t]<3 and bleed>0 and tickets[t]<tickets[1-t]*[.80,.60,.40][aided[t]] and time>150: aided[t]+=1; for n in range(t,pts.size(),2): pts[n]+=280*minf(1.2,inc[n])
		if aided[t]!=a0: say("Viện binh khẩn cấp: thêm điểm tiếp viện",null,Color(.6,.9,.6),t)
		tickets[1-t]=maxf(0,tickets[1-t]-d*bleed*[0,.18,.36,.60][clampi(own[t]-own[1-t],0,3)])
# ---------- cho linh
func board(s:Squad,v:Vehicle)->bool:
	var cap:=8 if v.kind=="apc" else (10 if v.kind=="truck" else 0)
	if v.dead or v.auto or v.aboard()+s.alive().size()+vehs_wait(v,s)>cap: return false
	s.jobs.clear(); s.atk=null; s.ride=v; s.order="move"; s.rt=time+25; v.path.clear(); v.pi=0; v.wait=2.0
	for u in s.alive(): free_slot(u); go(u,v.pos-Vector3(sin(v.yaw),0,cos(v.yaw))*4.2); u.why="Lên xe"
	return true
func vehs_wait(v:Vehicle,s:Squad)->int:
	var n:=0
	for q in squads: if q!=s and q.ride==v: n+=q.alive().size()
	return n
func _board(u:Unit)->void:
	var v:Vehicle=u.sq.ride
	if v.dead or time>u.sq.rt: u.sq.ride=null if u.sq.living().all(func(x): return x.st==Unit.ALIVE) or v.dead else u.sq.ride; if u.sq.ride==null: u.sq.dest=u.pos; return
	if u.pos.distance_to(v.pos)<6.0:
		drop(u); u.st=Unit.RIDE; u.ride=v; u.dip=0; u.bld=null; u.fl=0; if not v.cargo.has(u.sq): v.cargo.append(u.sq)
	elif u.pi>=u.path.size(): go(u,v.pos-Vector3(sin(v.yaw),0,cos(v.yaw))*4.2); u.why="Lên xe"
func _off(u:Unit)->void:
	var v:Vehicle=u.ride; u.st=Unit.ALIVE; u.ride=null; u.play("run"); if v==null: return
	var k:int=u.sq.m.find(u); u.pos=town.pos(town.near_free(town.cell(v.pos-Vector3(sin(v.yaw),0,cos(v.yaw))*(4.6+(k/2)*1.1)+Vector3(cos(v.yaw),0,-sin(v.yaw))*((k%2)*1.6-.8)))); u.pos.y=0; u.next=time+k*.12
	if v.cargo.has(u.sq) and u.sq.m.all(func(x): return x.st!=Unit.RIDE): v.cargo.erase(u.sq)
func eject(v:Vehicle,burn:=false)->void:
	for q in v.cargo.duplicate():
		q.ride=null
		for u in q.m: if u.st==Unit.RIDE: _off(u); if burn: hurt(u,randf_range(30,190),v.pos,null); if u.st==Unit.ALIVE: u.act=1.4; u.acta="dazed"
		if q.alive().size()>0: q.dest=v.pos-Vector3(sin(v.yaw),0,cos(v.yaw))*9; q.face=threat(q.team,q.dest); q.order="move"; assign(q)
	v.cargo.clear()
# ---------- cong binh
func build_order(sel:Array,team:int,its:Array)->bool:
	if its.is_empty(): return false
	var c:=sel.filter(func(q): return q is Squad and q.seat==team and not q.alive().is_empty())
	if c.is_empty():
		var bs:=1e9; var bq=null
		for q in squads: if q.seat==team and not q.alive().is_empty() and q.ride==null: var x:float=q.center().distance_to(its[0].p)*(.35 if q.kind=="eng" else 1.0)+(60.0 if q.jobs.size()>0 else 0.0); if x<bs: bs=x; bq=q
		if bq: c=[bq]
	for q in c:
		var fresh:bool=q.jobs.is_empty(); for i in its: if not q.jobs.has(i): q.jobs.append(i)
		if fresh: q.order="move"; q.atk=null; q.dest=its[0].p; for u in q.alive(): free_slot(u); u.path.clear(); u.pi=0; u.job=null
	return c.size()>0
func _job(u:Unit)->bool:
	if valid(u.tgt) and u.sq.kind!="eng" and u.pos.distance_to(u.tgt.pos)<34: return false
	if u.job==null or u.job.done or u.job.gone:
		u.job=null; var L:=[]; for i in u.sq.jobs: if not i.done and not i.gone: L.append(i)
		if L.is_empty():
			if u.sq.jobs.size()>0: u.sq.jobs=[]; u.sq.order="hold"; u.sq.dest=u.sq.center(); u.sq.face=threat(u.team,u.sq.dest); assign(u.sq)
			return true
		u.job=L[(u.sq.m.find(u))%mini(L.size(),3)]
	var i:Dictionary=u.job; var s:Vector2=Works.K[i.k].s; var b:=Basis(Vector3.UP,i.yaw); var k:int=u.sq.m.find(u); var q:Vector3
	if i.k=="trench": q=i.p+b*Vector3(0,0,(k%3-1)*.7)
	elif Works.K[i.k].l>0: q=i.p+b*Vector3((k%3-1)*1.1,0,1.15 if k%2 else -1.15)
	else: q=i.p+Vector3(s.x*.5+.9,0,0).rotated(Vector3.UP,i.yaw+k*TAU/6.0)
	if u.pos.distance_to(q)>1.7 and (u.pos.distance_to(i.p)>maxf(s.x,s.y)*.5+1.8):
		go(u,q); u.why="Tới chỗ xây"; if u.path.is_empty(): u.pos=u.pos.move_toward(q,1.0)
	else:
		u.act=1.1; u.acta="dig"; u.prone=false; var h:Vector3=i.p+b*Vector3(0,0,1.2 if k%2 else -1.2)-u.pos if i.k=="trench" else i.p-u.pos; if h.length()>.2: u.tyaw=atan2(h.x,h.z)
		u.why="Đang đào hào" if i.k=="trench" else "Đang xây %s"%Works.K[i.k].n.to_lower(); works.work(i,1.1*((1.9 if u.sq.sk<1 else 2.7) if u.sq.kind=="eng" else .8)); if i.done: gain(u,3.0 if Works.K[i.k].l>0 else 14.0); if randf()<.6: fx.puff(u.pos+Vector3(sin(u.yaw),.3,cos(u.yaw))*.8,.8,Color(.42,.35,.29,.6),.8,Vector3(0,.8,0))
	return true
# ---------- hau can
func resupply(p:Vector3,team:int,r:float,d:float,veh:bool)->void:
	for u in units: if u.team==team and u.st==Unit.ALIVE and u.pos.distance_squared_to(p)<r*r:
		if u.w==3:
			if u.rock<5 and randf()<d*.22: u.rock+=1
		elif u.mags<_mags(u.w) and randf()<d*.5: u.mags+=1
		if u.w!=3 and u.ammo<=0 and u.rel<=0 and u.mags>0: u.rel=2.0
		if u.gren<2 and randf()<d*.08: u.gren+=1
	if veh: for v in vehs: if v.team==team and not v.dead and not v.air and v.pos.distance_squared_to(p)<(r+3)*(r+3) and v.ammo<VK[v.kind][4] and randf()<d*(.4 if v.kind!="apc" else 1.0): v.ammo=mini(VK[v.kind][4],v.ammo+(1 if v.kind!="apc" else 12))
func repair(p:Vector3,team:int,r:float,hp:float)->void:
	for v in vehs: if v.team==team and not v.dead and not v.air and v.hp<v.mhp and v.sp<.5 and v.pos.distance_squared_to(p)<r*r: v.hp=minf(v.mhp,v.hp+hp); if randf()<.3: fx.spark(v.pos+Vector3(randf_range(-1.4,1.4),1.3,randf_range(-1.4,1.4)),4,3)
func replenish(p:Vector3,team:int,d:float)->void: # bu quan cho doi bi hao
	for q in squads:
		if q.team!=team or q.ride or q.alive().is_empty() or q.center().distance_squared_to(p)>300: continue
		var dead=q.m.filter(func(u): return u.st==Unit.DEAD); if dead.is_empty() or pts[q.seat]<18 or pop(q.seat)>=cap(q.seat): continue
		q.born-=d; if fposmod(q.born,5.0)>=d: continue
		var o:Unit=dead[0]; q.m.erase(o); pts[q.seat]-=18; var u:=_man(q,o.w,p+Biome.fwd(q.seat)*5); assign_one(u); return
func _man(q:Squad,w:int,p:Vector3)->Unit:
	var u:=Unit.new(); u.sq=q; u.team=q.team; u.w=w; u.id=uid; uid+=1; u.pos=town.pos(town.near_free(town.cell(p))); u.yaw=Biome.face(q.seat); u.tyaw=u.yaw; u.ammo=_mag(w); u.mags=_mags(w); u.play("idle"); u.next=time+randf()*.3; units.append(u); q.m.append(u); return u
var uid:=0
var vet:=false # chi cot truyen: doi cua ta tich kinh nghiem
func gain(o,x:float,kill:=false)->void:
	if not vet or o==null or puppet or o.team!=0: return
	var q=o.sq if o is Unit else o
	if q is Vehicle and not q.kind in Doi.VEH: return
	q.xp+=x; q.kl+=int(kill); var l:int=Doi.lv(q.xp); if l<=q.sk: return
	q.sk=l; net_ev(["rk",q is Squad,q.id,l]); var p:Vector3=q.center() if q is Squad else q.pos; say("%s lên cấp %s: %s"%[q.name,Doi.RANK[l],Doi.SK[q.kind][l-1][0]],p,Color(1,.84,.42)); fx.ui("radio",-3)
func taken_by(f:Dictionary,t:int)->void:
	if vet and t==0: for q in squads: if q.team==0 and not q.alive().is_empty() and q.center().distance_squared_to(f.p)<200: gain(q,10)
func ranked(u,k:String,l:int)->bool: return u is Unit and u.sq.sk>=l and u.sq.kind==k
func convoy(i:Dictionary)->void: # xe tai cho diem tu ria ban do
	var v:Vehicle=spawn(i.seat,"truck",Biome.gate(i.seat)); v.auto=true; v.home=i; v.path=town.vpath(v.pos,i.p+Vector3(6,0,0)); v.pi=0; v.order="move"; v.name="Đoàn xe"; v.why="Chở tiếp tế"
func _truck(v:Vehicle,d:float)->void:
	if v.name=="Xe đón": return
	v.bat-=0; if not v.auto:
		if v.sp<.3: resupply(v.pos,v.team,12.0,d,true); repair(v.pos,v.team,10.0,d*8); v.why="Đang cấp đạn, sửa xe quanh đây"
		else: v.why="Đang chạy"
		return
	if v.home and (v.home.gone or v.pos.distance_to(v.home.p)<14 or v.pi>=v.path.size()):
		if not v.home.gone and v.pos.distance_to(v.home.p)<26: pts[v.seat]+=48*inc[v.seat]; if v.seat==seat: fx.ui("click",-14)
		v.home=null; v.path=town.vpath(v.pos,Biome.gate(v.seat)); v.pi=0; v.seen=v.seen
	elif v.home==null and (v.pi>=v.path.size() or v.pos.distance_to(Biome.gate(v.seat))<5): remove_v(v)
func remove_v(v:Vehicle)->void:
	v.dead=true; net_ev(["vr",v.id]); v.snd.queue_free(); v.hull.queue_free(); PhysicsServer3D.free_rid(v.body); town.bodies.erase(v.body); vehs.erase(v)
# ---------- phao cau vong
func spotted(team:int,p:Vector3)->bool:
	for u in units: if u.team==team and u.st==Unit.ALIVE and u.pos.distance_squared_to(p)<2000: return true
	for v in vehs: if v.team==team and not v.dead and v.pos.distance_squared_to(p)<(1700 if not v.air else 2300): return true
	return false
func _arty(v:Vehicle,d:float)->void:
	var f:=Vector3(sin(v.yaw),0,cos(v.yaw)); var p=v.gp; v.rec=move_toward(v.rec,0,d*1.2)
	if p==null and not v.hold_fire and v.sp<.2:
		if time>v.tgt_t: # tu tim muc tieu da bi phat hien, xa quan nha
			v.tgt_t=time+2.5; v.dive=null; var bs:=0.0
			for u in units: if u.team!=v.team and u.st==Unit.ALIVE and u.seen>0 and u.pos.distance_to(v.pos)>34:
				var k:=0.0; var bad:=false
				for o in units: if o.st==Unit.ALIVE and o.pos.distance_squared_to(u.pos)<(80 if o.team!=v.team else 200): k+=1; if o.team==v.team: bad=true; break
				if not bad and k>bs: bs=k; v.dive=u.pos
			for u in vehs: if u.team!=v.team and not u.dead and not u.air and u.seen>0 and u.sp<.5 and bs<4 and u.pos.distance_to(v.pos)>34 and not units.any(func(o): return o.team==v.team and o.st==Unit.ALIVE and o.pos.distance_squared_to(u.pos)<200): bs=4; v.dive=u.pos
		p=v.dive
	var ty:=v.yaw; if p: ty=atan2(p.x-v.pos.x,p.z-v.pos.z)
	v.tyaw=rotate_toward(v.tyaw,ty,d*.7); _vpose(v,f)
	if p==null: v.why="Chờ mục tiêu"; v.salvo=0; return
	var L:=v.pos.distance_to(p); if L<30: v.why="Mục tiêu quá gần"; return
	if v.ammo<=0: v.why="Hết đạn, cần tiếp tế"; return
	if v.sp>.2 or absf(angle_difference(v.tyaw,ty))>.04 or v.cd>0: v.why="Đang lấy phần tử bắn"; return
	var sp:=3.0 if spotted(v.team,p) else 10.0; if v.gp==null: sp+=1.2
	var nhe:bool=mild and v.team==1; if nhe: sp+=3.0
	v.cd=5.2; v.ammo-=1; v.salvo+=1; v.rec=1; v.why="Bắn cầu vồng, có quan sát" if sp<5 else "Bắn cầu vồng, không ai quan sát"; var m:=muzzle(v); var md:Vector3=(m-v.pos-Vector3(0,1.5,0)).normalized(); var a:=randf()*TAU; var q:Vector3=p+Vector3(cos(a),0,sin(a))*sqrt(randf())*sp; q.y=.1; var tm:=2.0+L/75.0
	v.seen=9.0 # tieng no va chop lua dau nong to cao vi tri
	if time-float(lo_t.get(v.id,-99))>25: say("Pháo địch khai hỏa, đã khoanh đỏ trên bản đồ!",v.pos,Color(1,.55,.3),1-v.team)
	lo_t[v.id]=time
	fx.sound("cannon",m,6); fx.muzzle(m,md,5.6,false); fx.tracer(m,m+md*90,Color(1,.7,.35)*1.6,true,0,130)
	falls.append([time+tm-.32,q]); shells.append([time+tm,q,"phao" if nhe else "arty",v,null])
	if nhe and v.gp==null and v.salvo>=3: v.salvo=0; v.cd=40.0
	if v.gp and v.salvo>=6: v.gp=null; v.salvo=0; say("%s bắn xong loạt"%v.name,v.pos,Color(.9,.9,.88),10+v.seat)
var raze:={}; var raze_t:=0.0; var rz:={}
func razing()->void: # danh cong trinh dich: xe ban, chong tang ban RPG, bo binh ap sat dat thuoc no
	for q in raze.keys():
		var i=works.by_id(raze[q]); var gone:bool=(q.dead if q is Vehicle else q.alive().is_empty())
		if i==null or i.gone or gone:
			if q is Vehicle: q.gp=null
			raze.erase(q); continue
		var c:Vector3=i.p+Vector3(0,1.4,0); var p:Vector3=q.pos if q is Vehicle else q.center(); var L:=Vector2(p.x-c.x,p.z-c.z).length()
		if q is Vehicle:
			if q.kind=="sph": q.gp=i.p; q.salvo=0; continue
			if q.kind=="fpv":
				if L<5: shells.append([time,c,"fpv",q,i]); q.hp=0; raze.erase(q)
				elif q.pi>=q.path.size(): order_move([q],i.p)
				continue
			var r:=ray(q.eye(),c,[q.body] as Array[RID]); var see:bool=r.is_empty() or is_same(town.bodies.get(r.rid),i)
			if L<46 and (see or L<15): q.path.clear(); q.pi=0; q.gp=c; q.why="Bắn %s"%Works.K[i.k].n.to_lower()
			elif q.pi>=q.path.size(): q.gp=null; order_move([q],i.p.lerp(p,.8 if L<46 else 38.0/L))
			continue
		var at:bool=q.kind=="at" and q.alive().any(func(u): return u.w==3 and u.rock>0); var near:=0.0
		if at and L<44:
			var A:Array=q.alive().filter(func(u): return u.w==3 and u.rock>0 and u.cd<=0 and u.rel<=0 and u.supp<.9)
			for u in A:
				var r:=ray(u.eye(),c,[] as Array[RID]); if not r.is_empty() and not is_same(town.bodies.get(r.rid),i): near=1.0; continue
				u.rock-=1; u.yaw=atan2(c.x-u.pos.x,c.z-u.pos.z); u.why="Bắn RPG vào công trình"; fire_shell(u,u.eye(),c,"rpg",75,[] as Array[RID],null); fx.sound("rpg",u.eye()); u.cd=.6; u.rel=5.5 if not ranked(u,"at",1) else 4.0; u.play("fire",true)
			if near==0: continue
		var N:Array=q.alive().filter(func(u): return u.pos.distance_to(i.p)<13)
		if N.size()>0 and not at:
			if time>float(rz.get(q,0)):
				rz[q]=time+6.0; var e:Vector3=i.p+(N[0].pos-i.p).normalized()*3.5+Vector3(0,.6,0); fx.explosion(e,5.5); fx.sound("boom1",e); works.hurt(i,((200.0 if q.sk<2 else 320.0) if q.kind=="eng" else 95.0)); if i.gone: gain(q,15); N[0].why="Đặt thuốc nổ"
			continue
		if q.dest.distance_to(i.p)>(13.0 if not at else 34.0) or near>0 and time>float(rz.get(q,0)): rz[q]=time+6.0; order_move([q],i.p+(p-i.p)*Vector3(1,0,1)/maxf(L,.1)*(8.5 if not at else (26.0 if near==0 else 13.0)),true)
var falls:=[]; var marks:={}; var lo_t:={}
# ---------- drone
func _air(v:Vehicle,d:float)->void:
	v.bat-=d; v.seen-=d; if v.bat<=0: v.hp=0; say("%s hết pin"%v.name,v.pos,Color(1,.7,.4),10+v.seat); return
	var g:Vector3=v.pos; var top:float=VK[v.kind][1]
	if v.dive!=null:
		if not valid(v.dive): v.dive=null
		else:
			g=v.dive.chest(); var hz:=Vector3(g.x-v.pos.x,0,g.z-v.pos.z)
			if hz.length()>20: g=v.pos+hz.normalized()*7; g.y=19.0 # bay vuot mai nha, toi gan moi bo nhao
	elif v.pi<v.path.size(): g=v.path[v.pi]
	var q:=g-v.pos; var L:=q.length(); v.sp=move_toward(v.sp,minf(top,L*2+.0) if v.dive==null else top,d*14)
	if L>.05: v.pos+=q/L*minf(L,v.sp*d); if L>1 and Vector2(q.x,q.z).length()>.5: v.yaw=rotate_toward(v.yaw,atan2(q.x,q.z),d*4)
	if v.dive==null:
		v.pos.y=lerpf(v.pos.y,v.alt+sin(time*1.7+v.id)*.3,minf(1,d*1.5)); if L<.8 and v.pi<v.path.size(): v.pi+=1
	elif L<1.3: var t=v.dive; shells.append([time,v.pos,"fpv",v,t if t is Vehicle else null]); v.hp=0; v.dive=null
	else: # cham vat can hoac cham than xe thi no
		var r:=ray(v.pos,v.pos+q/L*minf(L,1.0+v.sp*d),[v.body] as Array[RID])
		if not r.is_empty():
			var o=town.bodies.get(r.rid); shells.append([time,r.position,"fpv",v,v.dive if v.dive is Vehicle and is_same(o,v.dive) else null]); v.hp=0; v.dive=null
	v.hull.position=v.pos; v.hull.rotation=Vector3(v.sp*.018,v.yaw,sin(time*3+v.id)*.04); PhysicsServer3D.body_set_state(v.body,PhysicsServer3D.BODY_STATE_TRANSFORM,Transform3D(Basis(Vector3.UP,v.yaw),v.pos))
	v.snd.pitch_scale=2.6+v.sp*.03; v.snd.volume_db=clampf(-19.0-Vector2(v.pos.x-rig.focus.x,v.pos.z-rig.focus.z).length()*.4-maxf(0,rig.size-26)*.12,-60,-14)
	if time<v.next: return
	v.next=time+.5; v.why="Pin %d giây"%int(v.bat)
	if v.kind=="drone": for e in units: if e.team!=v.team and e.st==Unit.ALIVE and (e.bld==null or e.fl==e.bld.top_at(e.pos)-1 and randf()<.1) and Vector2(e.pos.x-v.pos.x,e.pos.z-v.pos.z).length_squared()<1200: e.seen=2.0
	if v.kind=="drone": for e in vehs: if e.team!=v.team and not e.dead and Vector2(e.pos.x-v.pos.x,e.pos.z-v.pos.z).length_squared()<1600: e.seen=2.0
	for e in units: if e.team!=v.team and e.st==Unit.ALIVE and e.supp<.4 and e.w!=3 and e.burst<=0 and e.pos.distance_squared_to(v.pos)<1500 and randf()<(.05 if v.kind=="drone" else .09):
		v.seen=3; var a:Vector3=e.eye(); fx.tracer(a,v.pos+Vector3(randf_range(-1,1),randf_range(-1,1),0),TR[e.team],false,0); fx.sound("rifle1",a,-10); if randf()<.13*float(skill[e.team]): hurt_v(v,14,a,e)
func _prune()->void: # bot xac cu cho nhe
	var n:=0; for u in units: n+=int(u.st==Unit.DEAD)
	if n<=100: return
	var k:Array[Unit]=[]
	for u in units:
		if u.st==Unit.DEAD and n>90: n-=1
		else: k.append(u)
	units=k
