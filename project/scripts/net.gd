class_name Net extends Node
# Choi mang 2 nguoi. May chu tinh toan bo tran; may khach chi ve lai va gui lenh.
const PORT:=24555; const VER:=3; const HZ:=12.0
static var live=null; static var note:=""
var host:=false; var peer:ENetMultiplayerPeer; var w=null; var s:Sim; var ready_:=false; var st:=0.0; var sl:=0.0; var ku:={}; var kv:={}; var kw:={}; var um:={}; var vm:={}; var cn:=[]; var left:=false; var quota:=60.0; var bytes:=0; var other:=0; var got:=0; var seqn:=0; var lastq:=-1
static func act(g,k:String)->void:
	if live: live.close()
	if k=="stop": note=""; return
	var n:=Net.new(); n.name="Net"; n.process_mode=Node.PROCESS_MODE_ALWAYS; g.get_tree().root.add_child(n); var e:int=n.open(k=="host",Cfg.v.ip.strip_edges())
	if e!=OK: n.close(); note="Không mở được phòng, cổng %d đang bận"%PORT if k=="host" else "Địa chỉ không hợp lệ"; return
	live=n; Cfg.save()
	if k=="host": var ips:=Array(IP.get_local_addresses()).filter(func(a): return a.begins_with("192.168.") or a.begins_with("10.") or a.begins_with("172.")); note="Đang chờ người kia vào phòng...\nĐịa chỉ của bạn: %s"%(", ".join(ips) if ips.size()>0 else "không tìm thấy mạng LAN")
	else: note="Đang kết nối tới %s..."%Cfg.v.ip
func open(h:bool,ip:String)->int:
	host=h; peer=ENetMultiplayerPeer.new(); var e:int
	if h:
		if OS.has_environment("NETBIND"): peer.set_bind_ip(OS.get_environment("NETBIND"))
		e=peer.create_server(PORT,1)
	else: e=peer.create_client(ip,PORT)
	if e!=OK: return e
	multiplayer.multiplayer_peer=peer; multiplayer.peer_connected.connect(_join); multiplayer.peer_disconnected.connect(_left); multiplayer.server_disconnected.connect(_left.bind(1)); multiplayer.connection_failed.connect(func(): note="Không kết nối được. Kiểm tra địa chỉ và tường lửa."; close())
	return OK
func client()->bool: return not host
func close()->void:
	if multiplayer and peer: multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new(); peer.close(); peer=null
	if live==self: live=null
	queue_free()
func _join(id:int)->void:
	other=id
	if host: peer.refuse_new_connections=true; rpc_id(id,"hello",VER); _go()
func _left(_id:int)->void:
	if left: return
	left=true
	if s and s.over<0 and w: s.over=s.me; s.say("Đối phương đã rời trận",null,Color(1,.7,.4))
	elif not s: note="Mất kết nối"; close()
func _go()->void: get_tree().current_scene.go({mode="net"})
@rpc("authority","call_remote","reliable") func hello(v:int)->void:
	if v!=VER: note="Hai máy dùng phiên bản game khác nhau"; close(); return
	_go()
func begin(war)->void: # goi tu War.start khi canh tran da dung xong
	w=war; s=war.s; cn=SoldierMesh.clips.keys(); ku={}; kv={}; kw={}; um={}; vm={}
	if host:
		s.rec=true; s.fx.rec=true; s.netq.clear(); for i in s.works.items: kw[i.id]=1
	else: s.puppet=true; rpc_id(1,"im_ready",hash_())
func hash_()->int:
	var h:=0; for p in s.town.props: h=hash([h,p.k,snappedf(p.p.x,.01),snappedf(p.p.z,.01)])
	return hash([h,s.town.trees.size(),s.town.blds.size()])
@rpc("any_peer","call_remote","reliable") func im_ready(h:int)->void:
	if not host: return
	if h!=hash_(): s.say("Bản đồ hai máy khác nhau, hãy cập nhật cùng phiên bản",null,Color(1,.4,.3)); return
	ready_=true; s.say("Người chơi kia đã vào trận",null,Color(.6,.9,.6))
