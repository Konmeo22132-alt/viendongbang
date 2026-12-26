extends Node3D
var sim:Sim; var town:Town; var fx:FX; var rig:Rig; var ground:Ground; var hud:Hud; var sel:=[]; var mode:=""; var state:="menu"; var shown:=true; var drag:=false; var d0:=Vector2.ZERO; var mouse:=Vector2.ZERO; var hover_b=null; var floor_:=0; var r0:=Vector3.ZERO; var rs:=Vector2.ZERO; var rdown:=false; var face_on:=false; var auto:=OS.get_environment("AUTO"); var perf:=[]; static var quick:=false
func _ready()->void:
	randomize(); if auto!="": seed(5)
	MB.setup(); SoldierMesh.load_all(); ground=Ground.new(); add_child(ground); rig=Rig.new(); add_child(rig); fx=FX.new(); fx.rig=rig; add_child(fx); rig.fx=fx; town=Town.new(); town.fx=fx; town.ground=ground; fx.town=town; add_child(town); town.build()
	sim=Sim.new(); sim.town=town; sim.fx=fx; sim.ground=ground; sim.rig=rig; town.sim=sim; add_child(sim); hud=Hud.new(); hud.g=self; var cl:=CanvasLayer.new(); add_child(cl); var vg:=ColorRect.new(); var vm:=ShaderMaterial.new(); vm.shader=load("res://shaders/grade.gdshader"); vg.material=vm; vg.mouse_filter=Control.MOUSE_FILTER_IGNORE; vg.set_anchors_preset(Control.PRESET_FULL_RECT); fx.grade=vg; cl.add_child(vg); cl.add_child(hud)
	var a:=[]; for q in [["rifle",20,72],["rifle",34,70],["mg",14,64],["at",38,62],["tank",27,82],["apc",27,64]]: a.append(sim.spawn(0,q[0],Vector3(q[1],0,q[2])))
	for q in [["rifle",18,-66],["rifle",33,-70],["mg",10,-24],["at",36,-64],["rifle",-20,-12],["tank",27,-80],["apc",27,-66]]: sim.spawn(1,q[0],Vector3(q[1],0,q[2]))
	rig.tf=Vector3(27,0,62); rig.focus=rig.tf; sim.say("Chiếm ngã tư và giữ các điểm A, B, C",null,Color(.95,.72,.30))
	if quick: state="play"
	if auto=="inp" and quick: _again()
	elif auto=="inp": get_tree().paused=true; _inp()
	elif auto=="trailer": state="play"; var tl:=Trailer.new(); tl.g=self; add_child(tl)
	elif auto!="": state="play"; sim.both_ai=auto=="ai"; _auto()
	else: get_tree().paused=state=="menu"
	process_mode=PROCESS_MODE_ALWAYS; for n in [sim,town,fx]: n.process_mode=PROCESS_MODE_PAUSABLE
func roster()->Array: return sim.squads.filter(func(s): return s.team==0 and not s.alive().is_empty())+sim.vehs.filter(func(v): return v.team==0 and not v.dead)
func held()->bool: return sel.size()>0 and sel[0].hold_fire
func describe()->String:
	if sel.size()>1: return "Đã chọn %d đội"%sel.size()
	var q=sel[0]; if q is Vehicle: return "%s · %s · %d%% · %s"%[q.name,"xe tăng" if q.kind=="tank" else "thiết giáp",int(q.hp/q.mhp*100),"đạn pháo %d"%q.ammo if q.kind=="tank" else q.why]
	var c:={}; for u in q.alive(): c[u.why]=c.get(u.why,0)+1
	var b:=""; for k in c: if b=="" or c[k]>c[b]: b=k
	return "%s · %s · %d người · %s"%[q.name,sim.KIND[q.kind][0].to_lower(),q.alive().size(),b]
func _process(_d:float)->void:
	rig.free=state=="play"; sel=sel.filter(func(q): return (q is Squad and not q.alive().is_empty()) or (q is Vehicle and not q.dead))
	hover_b=pick_b(mouse) if state=="play" and (auto=="" or auto=="inp") else null
	if hover_b: floor_=clampi(floor_,0,hover_b.fl-1)
	var want:={}
	for q in sel: if q is Squad: for u in q.m: if u.st!=Unit.DEAD and u.bld: want[u.bld]=maxi(want.get(u.bld,0),u.fl)
	if hover_b and sel.any(func(q): return q is Squad) and mode=="": want[hover_b]=floor_
	for b in town.blds: b.show_floor(want.get(b,99))
	if face_on or rdown: face_on=rdown and rs.distance_to(mouse)>22
func pick_b(s:Vector2):
	var o:=rig.cam.project_ray_origin(s); var n:=rig.cam.project_ray_normal(s); var best=null; var bt:=1e9
	for b in town.blds:
		if b.collapsed: continue
		var h:float=b.height()+1 if b.reveal>=99 else (b.reveal+1)*b.H; var r:Rect2=b.rect(); var q=AABB(Vector3(r.position.x,0,r.position.y),Vector3(r.size.x,h,r.size.y)).intersects_ray(o,n); if q!=null and o.distance_to(q)<bt: bt=o.distance_to(q); best=b
	return best
func world_at(s:Vector2)->Vector3:
	var o:=rig.cam.project_ray_origin(s); var r:=sim.ray(o,o+rig.cam.project_ray_normal(s)*260); return r.position if not r.is_empty() else rig.ground_at(s)
func pick_e(s:Vector2):
	var b=null; var bd:=26.0
	for u in sim.units: if u.team==1 and u.st==Unit.ALIVE and u.seen>0: var d:=hud.scr(u.pos+Vector3(0,.9,0)).distance_to(s); if d<bd: bd=d; b=u
	for v in sim.vehs: if v.team==1 and not v.dead and v.seen>0: var d:=hud.scr(v.pos+Vector3(0,1,0)).distance_to(s)*.55; if d<bd: bd=d; b=v
	return b
func order(p:Vector2,face:=Vector3.ZERO)->void:
	var e=pick_e(p); fx.ui("click",-6)
	if e and face==Vector3.ZERO:
		for q in sel: 
			if q is Squad:
				q.atk=e
				for u in q.alive(): u.tgt=e; u.tgt_t=sim.time+1
			else: q.tgt=e; q.tgt_t=sim.time+3; q.gp=null
			if (q.center() if q is Squad else q.pos).distance_to(e.pos)>50: sim.order_move([q],e.pos.lerp(q.center() if q is Squad else q.pos,.45),true); if q is Squad: q.atk=e
		return
	var b=pick_b(p); var w:Vector3=b.center() if b else rig.ground_at(p); if b: var hp=rig.ground_at(p); w=Vector3(clampf(hp.x,b.x0+1,b.x0+b.nx*3-1),0,clampf(hp.z,b.z0+1,b.z0+b.nz*3-1))
	sim.order_move(sel,w,mode=="attack",floor_ if b else -1,face); mode=""
func act(id:String)->void:
	fx.ui("click",-6); var a:=id.split(":")
	match a[0]:
		"start": state="play"; get_tree().paused=false
		"quit": get_tree().quit()
		"again": quick=true; get_tree().paused=false; Engine.time_scale=1; get_tree().reload_current_scene()
		"sq":
			var r:=roster(); var i:=int(a[1])-1
			if i>=r.size(): return
			if sel==[r[i]]: rig.tf=(r[i].center() if r[i] is Squad else r[i].pos)*Vector3(1,0,1)
			elif Input.is_key_pressed(KEY_SHIFT): sel.append(r[i])
			else: sel=[r[i]]
		"buy": if not sim.buy(0,a[1]): sim.say("Chưa đủ điểm hoặc đã đủ quân",null,Color(1,.6,.4))
		"ord": key_order(a[1])
func key_order(o:String)->void:
	if sel.is_empty(): return
	match o:
		"attack","fire": mode="" if mode==o else o
		"stop":
			for q in sel:
				q.order="hold"
				if q is Vehicle: q.path.clear(); q.pi=0; q.gp=null
				else: q.dest=q.center(); q.face=sim.threat(0,q.dest); sim.assign(q,q.alive()[0].fl)
		"hold": var h:=not held(); for q in sel: q.hold_fire=h
		"retreat": sim.order_move(sel,Vector3(27,0,80)); for q in sel: q.order="retreat"