# ---------- lenh: khach -> chu
func send(c:Array)->void: if peer and other: rpc_id(1,"order",c)
@rpc("any_peer","call_remote","reliable") func order(c:Array)->void:
	if not host or s==null or s.over>=0 or not legit(c): return
	quota-=1; if quota<0: return
	if not w.run(1,c): s.netq.append(["m","Không thực hiện được lệnh",null,Color(1,.6,.4),1])
static func legit(c:Array)->bool: # chi nhan dung dang lenh, dung kieu, so huu han
	var F:={move="LPBIP",atk="LSI",board="LI",unload="L",stop="L",hold="LB",retreat="L",fire="LP",buy="S",build="SPPL"}
	if c.is_empty() or not c[0] is String or not F.has(c[0]): return false
	var f:String=F[c[0]]; if c.size()!=f.length()+1: return false
	for i in f.length():
		var x=c[i+1]
		match f[i]:
			"L":
				if not x is Array or x.size()>80: return false
				for e in x: if not e is Array or e.size()!=2 or not e[0] is bool or not e[1] is int: return false
			"P": if not x is Vector3 or not x.is_finite() or x.length()>400: return false
			"B": if not x is bool: return false
			"I": if not x is int: return false
			"S": if not x is String or x.length()>12: return false
	if c[0]=="buy" and not Sim.KIND.has(c[1]): return false
	return true
# ---------- vong lap
func _process(d:float)->void:
	if w==null or not is_instance_valid(s) or left: return
	quota=minf(60,quota+d*30)
	if not host: return
	s.process_mode=Node.PROCESS_MODE_PAUSABLE if ready_ else Node.PROCESS_MODE_DISABLED
	if not ready_: return
	var ev:=[]
	for q in s.squads: for u in q.m:
		if not ku.has(u.id): ku[u.id]=0; ev.append(["nu",u.id,q.id,q.team,q.kind,q.name,u.w,u.pos])
		if u.st==Unit.DEAD and ku[u.id]==0: ku[u.id]=1; ev.append(["ud",u.id,u.clip,u.pos,u.yaw])
	for i in s.works.items: if not kw.has(i.id): kw[i.id]=1; ev.append(["wa",i.id,i.team,i.k,i.p,i.yaw])
	ev.append_array(s.netq); s.netq.clear()
	for v in s.vehs: if not kv.has(v.id): kv[v.id]=1; ev.append(["nv",v.id,v.team,v.kind,v.name,v.pos,v.nest.id if v.nest else -1,v.auto])
	if ev.size()>0: var b:=var_to_bytes(ev); bytes+=b.size(); rpc_id(other,"events",b)
	st-=d; sl-=d
	if st<=0: st=1/HZ; seqn+=1; var b:=snap(); bytes+=b.size(); rpc_id(other,"state",b)
	if sl<=0: sl=.4; var b:=var_to_bytes(slow()); bytes+=b.size(); rpc_id(other,"info",b)
func snap()->PackedByteArray:
	var b:=StreamPeerBuffer.new(); var L:=s.units.filter(func(u): return u.st!=Unit.DEAD); b.put_u32(seqn); b.put_float(s.time); b.put_u16(L.size())
	for u in L:
		b.put_u16(u.id); b.put_16(int(u.pos.x*200)); b.put_16(int(u.pos.y*200)); b.put_16(int(u.pos.z*200)); b.put_u8(int(fposmod(u.yaw,TAU)/TAU*255)); b.put_u8(cn.find(u.clip)); b.put_u8(clampi(int(u.hp*2),0,255))
		b.put_u8(u.st|int(u.seen>0)<<2|int(u.prone)<<3|int(u.act>0 and u.acta=="dig")<<4|int(u.supp>.6)<<5); b.put_u8(u.fl); b.put_8(int(u.dip*100))
	var V:=s.vehs.filter(func(v): return not v.dead); b.put_u16(V.size())
	for v in V:
		b.put_u16(v.id); b.put_16(int(v.pos.x*200)); b.put_16(int(v.pos.y*200)); b.put_16(int(v.pos.z*200)); b.put_u16(int(fposmod(v.yaw,TAU)/TAU*65535)); b.put_u16(int(fposmod(v.tyaw,TAU)/TAU*65535)); b.put_u16(int(clampf(v.hp/v.mhp,0,1)*65535)); b.put_u8(int(clampf(v.rec,0,1)*255)); b.put_u8(int(minf(v.sp,25)*10)); b.put_u8(int(v.seen>0)|int(v.crewed)<<1|int(v.hold_fire)<<2)
	return b.data_array