func _input(e:InputEvent)->void:
	if e is InputEventMouse: mouse=e.position
	if auto!="" and auto!="inp": return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE:
				if mode!="": mode=""
				elif state=="play": state="pause"; get_tree().paused=true
				elif state=="pause": state="play"; get_tree().paused=false
			KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_WINDOWED)
			KEY_M: AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0)); sim.say("Đã tắt tiếng" if AudioServer.is_bus_mute(0) else "Đã bật tiếng")
			KEY_F10: shown=not shown
		if state!="play": return
		match e.physical_keycode:
			KEY_Q: rig.tyaw-=PI/2
			KEY_E: rig.tyaw+=PI/2
			KEY_R: if hover_b: floor_=mini(floor_+1,hover_b.fl-1)
			KEY_T: floor_=maxi(0,floor_-1)
			KEY_C: key_order("attack")
			KEY_F: key_order("fire")
			KEY_X: key_order("stop")
			KEY_V: key_order("hold")
			KEY_B: key_order("retreat")
			KEY_SPACE: Engine.time_scale=.35 if Engine.time_scale>.9 else 1.0
			_: if e.physical_keycode>=KEY_0 and e.physical_keycode<=KEY_9: var k:int=e.physical_keycode-KEY_0; act("sq:%d"%(k if k>0 else 10))
	if e is InputEventMouseButton:
		if e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			for b in hud.btn: if b[0].has_point(mouse): if b[2]: act(b[1])
			if hud.btn.any(func(b): return b[0].has_point(mouse)) or state!="play": return
			if hud.miniR.has_point(mouse): mini_go(); return
			if mode!="": 
				if mode=="fire":
					var w:=world_at(mouse); for q in sel: if q is Vehicle: q.gp=w
					if not sel.any(func(q): return q is Vehicle): sim.say("Lệnh bắn vào điểm chỉ dành cho xe",null,Color(1,.6,.4))
					mode=""; fx.ui("click",-6)
				else: order(mouse)
				return
			drag=true; d0=mouse
		elif not e.pressed and e.button_index==MOUSE_BUTTON_LEFT and drag: drag=false; select(e.shift_pressed)
		elif e.button_index==MOUSE_BUTTON_RIGHT and state=="play":
			if e.pressed:
				if mode!="": mode=""; return
				rdown=true; rs=mouse; r0=rig.ground_at(mouse)
			elif rdown:
				rdown=false; if sel.size()>0: order(rs,(rig.ground_at(mouse)-r0).normalized() if rs.distance_to(mouse)>22 else Vector3.ZERO)
				face_on=false
		elif e.pressed and e.button_index==MOUSE_BUTTON_WHEEL_UP: rig.tsize=maxf(13,rig.tsize*.87)
		elif e.pressed and e.button_index==MOUSE_BUTTON_WHEEL_DOWN: rig.tsize=minf(105,rig.tsize*1.15)
	if e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT and not drag and state=="play" and hud.miniR.has_point(mouse): mini_go()
func mini_go()->void: var q:=(mouse-hud.miniR.position)/hud.miniR.size*192-Vector2(96,96); rig.tf=Vector3(q.x,0,q.y)
func select(add:bool)->void:
	var hit:=[]; var box:=d0.distance_to(mouse)>8; var r:=Rect2(d0,mouse-d0).abs(); var bd:=30.0
	for q in roster():
		var ps:=[]
		if q is Squad:
			for u in q.alive(): ps.append(hud.scr(u.pos+Vector3(0,.9,0)))
		else: ps.append(hud.scr(q.pos+Vector3(0,1,0)))
		ps.append(hud.scr((q.center() if q is Squad else q.pos)+Vector3(0,4.2 if q is Squad else 5.0,0)))
		if box and ps.any(func(p): return r.has_point(p)): hit.append(q)
		if not box:
			for p in ps: var d:float=p.distance_to(mouse); if d<bd: bd=d; hit=[q]
	if not add: sel=[]
	for q in hit:
		if not sel.has(q): sel.append(q)
	if hit.size()>0: fx.ui("click",-10)
# ---------- tu dong chay de kiem thu
func _auto()->void:
	var a:=OS.get_environment("PLAN").split(";"); Engine.time_scale=float(OS.get_environment("SPD")) if OS.has_environment("SPD") else 1.0
	for i in 5: await get_tree().process_frame
	for q in a: # t|x,z,co|ten  ; x="b" bam theo giao tranh ; lenh: !ham
		var z:=q.split("|"); var tm:=float(z[0])
		while sim.time<tm and sim.over<0: await get_tree().process_frame; perf.append(get_process_delta_time()/Engine.time_scale)
		if z[1].begins_with("!"): _cmd(z[1].substr(1)); continue
		var v:=z[1].split(",")
		if v[0]=="b":
			var hot=null
			for u in sim.units: if u.st==Unit.ALIVE and valid_b(u) and (hot==null or randf()<.3): hot=u
			if hot: rig.tf=hot.pos*Vector3(1,0,1)
		elif v[0]=="v":
			for w in sim.vehs: if not w.dead and w.team==0: rig.tf=w.pos
		else: rig.tf=Vector3(float(v[0]),0,float(v[1]))
		rig.tsize=float(v[-1]); rig.size=rig.tsize; rig.focus=rig.tf; for i in 3: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOTD")+"/"+z[2]+".png")
	perf.sort(); var s:=0.0; for p in perf: s+=p
	print("thang=",sim.over); print("t=%.0f fps_tb=%.1f p95=%.1fms ve=%s diem=%s song=%d/%d stat=%s nha_sap=%d co=%s xe=%s"%[sim.time,perf.size()/s,perf[int(perf.size()*.95)]*1000,sim.tickets,sim.pts,sim.pop(0),sim.pop(1),sim.stat,town.blds.filter(func(b): return b.collapsed).size(),town.flags.map(func(f): return f.own),sim.vehs.map(func(v): return "%s%d"%[v.kind,v.hp])])
	var w:={}; for u in sim.units: if u.st==Unit.ALIVE: w[u.why]=w.get(u.why,0)+1
	print(w); get_tree().quit()
func _click(p:Vector2,b:int,q:=Vector2.INF)->void:
	for dn in [true,false]:
		var e:=InputEventMouseButton.new(); e.button_index=b; e.pressed=dn; e.position=p if dn or q==Vector2.INF else q; e.global_position=e.position; var m:=InputEventMouseMotion.new(); m.position=e.position; m.global_position=e.position; Input.parse_input_event(m); await get_tree().create_timer(.12,true,false,true).timeout; Input.parse_input_event(e); await get_tree().create_timer(.12,true,false,true).timeout
func _key(k:int)->void:
	for dn in [true,false]: var e:=InputEventKey.new(); e.physical_keycode=k; e.keycode=k; e.pressed=dn; Input.parse_input_event(e); await get_tree().process_frame
func _snap(n:String)->void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOTD")+"/"+n+".png")
func _btn(id:String)->Vector2:
	for b in hud.btn: if b[1]==id: return b[0].get_center()
	return Vector2(-9,-9)
func _inp()->void:
	await get_tree().create_timer(.6).timeout; await _snap("i0"); print("menu: ",state," paused ",get_tree().paused)
	await _click(_btn("start"),1); print("sau bam Vao tran: ",state," paused ",get_tree().paused)
	var q=roster()[0]; await _click(hud.scr(q.center()+Vector3(0,4.2,0)),1); print("vt ",mouse," nhan ",hud.scr(q.center()+Vector3(0,4.2,0))," bam chon linh: ",sel.map(func(x): return x.name))
	var b:Building=town.blds[11]; b=town.blds[2]; rig.tf=b.center(); rig.tsize=34; await get_tree().create_timer(1.5).timeout
	var at:=hud.scr(b.center()+Vector3(0,3,0)); var mv:=InputEventMouseMotion.new(); mv.position=at; mv.global_position=at; Input.parse_input_event(mv); await get_tree().create_timer(.3).timeout; await _key(KEY_R); await _key(KEY_R); await _click(at,2); print("lenh vao nha: dest ",q.dest," nha ",town.bld_at(q.dest)==b," tang ",floor_)
	Engine.time_scale=2; await get_tree().create_timer(26).timeout; Engine.time_scale=1; await _snap("i1"); print("tang linh: ",q.m.map(func(u): return [u.fl,u.st,u.why])); print("o trong nha: ",q.alive().filter(func(u): return u.bld==b).size(),"/",q.alive().size())
	await _click(_btn("sq:5"),1); await _key(KEY_F); await _click(hud.scr(b.center()+Vector3(30,1,10)),1); print("xe ban vao: ",sel[0].name," gp ",sel[0].gp)
	var n:=squads_n(); await _click(_btn("buy:rifle"),1); print("mua: ",squads_n()-n," diem ",int(sim.pts[0]))
	rig.tf=Vector3(27,0,72); rig.tsize=46; await get_tree().create_timer(1.5).timeout; await _click(Vector2(250,200),1,Vector2(1000,600)); print("keo khung: ",sel.size()); await _key(KEY_ESCAPE); print("esc: ",state); await _snap("i2"); await _key(KEY_ESCAPE)
	sim.tickets[1]=0; await get_tree().create_timer(.5).timeout; await _snap("i3"); print("ket thuc over=",sim.over," nut ",_btn("again")); await _click(_btn("again"),1)
func _again()->void: # dem vat can trong khong gian vat ly: phai bang so da dang ky
	for i in 30: await get_tree().process_frame
	var n:=0; var q:=PhysicsShapeQueryParameters3D.new(); var s:=BoxShape3D.new(); s.size=Vector3(400,60,400); q.shape=s; var ids:={}
	for h in sim.spc.intersect_shape(q,20000): ids[h.rid]=1
	for k in ids: n+=int(not town.bodies.has(k))
	print("danh lai: ",state," over=",sim.over," time=%.1f"%sim.time," vat can ",ids.size()," sot lai ",n," quan ",roster().size()); await _snap("i4"); get_tree().quit()
func squads_n()->int: return sim.squads.size()
func valid_b(u)->bool: return u.tgt!=null and u.burst>0
func _cmd(c:String)->void:
	var a:=c.split(","); var R:=roster()
	match a[0]:
		"sel": sel=[] if a[1]=="-" else ([R[int(a[1])]] if a[1]!="all" else R)
		"go": sim.order_move(sel,Vector3(float(a[1]),0,float(a[2])),a.size()>3 and a[3]=="1",int(a[4]) if a.size()>4 else -1)
		"fire": for q in sel: if q is Vehicle: q.gp=Vector3(float(a[1]),float(a[2]),float(a[3]))
		"boom": sim.explode(Vector3(float(a[1]),float(a[2]),float(a[3])),"shell",null)