func slow()->Dictionary: # tin cham, chi phan cua phe khach
	var o:={t=s.time,k=s.tickets,p=s.pts,l=s.lost,s=s.stat,o=s.over,f=s.town.flags.map(func(f): return f.prog),q=[],v=[],w=[]}
	for q in s.squads: if q.team==1 and not q.living().is_empty(): o.q.append([q.id,q.order,q.hold_fire,q.ride.id if q.ride else -1,q.alive().map(func(u): return [u.id,u.why,u.mags,u.rock,u.path[-1] if u.pi<u.path.size() else null])])
	for v in s.vehs: if v.team==1 and not v.dead: o.v.append([v.id,v.why,v.ammo,v.order,v.gp,v.path[-1] if v.pi<v.path.size() else null,v.cargo.map(func(q): return q.id)])
	for i in s.works.items: if not i.done or i.hp<i.mhp: o.w.append([i.id,i.prog,i.hp])
	return o
# ---------- phia khach
func ok_()->bool: return not host and w!=null and is_instance_valid(s)
@rpc("authority","call_remote","unreliable_ordered") func state(b:PackedByteArray)->void:
	if not ok_(): return
	got+=b.size(); var r:=StreamPeerBuffer.new(); r.data_array=b; var q:=r.get_u32(); if q<=lastq: return
	lastq=q; s.time=lerpf(s.time,r.get_float(),.2) if s.time>1 else r.get_float()
	for k in r.get_u16():
		var u=um.get(r.get_u16()); var p:=Vector3(r.get_16(),r.get_16(),r.get_16())/200.0; var y:=r.get_u8()/255.0*TAU; var c:=r.get_u8(); var hp:=r.get_u8()/2.0; var f:=r.get_u8(); var fl:=r.get_u8(); var dip:=r.get_8()/100.0
		if u==null or u.st==Unit.DEAD: continue
		var o:int=u.st; if u.np==Vector3.INF or u.np.distance_to(p)>8: u.pos=p; u.yaw=y
		u.np=p; u.tyaw=y; u.st=f&3; u.seen=1.0 if f&4 else -1.0; u.prone=f&8!=0; u.act=.5 if f&16 else 0.0; u.acta="dig" if f&16 else ""; u.supp=.8 if f&32 else 0.0; u.fl=fl; u.dip=dip; u.bld=s.town.bld_at(p) if u.st!=Unit.RIDE else null
		if c<cn.size() and u.clip!=cn[c]: u.play(cn[c])
		if hp<u.hp-1 and u.st!=Unit.RIDE: s.ground.blood(p,.35); if o==Unit.ALIVE and u.st==Unit.DOWN: s.ground.blood(p,.8); s.fx.puff(p+Vector3(0,1,0),.55,Color(.42,.05,.04,.8),.45,Vector3(0,.3,0),.3)
		u.hp=hp
	for k in r.get_u16():
		var v=vm.get(r.get_u16()); var p:=Vector3(r.get_16(),r.get_16(),r.get_16())/200.0; var y:=r.get_u16()/65535.0*TAU; var ty:=r.get_u16()/65535.0*TAU; var hp:=r.get_u16()/65535.0; var rec:=r.get_u8()/255.0; var sp:=r.get_u8()/10.0; var f:=r.get_u8()
		if v==null or v.dead: continue
		if v.np==Vector3.INF or v.np.distance_to(p)>12: v.pos=p; v.yaw=y; v.tyaw=ty
		if hp<v.hp/v.mhp-.01: s.fx.flash(p+Vector3(0,1.5,0),1.6,Color(2.2,1.1,.3),.12); if hp<v.hp/v.mhp-.05: s.fx.spark(p+Vector3(0,1.6,0),26,10)
		v.np=p; v.ny=y; v.nt=ty; v.hp=hp*v.mhp; v.rec=maxf(rec,v.rec) if rec>.9 else rec; v.sp=sp; v.seen=1.0 if f&1 else -1.0; v.crewed=f&2!=0; v.hold_fire=f&4!=0
@rpc("authority","call_remote","reliable") func info(b:PackedByteArray)->void:
	if not ok_(): return
	got+=b.size(); var o:Dictionary=bytes_to_var(b); s.tickets=o.k; s.pts=o.p; s.lost=o.l; s.stat=o.s; if o.o>=0 and s.over<0: s.fx.ui("radio",0)
	s.over=o.o; for i in o.f.size(): s.town.flags[i].prog=o.f[i]
	for v in s.vehs: v.cargo=[]
	for a in o.q:
		if a[0]>=s.squads.size(): continue
		var q:Squad=s.squads[a[0]]; q.order=a[1]; q.hold_fire=a[2]; q.ride=vm.get(a[3]); for e in a[4]: var u=um.get(e[0]); if u: u.why=e[1]; u.mags=e[2]; u.rock=e[3]; u.path=PackedVector3Array([e[4]]) if e[4]!=null else PackedVector3Array(); u.pi=0
	for a in o.v:
		var v=vm.get(a[0]); if v==null: continue
		v.why=a[1]; v.ammo=a[2]; v.order=a[3]; v.gp=a[4]; v.path=PackedVector3Array([a[5]]) if a[5]!=null else PackedVector3Array(); v.pi=0; v.cargo=a[6].filter(func(k): return k<s.squads.size()).map(func(k): return s.squads[k])
	for a in o.w: var i=s.works.by_id(a[0]); if i: i.prog=a[1]; i.hp=a[2]
@rpc("authority","call_remote","reliable") func events(b:PackedByteArray)->void:
	if not ok_(): return
	got+=b.size(); s.quiet=true; for e in bytes_to_var(b): _ev(e)
	s.quiet=false
func _ev(e:Array)->void:
	var T:Town=s.town; var X:FX=s.fx
	match e[0]:
		"m": s.quiet=false; s.say(e[1],e[2],e[3],e[4]); s.quiet=true
		"tr": X.tracer(e[1],e[2],e[3],e[4],e[5],e[6])
		"mz": X.muzzle(e[1],e[2],e[3],e[4])
		"sd": X.sound(e[1],e[2],e[3])
		"x": s.explode(e[1],e[2],null)
		"nu":
			while s.squads.size()<=e[2]: var q:=Squad.new(); q.id=s.squads.size(); q.team=-1; s.squads.append(q)
			var q:Squad=s.squads[e[2]]; q.team=e[3]; q.kind=e[4]; q.name=e[5]; var u:=Unit.new(); u.id=e[1]; u.sq=q; u.team=q.team; u.w=e[6]; u.pos=e[7]; u.yaw=PI if q.team==0 else 0.0; u.play("idle"); q.m.append(u); s.units.append(u); um[u.id]=u
		"ud": var u=um.get(e[1]); if u: u.st=Unit.DEAD; u.pos=e[3]; u.yaw=e[4]; u.play(e[2]); s.ground.blood(u.pos,.7)
		"nv":
			var v:Vehicle=s.spawn(e[2],e[3],e[5],e[4]); v.id=e[1]; v.auto=e[7]; vm[v.id]=v; if e[6]>=0: v.nest=s.works.by_id(e[6]); if v.nest: v.nest.v=v; v.yaw=v.nest.yaw
		"vk": var v=vm.get(e[1]); if v and not v.dead: s.kill_v(v)
		"vr": var v=vm.get(e[1]); if v and not v.dead: s.remove_v(v)
		"wa": s.works.add(e[2],e[3],e[4],e[5],false,e[1])
		"wd": var i=s.works.by_id(e[1]); if i and not i.done: s.works.finish(i)
		"wx": var i=s.works.by_id(e[1]); if i: s.works.destroy(i)
		"bp": T.blds[e[1]].breach(e[2],e[3],e[4],9.0)
		"bd": var B:Building=T.blds[e[1]]; B.pan[B.key(e[2],e[3],e[4])][1]=e[5]; B.dirty[e[2]]=true
		"bf": T.fall(T.blds[e[1]],e[2],e[3])
		"pk": if T.props[e[1]].hp>0: T.kill_prop(T.props[e[1]],e[2])
		"tf": T.fell(e[1],e[2])
		"fo": var f=T.flags[e[1]]; f.own=e[2]; f.node.material_override=MB.variant({team_col=Sim.COL[e[2]] if e[2]>=0 else Color(.75,.75,.75),snow_amt=0.0}); X.ui("radio")
