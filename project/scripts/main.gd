extends Node3D
var sim:Sim; var town:Town; var fx:FX; var rig:Rig; var ground:Ground; var works:Works; var hud:Hud; var sel:=[]; var mode:=""; var state:="menu"; var shown:=true; var drag:=false; var d0:=Vector2.ZERO; var mouse:=Vector2.ZERO; var hover_b=null; var floor_:=0; var r0:=Vector3.ZERO; var rs:=Vector2.ZERO; var rdown:=false; var face_on:=false; var auto:=OS.get_environment("AUTO"); var perf:=[]; static var quick:=false
static var stage:=0; static var boot_probe:=false; static var boot:={}; var cf:={}; var page:="main"; var dragsl:=""; var bindk:=""; var tab:=0; var ba:=Vector3.ZERO; var bpress:=false; var war:War; var info:=""; var diff:=1; static var mapk:="bang"; var th:=Touch.new(); var touch:=false
func _ready()->void:
	if Upd.start(self): set_process(false); set_physics_process(false); set_process_input(false); set_process_unhandled_input(false); get_tree().quit(); return
	Do.start(); randomize(); if auto!="": seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 5)
	Cfg.boot(); th.g=self; touch=Touch.on(); var c0:Dictionary=boot
	if OS.has_environment("CF") and not boot_probe: c0=str_to_var(OS.get_environment("CF"))
	if c0.get("mode","")=="load": var sv=Store.read(c0.slot); if sv: c0=sv.cf
	Biome.pick(c0); Do.m("cfg"); MB.setup(); Do.m("mb"); SoldierMesh.load_all(); Do.m("linh"); ground=Ground.new(); add_child(ground); Do.m("dat"); rig=Rig.new(); add_child(rig); fx=FX.new(); fx.rig=rig; add_child(fx); Do.m("fx"); rig.fx=fx; town=Town.new(); town.fx=fx; town.ground=ground; fx.town=town; add_child(town)
	sim=Sim.new(); town.sim=sim; Do.m("a"); town.build(); Do.m("rung"); sim.town=town; sim.fx=fx; sim.ground=ground; sim.rig=rig; works=Works.new(); works.sim=sim; works.town=town; works.fx=fx; works.ground=ground; town.works=works; sim.works=works; add_child(works); add_child(sim)
	Do.m("sim"); hud=Hud.new(); hud.g=self; var cl:=CanvasLayer.new(); add_child(cl); var vg:=ColorRect.new(); var vm:=ShaderMaterial.new(); vm.shader=MB.sh("grade"); vg.material=vm; vg.mouse_filter=Control.MOUSE_FILTER_IGNORE; vg.set_anchors_preset(Control.PRESET_FULL_RECT); fx.grade=vg; cl.add_child(vg); cl.add_child(hud)
	Do.m("hud"); Cfg.apply(self); cf=boot; boot={}
	if OS.has_environment("CF") and not boot_probe: cf=str_to_var(OS.get_environment("CF"))
	if cf.is_empty() and auto!="" and auto!="inp" and auto!="truyen" and auto!="cdui" and auto!="hd" and auto!="cu" and auto!="net" and boot_probe==false: cf={mode="skirmish",diff=int(OS.get_environment("DIFF")) if OS.has_environment("DIFF") else 1}
	if cf.is_empty() and Do.thu()>=0: cf={mode="mission",id=Do.thu()}
	if Net.back: Net.back=false; page="net"
	if Cdich.back: Cdich.back=false; page="cd"
	if Net.ask!="" and cf.is_empty(): page="net"; Cfg.v.ip=Net.ask; Net.ask=""; Net.act.call_deferred(self,"join")
	war=War.new(); war.g=self; add_child(war); state="play" if not cf.is_empty() else "menu"; war.start(cf); Do.m("war")
	if Do.thu()>=0: war.ai(0,2)
	if state=="play" and (Net.web() or touch or OS.has_environment("TACH")): hud.tach()
	if auto=="ft":
		var pb:=Probe.new(); add_child(pb)
		if boot_probe: pb.g=self; pb.s=sim; print("sau   ",pb.sum()); pb.ck("tai lai giong truoc",str(pb.sum())==Net.note); await get_tree().create_timer(6).timeout; print("chay tiep t=%.0f quan %d"%[sim.time,roster().size()]); get_tree().quit()
		else: pb.run(self)
	elif auto=="inp" and stage==1: _inp2()
	elif auto=="inp" and stage==2: _again()
	elif auto=="truyen": _truyen()
	elif auto=="cdui": _cdui()
	elif auto=="hd" and stage==1: _hd2()
	elif auto=="hd": _hd()
	elif auto=="cu": _cu()
	elif auto=="inp": get_tree().paused=true; _inp()
	elif auto=="net": _nett()
	elif auto=="quay": var ql:=Quay.new(); ql.g=self; add_child(ql)
	elif auto=="phim": var ph:=Phim.new(); ph.g=self; add_child(ph)
	elif auto=="trailer": var tl:=Trailer.new(); tl.g=self; add_child(tl)
	elif auto!="": _auto()
	else: get_tree().paused=state=="menu"
	process_mode=PROCESS_MODE_ALWAYS; for n in [sim,town,fx,works,war]: n.process_mode=PROCESS_MODE_PAUSABLE
static var veil:CanvasLayer; var going:=false
func go(b:Dictionary)->void:
	boot=b; quick=true
	if going: return
	going=true; get_tree().paused=false; Engine.time_scale=1; cover(b)
	if DisplayServer.get_name()!="headless": # cho man cho hien ra roi moi dung canh
		get_tree().paused=true
		for i in 2: await RenderingServer.frame_post_draw
		get_tree().paused=false
	get_tree().reload_current_scene()
func cover(b:Dictionary)->void: # man cho, song qua luc doi canh
	if DisplayServer.get_name()=="headless" or veil: return
	var s:="Đang dựng trận địa" if not b.is_empty() else "Đang về màn hình chính"
	if Net.web(): JavaScriptBridge.eval("window.vdbCho&&vdbCho('%s')"%s,true); return
	veil=CanvasLayer.new(); veil.layer=90; var r:=ColorRect.new(); r.color=Color(.055,.066,.074); r.set_anchors_preset(Control.PRESET_FULL_RECT); veil.add_child(r)
	var l:=Label.new(); l.text=s; l.add_theme_font_override("font",hud.st.fb); l.add_theme_font_size_override("font_size",30); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; veil.add_child(l); get_tree().root.add_child(veil)
func uncover()->void:
	if veil: veil.queue_free(); veil=null
	if Net.web(): JavaScriptBridge.eval("window.vdbCho&&vdbCho('')",true)
func _doi()->Array: return sim.squads.filter(func(s): return s.seat==sim.seat and not s.living().is_empty())+sim.vehs.filter(func(v): return v.seat==sim.seat and not v.dead and not v.auto and v.kind!="hmg")
func roster()->Array: # moi doi giu mot so tu dau toi cuoi; doi mat thi so do moi trao cho doi moi
	var R:=_doi(); var U:={}
	for q in R: if q.so>0 and not U.has(q.so): U[q.so]=q
	for q in R:
		if U.get(q.so)==q: continue
		var n:=1
		while U.has(n): n+=1
		q.so=n; U[n]=q
	R.sort_custom(func(a,b): return a.so<b.so); return R
var rt_:=-9999; var rp:=Vector2.ZERO # lan bam chuot phai truoc: bam hai lan thi chay thang
func held()->bool: return sel.size()>0 and sel[0].hold_fire
func describe()->String:
	if sel.size()>1: return "Đã chọn %d đội"%sel.size()
	var q=sel[0]; if q is Vehicle: return "%s · %s · %d%% · %s"%[q.name,sim.KIND[q.kind][0].to_lower(),int(q.hp/q.mhp*100),("đạn %d · "%q.ammo if q.kind in ["tank","sph"] else ("chở %d người · "%q.aboard() if q.cargo.size()>0 else ""))+q.why]
	if q.alive().is_empty(): return "%s · đang ngồi trên xe"%q.name
	var am:=0; for u in q.alive(): am+=int((u.mags<=1 and u.w!=3) or (u.w==3 and u.rock<=0))
	var c:={}; for u in q.alive(): c[u.why]=c.get(u.why,0)+1
	var b:=""; for k in c: if b=="" or c[k]>c[b]: b=k
	return "%s · %s · %d người · %s%s"%[q.name,sim.KIND[q.kind][0].to_lower()+(" "+Doi.RANK[q.sk].to_lower() if q.sk>0 else ""),q.alive().size(),b," · SẮP HẾT ĐẠN" if am*2>=q.alive().size() else ""]
var kf:=0
func _process(_d:float)->void: Do.khung(self); var _t:=Do.b(); _chay(_d); Do.e("main",_t)
func _chay(_d:float)->void:
	if kf<15: Do.frame(kf); kf+=1
	if kf==2: fx.lights[0][0].position=rig.focus+Vector3(0,3,0); fx.lights[0][0].omni_range=70 # bien dich san ban "co den no" luc con man cho, khoi khung o phat sung dau
	if kf==5: fx.lights[0][0].omni_range=22; uncover()
	rig.free=state=="play"; sel=sel.filter(func(q): return (q is Squad and not q.living().is_empty()) or (q is Vehicle and not q.dead))
	touch=Touch.on(); if touch: th.process()
	hover_b=pick_b(mouse) if state=="play" and not touch and (auto=="" or auto=="inp") else null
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
	var b=null; var bd:=42.0 if touch else 26.0
	for u in sim.units: if u.team!=sim.me and u.st==Unit.ALIVE and u.seen>0: var d:=hud.scr(u.pos+Vector3(0,.9,0)).distance_to(s); if d<bd: bd=d; b=u
	for v in sim.vehs: if v.team!=sim.me and not v.dead and v.seen>0: var d:=hud.scr(v.pos+Vector3(0,1,0)).distance_to(s)*.55; if d<bd: bd=d; b=v
	for v in sim.vehs: if sim.marks.has(v.id) and not v.dead and v.seen<=0 and v.pos.distance_to(sim.marks[v.id][0])<4: var d:=hud.scr(v.pos+Vector3(0,1,0)).distance_to(s)*.55; if d<bd: bd=d; b=v # phao da khoanh, chua doi cho
	return b
func pick_w(s:Vector2): # cong trinh dich duoi chuot
	var h:Vector3=rig.ground_at(s)
	for i in works.items:
		if i.team==sim.me or not i.done or i.v!=null or Works.K[i.k].l>0 and i.k!="wall": continue
		var r:float=maxf(Works.K[i.k].s.x,Works.K[i.k].s.y)*.5+1.0; if Vector2(h.x-i.p.x,h.z-i.p.z).length()<r or hud.scr(i.p+Vector3(0,1.6,0)).distance_to(s)<34: return i
	return null
func pick_v(s:Vector2): # xe cho linh cua ta
	var b=null; var bd:=34.0
	for v in sim.vehs: if v.seat==sim.seat and not v.dead and not v.auto and v.kind in ["apc","truck"]: var d:=hud.scr(v.pos+Vector3(0,1,0)).distance_to(s); if d<bd: bd=d; b=v
	return b
func order(p:Vector2,face:=Vector3.ZERO)->void:
	var e=pick_e(p); fx.ui("click",-6); var tv=pick_v(p) if face==Vector3.ZERO and mode=="" else null
	if tv and sel.any(func(q): return q is Squad):
		if not cmd(["board",ids(sel.filter(func(q): return q is Squad)),tv.id]): sim.say("Xe không đủ chỗ",null,Color(1,.6,.4))
		return
	if e and face==Vector3.ZERO: cmd(["atk",ids(sel),"u" if e is Unit else "v",e.id]); mode=""; return
	var bw=pick_w(p) if face==Vector3.ZERO else null
	if bw: cmd(["raze",ids(sel),bw.id]); mode=""; return
	var b=pick_b(p); var w:Vector3=b.center() if b else rig.ground_at(p); if b: var hp=rig.ground_at(p); w=Vector3(clampf(hp.x,b.x0+1,b.x0+b.nx*3-1),0,clampf(hp.z,b.z0+1,b.z0+b.nz*3-1))
	var now:=Time.get_ticks_msec(); var hai:bool=mode=="run" or face==Vector3.ZERO and now-rt_<380 and rp.distance_to(p)<(44 if touch else 20); rt_=now; rp=p
	cmd(["move",ids(sel),w,not hai,floor_ if b else -1,face]); mode=""; if hai: fx.ui("click",-3)
func ids(a:Array)->Array: return a.map(func(q): return [q is Squad,q.id])
func cmd(c:Array)->bool: # moi lenh cua nguoi choi di qua day, de choi mang gui di duoc
	if war.net and war.net.client(): war.net.send(c); return true
	return war.run(sim.seat,c)
func act(id:String,r:=Rect2())->void:
	fx.ui("click",-6); var a:=id.split(":"); if auto=="truyen": print("  bam ",id," tai ",mouse)
	match a[0]:
		"go" when a[1]=="camp": hud.st.deploy(int(a[2]))
		"ch": var c:=int(a[1]); page="chap"; hud.st.open(hud.st.first(c)); info=""
		"mi": page="chap"; hud.st.open(int(a[1])); info=""
		"doi": hud.st.pick_open(int(a[1])); page="doi"; info=""
		"ds": hud.st.pick_slot(int(a[1]))
		"dv": hud.st.pick_vet(int(a[1]))
		"da": hud.st.pick_open(hud.st.mi)
		"mp": mapk=a[1]
		"at": rig.tf=Vector3(float(a[1]),0,float(a[2]))
		"cd": hud.cd.act(a)
		"go": go({camp={mode="mission",id=int(a[2]) if a.size()>2 else 0},tut={mode="tutorial"},sk={mode="skirmish",diff=diff,map=mapk},hai={mode="hai",map=Net.mkey("")},load={mode="load",slot=a[2] if a.size()>2 else ""}}[a[1]])
		"pg": page=a[1]; info=""
		"bk": hud.bk.go(int(a[1]))
		"tutskip": if war.tut: war.tut.skip()
		"tutok": if war.tut: war.tut.know=true
		"df": diff=int(a[1])
		"upd": Upd.click(self)
		"quit":
			if Net.live: Net.live.bye()
			get_tree().quit()
		"menu":
			if war.net: war.net.bye(); war.net.close()
			Net.note=""
			go({})
		"resume": state="play"; page="main"; get_tree().paused=false
		"again": var a2:Dictionary=(cf if cf.get("mode","")!="load" else war.cf).duplicate(); a2.erase("foe"); go(a2)
		"save": sim.say("Đã lưu trận" if Store.save(self,a[1]) else "Không lưu được lúc này",null,Color(.7,.9,.7)); info="Đã lưu vào %s"%Store.label(a[1])
		"net":
			if a[1]=="cp": DisplayServer.clipboard_set(a[2]); info="Đã chép %s"%a[2]
			elif a[1]=="to": Cfg.v.ip=a[2]; war.net_act("join")
			elif a[1]=="link": DisplayServer.clipboard_set(Net.link(Net.live.code)); info="Đã chép đường dẫn. Dán gửi cho bạn bè."
			elif a[1]=="code": DisplayServer.clipboard_set(Net.live.code); info="Đã chép mã phòng"
			elif a[1]=="go" and Net.live: Net.live.begin_()
			elif a[1]=="pub":
				Cfg.v.pub=not Cfg.v.pub; Cfg.save()
				if Net.live and Net.live.rel: Net.live.pick(Net.live.map)
			elif a[1]=="re":
				if war.net.host: war.net.begin_()
				elif war.net.linked and not war.net.want: war.net.want=true; war.net.rpc_id(1,"again")
			else: war.net_act(a[1])
		"sl": dragsl=a[1]; slide(r)
		"tg": Cfg.v[a[1]]=not Cfg.v[a[1]]; Cfg.apply(self); Cfg.save()
		"op": Cfg.v[a[1]]=int(a[2]); Cfg.apply(self); Cfg.save()
		"key": bindk=a[1]
		"defkeys":
			for k in Cfg.ACTS: Cfg.keys[k[0]]=k[2]
			Cfg.save()
		"tab": tab=int(a[1])
		"b": mode="" if mode==id else id; th.open=false
		"tc": th.act(a[1])
		"ed": hud.type(a[1])
		"mpn": mapk=a[1]; if Net.live: Net.live.pick(a[1])
		"nm","nd":
			if a[0]=="nm":
				Net.coop=a[1]!="0"
				Net.camp=a[1]=="2"
				if Net.camp: Cdich.fix()
			else: Net.lvl=int(a[1])
			if Net.live and Net.live.host: Net.live.pick(Net.mkey(mapk))
		"gift": if not cmd(["gift"]): sim.say("Cần ít nhất 50 điểm để gửi",null,Color(1,.6,.4))
		"tw":
			if war.tw==null or sim.over>=0: return
			if Twist.AB[a[1]][1]: mode="" if mode==id else id
			elif war.co: mode=""; cmd(["tw",a[1],Vector3.ZERO])
			else: mode=""; war.tw.use(a[1])
		"sq":
			var R:=roster().filter(func(q): return q.so==int(a[1])); var i:=0
			if R.is_empty(): return
			if sel==[R[i]]: rig.tf=(R[i].center() if R[i] is Squad else R[i].pos)*Vector3(1,0,1)
			elif Input.is_key_pressed(KEY_SHIFT): sel.append(R[i])
			else: sel=[R[i]]
		"buy": if not cmd(["buy",a[1]]): sim.say("Chưa đủ điểm hoặc đã đủ quân",null,Color(1,.6,.4))
		"ord": key_order(a[1])
func slide(r:Rect2)->void: Cfg.v[dragsl]=snappedf(clampf((mouse.x-r.position.x)/r.size.x,0,1),.01)*(1.0 if dragsl!="cam" else 2.0); if dragsl=="scale": Cfg.v.scale=maxf(.5,Cfg.v.scale)
func key_order(o:String)->void:
	if sel.is_empty(): return
	match o:
		"run","fire": mode="" if mode==o else o
		"stop": cmd(["stop",ids(sel)])
		"hold": cmd(["hold",ids(sel),not held()])
		"retreat": cmd(["retreat",ids(sel)])
		"unload": if not cmd(["unload",ids(sel)]): sim.say("Chọn xe đang chở lính để cho xuống",null,Color(1,.6,.4))
func toggle_pause()->void:
	if war.net: page="main"; state="pause" if state=="play" else "play"; return # choi mang khong dung hinh
	if state=="play": state="pause"; page="main"; get_tree().paused=true
	elif state=="pause": state="play"; get_tree().paused=false
func _input(e:InputEvent)->void:
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		if auto=="" or auto=="cu" or auto=="hd": th.input(e)
		return
	if e is InputEventMouse:
		var emu:bool=e.device==InputEvent.DEVICE_ID_EMULATION
		if not emu and e is InputEventMouseButton and e.pressed and not OS.has_environment("TOUCH") and Time.get_ticks_msec()-Touch.last>1500: Touch.seen=false # trinh duyet gui them chuot gia sau moi cu cham
		if emu and state=="play" and sim.over<0 and not hud.miniR.has_point(e.position) and (e is InputEventMouseMotion or not e.pressed or not over_ui(e.position)): return # ngon tay tren chien truong do Touch lo
		mouse=e.position
	if auto!="" and auto!="inp" and auto!="truyen" and auto!="cdui" and auto!="hd" and auto!="cu": return
	if e is InputEventKey and e.pressed and not e.echo:
		var kc:int=e.physical_keycode
		if bindk!="":
			if kc!=KEY_ESCAPE and not (kc>=KEY_0 and kc<=KEY_9): Cfg.bind(bindk,kc)
			bindk=""; return
		if hud.typing(): return
		var ac:=Cfg.act(kc)
		if kc==KEY_ESCAPE:
			if mode!="": mode=""; bpress=false
			elif page=="help" and hud.bk.pg>=0: hud.bk.go(-1)
			elif page=="doi": page="chap"
			elif page=="chap": page="camp"
			elif page!="main" and (state!="play" or sim.over>=0): page="main"
			elif state!="menu": toggle_pause()
			return
		match ac:
			"full": Cfg.v.full=not Cfg.v.full; Cfg.apply(self); Cfg.save()
			"mute": AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0)); sim.say("Đã tắt tiếng" if AudioServer.is_bus_mute(0) else "Đã bật tiếng")
			"hide": shown=not shown
		if state!="play": return
		match ac:
			"rotl": rig.tyaw-=PI/2
			"rotr": rig.tyaw+=PI/2
			"up": if hover_b: floor_=mini(floor_+1,hover_b.fl-1)
			"down": floor_=maxi(0,floor_-1)
			"run","fire","stop","hold","retreat","unload": key_order(ac)
			"slow": if not war.net: Engine.time_scale=.35 if Engine.time_scale>.9 else 1.0
			"trench": mode="" if mode=="b:trench" else "b:trench"
			"build": tab=(tab+1)%4
			"ping": if war.co: cmd(["ping",(world_at(mouse) if not hud.miniR.has_point(mouse) else mini_at())*Vector3(1,0,1)])
			"save": act("save:nhanh")
			"load": if Store.has("nhanh") and not war.net: act("go:load:nhanh")
			"": if kc>=KEY_0 and kc<=KEY_9: var k:int=kc-KEY_0; act("sq:%d"%(k if k>0 else 10))
	if e is InputEventMouseButton:
		if e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var hb=hit(mouse)
			if hb!=null:
				if hb[2]: act(hb[1],hb[0])
				return
			if state!="play" or sim.over>=0: return
			if hud.miniR.has_point(mouse): mini_go(); return
			if hud.solid(mouse): return
			if mode.begins_with("b:"): bpress=true; ba=rig.ground_at(mouse); return
			if mode!="": mode_click(); return
			drag=true; d0=mouse
		elif not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			if hud.st.dg>0: hud.st.drop()
			elif dragsl!="": dragsl=""; Cfg.apply(self); Cfg.save()
			elif bpress: build_end(e.shift_pressed)
			elif drag: drag=false; select(e.shift_pressed)
		elif e.button_index==MOUSE_BUTTON_RIGHT and state=="play":
			if e.pressed:
				if mode!="": mode=""; bpress=false; return
				rdown=true; rs=mouse; r0=rig.ground_at(mouse)
			elif rdown:
				rdown=false; if sel.size()>0: order(rs,(rig.ground_at(mouse)-r0).normalized() if rs.distance_to(mouse)>22 else Vector3.ZERO)
				face_on=false
		elif e.pressed and state=="play" and e.button_index==MOUSE_BUTTON_WHEEL_UP: rig.tsize=maxf(13,rig.tsize*.87)
		elif e.pressed and state=="play" and e.button_index==MOUSE_BUTTON_WHEEL_DOWN: rig.tsize=minf(105,rig.tsize*1.15)
	if e is InputEventMouseMotion and dragsl!="":
		for b in hud.btn: if b[1]=="sl:"+dragsl: slide(b[0])
		if dragsl in ["vol","sfx","wind","ui"]: Cfg.apply(null)
	elif e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT and not drag and not bpress and state=="play" and hud.miniR.has_point(mouse): mini_go()
func hit(p:Vector2): # nut duoi con tro; ngon tay duoc phep lech mot chut
	for b in hud.btn: if b[0].has_point(p): return b
	if not touch: return null
	var o=null; var bd:=13.0
	for b in hud.btn: var d:float=p.distance_to(p.clamp(b[0].position,b[0].end)); if d<bd: bd=d; o=b
	return o
func over_ui(p:Vector2)->bool: return hud.miniR.has_point(p) or hud.solid(p) or hit(p)!=null
func build_end(more:bool)->void:
	if not bpress: return
	bpress=false; var k:=mode.substr(2); fx.ui("click",-6)
	if not cmd(["build",k,ba,rig.ground_at(mouse),ids(sel)]): sim.say("Không xây được: vướng, gần địch hoặc thiếu điểm",null,Color(1,.6,.4))
	if Works.K[k].l<=0 and not more or touch: mode=""
func mode_click()->void: # bam vao chien truong khi dang o mot che do lenh
	if mode.begins_with("tw:"):
		if war.tw and (cmd(["tw",mode.substr(3),rig.ground_at(mouse)]) if war.co else war.tw.use(mode.substr(3),rig.ground_at(mouse))): mode=""
	elif mode=="fire":
		if not sel.any(func(q): return q is Vehicle and q.kind!="truck"): sim.say("Lệnh bắn vào điểm chỉ dành cho xe có pháo và drone cảm tử",null,Color(1,.6,.4))
		else: cmd(["fire",ids(sel),world_at(mouse)])
		mode=""; fx.ui("click",-6)
	else: order(mouse)
func mini_at()->Vector3: var q:=(mouse-hud.miniR.position)/hud.miniR.size*192-Vector2(96,96); return Vector3(q.x,0,q.y)
func mini_go()->void: rig.tf=mini_at()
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
		if z[1]=="-": print("moc nv [%s] thang=%d"%[war.status(),sim.over]," %.0f ve %d/%d diem %d/%d quan %d/%d mat %s co %s that %.0fs khung %.0fms prof %s"%[sim.time,sim.tickets[0],sim.tickets[1],sim.pts[0],sim.pts[1],sim.pop(0),sim.pop(1),sim.lost,town.flags.map(func(f): return f.own),Time.get_ticks_msec()/1000.0,get_process_delta_time()/Engine.time_scale*1000,sim.prof]); continue
		if z[1].begins_with("!"): _cmd(z[1].substr(1)); continue
		if sim.over>=0: await _w(2.5)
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
	for q in sim.ais: print("AI%d "%q.t,q.log_," nhom ",q.groups.map(func(w): return w.st+w.f.name))
	var wk:={}; for i in works.items: var k:String="%d%s%s"%[i.team,i.k,"" if i.done else "?"]; wk[k]=wk.get(k,0)+1
	print("cong trinh ",wk," mat ",sim.lost)
	var kk:=[]; for o in sim.units+sim.vehs: if o.kills>0: kk.append([o.kills,o.team,o.sq.kind+str(o.w) if o is Unit else o.kind,o.pos.round(),"nha" if o is Unit and o.bld else ""])
	kk.sort_custom(func(m,n): return m[0]>n[0]); print("ha nhieu nhat ",kk.slice(0,8))
	var w:={}; for u in sim.units: if u.st==Unit.ALIVE: w[u.why]=w.get(u.why,0)+1
	print(w); get_tree().quit()
func _tl(p:Vector2)->Vector2: return get_viewport().get_final_transform()*p # toa do ve -> toa do cua so, cho chuot ao
func _click(p:Vector2,b:int,q:=Vector2.INF)->void:
	p=_tl(p); if q!=Vector2.INF: q=_tl(q)
	for dn in [true,false]:
		var e:=InputEventMouseButton.new(); e.button_index=b; e.pressed=dn; e.position=p if dn or q==Vector2.INF else q; e.global_position=e.position; var m:=InputEventMouseMotion.new(); m.position=e.position; m.global_position=e.position; Input.parse_input_event(m); await get_tree().create_timer(.12,true,false,true).timeout; Input.parse_input_event(e); await get_tree().create_timer(.12,true,false,true).timeout
func _key(k:int)->void:
	for dn in [true,false]: var e:=InputEventKey.new(); e.physical_keycode=k; e.keycode=k; e.pressed=dn; Input.parse_input_event(e); await get_tree().process_frame
func _snap(n:String)->void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOTD")+"/"+n+".png")
func _btn(id:String)->Vector2:
	for b in hud.btn: if b[1]==id: return b[0].get_center()
	return Vector2(-9,-9)
func _st(i:int,p:Vector2,dn:bool)->void: var e:=InputEventScreenTouch.new(); e.index=i; e.position=p; e.pressed=dn; Input.parse_input_event(e)
func _sd(i:int,a:Vector2,b:Vector2)->void: var e:=InputEventScreenDrag.new(); e.index=i; e.position=b; e.relative=b-a; Input.parse_input_event(e)
func _tap(p:Vector2,hold:=.08)->void: _st(0,p,true); await _w(hold); _st(0,p,false); await _w(.12)
func _drag(a:Vector2,b:Vector2)->void:
	_st(0,a,true); await get_tree().process_frame
	for i in 8: _sd(0,a.lerp(b,i/8.0),a.lerp(b,(i+1)/8.0)); await get_tree().process_frame
	_st(0,b,false); await _w(.12)
func _two(a:Vector2,b:Vector2,a1:Vector2,b1:Vector2)->void:
	_st(0,a,true); _st(1,b,true); await get_tree().process_frame
	for i in 8: _sd(0,a.lerp(a1,i/8.0),a.lerp(a1,(i+1)/8.0)); _sd(1,b.lerp(b1,i/8.0),b.lerp(b1,(i+1)/8.0)); await get_tree().process_frame
	_st(0,a1,false); _st(1,b1,false); await _w(.12)
func _cu()->void: # thu cam ung bang ngon tay ao
	if stage==0: stage=1; await _w(.6); await _tap(_btn("pg:net")); await _w(.5); print("trang ",page," cam ung ",touch); await _snap("c0"); await _tap(_btn("pg:main")); await _tap(_btn("pg:skir")); await _tap(_btn("go:sk")); return
	await _w(1.2); sim.pts[0]=2000; var q=roster()[0]; rig.tf=q.center(); rig.tsize=38; await _w(1.2); await _tap(hud.scr(q.center()+Vector3(0,4.2,0))); print("cham chon doi: ",sel==[q])
	var p0:=rig.tf; var gp:=rig.ground_at(Vector2(700,400)); await _drag(Vector2(700,400),Vector2(500,330)); var g2:=rig.ground_at(Vector2(500,330)); print("keo nhin quanh: ",p0.distance_to(rig.tf)>5," dat bam theo ngon tay lech %.2f"%gp.distance_to(g2)," khong ra lenh: ",q.order=="hold")
	var z:=rig.tsize; await _two(Vector2(500,400),Vector2(800,400),Vector2(620,400),Vector2(700,400)); print("chum tay thu nho: ",rig.tsize>z+5); await _two(Vector2(620,400),Vector2(700,400),Vector2(500,400),Vector2(800,400))
	var y:=rig.tyaw; var pw:=rig.ground_at(Vector2(860,420)); await _two(Vector2(520,400),Vector2(760,400),Vector2(560,300),Vector2(720,500)); print("xoay: ",snappedf((rig.tyaw-y)/PI*180,1)); await _w(.8); var sc:=hud.scr(pw); print("   diem ben phai chuyen toi ",sc.round()," (xoay theo chieu kim dong ho thi phai xuong duoi)"); rig.tyaw=y; await _w(.7)
	rig.tf=q.center(); rig.tsize=44; await _w(1); var d:=hud.scr(q.center())+Vector2(-120,-90); var w:=rig.ground_at(d); await _tap(d); await _w(.2); print("cham dat de di: ",q.order," ",snappedf(q.dest.distance_to(w),.1))
	_st(0,d+Vector2(60,-30),true); await _w(.6); _sd(0,d+Vector2(60,-30),d+Vector2(150,-30)); await _w(.2); print("giu: ",th.kind," huong ",face_on); await _snap("c1"); _st(0,d+Vector2(150,-30),false); await _w(.2)
	await _tap(_btn("tc:box")); await _drag(Vector2(200,200),Vector2(1000,600)); print("khung chon: ",sel.size()," tat khung ",not th.boxm); await _tap(_btn("tc:none")); print("bo chon: ",sel.size())
	await _tap(_btn("tc:buy")); var n:=squads_n(); await _tap(_btn("buy:rifle")); await _w(.2); print("mua: +",squads_n()-n); await _tap(_btn("tab:2")); await _w(.2); await _snap("c2"); await _tap(_btn("b:trench")); rig.tf=Vector3(16,0,58); await _w(.9); n=works.items.size(); await _drag(hud.scr(Vector3(12,0,58)),hud.scr(Vector3(23,0,54))); await _w(.2); print("ve hao: +",works.items.size()-n," che do '",mode,"'")
	sel=[sim.squads.filter(func(x): return x.kind=="eng" and x.team==0)[0]]; await _w(.2); await _snap("c3"); var ap=sim.vehs.filter(func(v): return v.kind=="apc" and v.team==0)[0]; sel=[sim.squads.filter(func(x): return x.kind=="mg" and x.team==0)[0]]; var mg=sel[0]; rig.tf=ap.pos; await _w(1); await _tap(hud.scr(ap.pos+Vector3(0,1,0)),.7); print("giu vao xe de len: ",mg.ride==ap)
	await _tap(hud.scr(ap.pos+Vector3(0,1,0))); print("cham xe de chon: ",sel==[ap]); await _tap(_btn("tc:pause")); await _w(.2); print("dung: ",state); await _snap("c4"); await _tap(_btn("resume")); await _w(.2); print("tiep: ",state); get_tree().quit()
func _hd()->void: # choi het huan luyen, chi lam dung nhung gi man hinh bao
	if stage>0: return
	stage=1; await _w(.6); await _snap("h_menu"); if touch: await _tap(_btn("go:tut")); return
	await _click(_btn("pg:help"),1); await _w(.4); await _snap("k0"); await _click(_btn("bk:5"),1); await _w(.2); await _snap("k1"); await _w(1.6); await _snap("k2"); print("trang sach ",hud.bk.pg); await _click(_btn("bk:6"),1); await _w(1.2); hud.bk.go(14); await _w(1); await _snap("k3"); hud.bk.go(1); await _w(1.5); await _snap("k4"); await _click(_btn("go:tut"),1)
func _hd2()->void:
	await _w(1.5); var T=war.tut; var last:=-1; var tries:=0; var T0:=Time.get_ticks_msec()
	if touch: print("CAM UNG")
	while sim.over<0 and Time.get_ticks_msec()-T0<110000:
		var D:Dictionary=T.now()
		if T.i!=last: print("  %5.1fs buoc %d %s"%[sim.time,T.i+1,D.say]); last=T.i; tries=0; await _w(.9); await _snap("h%02d"%T.i); continue
		if D.act=="wait" or D.get("ok",false): Engine.time_scale=2.5; await _w(.25); continue
		Engine.time_scale=1; tries+=1; if tries>9: print("KET o buoc ",T.i+1," ",D.say," ",D.act); break
		var P:=Vector2(-9,-9)
		if D.has("q") and D.q!=null: P=hud.scr((D.q.center() if D.q is Squad else D.q.pos)+Vector3(0,4.2 if D.q is Squad and D.act=="lmb" else (5.0 if D.act=="lmb" else 1.0),0))
		elif D.has("at"): P=hud.scr(D.at+Vector3(0,D.get("up",0.0),0))
		if D.has("b") and D.b!="ve": P=_btn(D.b)
		match D.act:
			"tap": await _tap(P)
			"hold": await _tap(P,.7)
			"pan": await _drag(Vector2(700,500),Vector2(400,420))
			"swipe": await _drag(P,hud.scr(D.to))
			"pinch": await _two(Vector2(500,450),Vector2(800,450),Vector2(600,450),Vector2(700,450))
			"wasd": var e:=InputEventKey.new(); e.physical_keycode=KEY_W; e.keycode=KEY_W; e.pressed=true; Input.parse_input_event(e); await _w(.7); e=e.duplicate(); e.pressed=false; Input.parse_input_event(e)
			"wheel": for z in 4: await _click(Vector2(640,400),4)
			"lmb": await _mv(P); await _click(P,1)
			"rmb": await _mv(P); await _click(P,2)
			"key": await _key(Cfg.keys[D.key])
			"ok": await _click(_btn("tutok"),1)
			"drag": var B:Vector2=hud.scr(D.to); await _mv(P); mouse=P; await _click(P,1,B)
		await _w(.35)
	Engine.time_scale=1; await _w(.6); await _snap("h99"); print("KET QUA buoc ",T.i,"/",T.N.size()," thang=",sim.over," da luu=",Cfg.v.tut," ",int((Time.get_ticks_msec()-T0)/1000),"s"); get_tree().quit()
func _dtest()->void: # trang chon doi: bam doi, bam tan binh, keo tha, doi cho
	var T=hud.st; var S:Array=T.slots(); await _click(_btn("ds:%d"%S[1]),1); await _w(.1); var id:int=-1
	for b in hud.btn: if b[1].begins_with("dv:") and int(b[1].substr(3))>0 and not T.lo.has(int(b[1].substr(3))): id=int(b[1].substr(3)); break
	if id<0: for b in hud.btn: if b[1].begins_with("dv:") and int(b[1].substr(3))>0 and T.lo[S[1]]!=int(b[1].substr(3)): id=int(b[1].substr(3)); break
	await _click(_btn("dv:%d"%id),1); await _w(.1); print("bam doi ",id," vao cho 2: ",T.lo[S[1]]==id," ",T.lo); await _snap("s5b")
	await _click(_btn("dv:-1"),1); await _w(.1); print("bam tan binh: ",T.lo[S[1]]==-1)
	var p:=_btn("dv:%d"%id); var q:=_btn("ds:%d"%S[0]); var e:=InputEventMouseButton.new(); e.button_index=1; e.pressed=true; e.position=p; e.global_position=p; await _mv(p); Input.parse_input_event(e); await _w(.1); await _mv(p.lerp(q,.6)); await _snap("s5c"); await _mv(q); e=e.duplicate(); e.pressed=false; e.position=q; e.global_position=q; Input.parse_input_event(e); await _w(.1); print("keo vao cho 1: ",T.lo[S[0]]==id," ",T.lo)
	await _click(_btn("ds:%d"%S[1]),1); await _w(.1); await _click(_btn("dv:%d"%id),1); await _w(.1); print("doi cho 1 sang 2: ",T.lo[S[1]]==id and T.lo.count(id)==1," ",T.lo); await _click(_btn("da:auto"),1); await _w(.1); print("may xep lai: ",T.lo==Doi.auto(T.mi))
func _w(x:float)->void: await get_tree().create_timer(x,true,false,true).timeout
func _mv(p:Vector2)->void: p=_tl(p); var m:=InputEventMouseMotion.new(); m.position=p; m.global_position=p; Input.parse_input_event(m); await _w(.15)
func _nett()->void: # hai ban chay tren cung may, chi nghe 127.0.0.1
	var h:=OS.get_environment("ROLE")=="host"; Cfg.v.ip=OS.get_environment("JOIN") if OS.has_environment("JOIN") else "127.0.0.1"
	if state=="menu" and stage==5: _netcd2(h); return
	if state=="menu":
		var wb:=OS.get_environment("SV"); Cfg.v.sv=wb; mapk=OS.get_environment("MAPK") if OS.has_environment("MAPK") else "bang"
		await _w(.5 if h else 3.0)
		if not h:
			for z in 25: Net.look(); await _w(.1)
			print("phong tim thay ",Net.rooms," web ",Net.wrooms.map(func(q): return [q.n,q.m])," tre ",Net.lobP)
			if wb!="": Cfg.v.ip=Net.wrooms[-1].c if Net.wrooms.size()>0 else "AAAAA"
		Net.act(self,("hostw" if wb!="" else "host") if h else "join"); print("mo mang ",Net.note.replace("\n"," ")," ma dai ",Net.find_code(Cfg.v.ip).length())
		if h:
			if DisplayServer.get_name()!="headless": page="net"; await _w(1); await _snap("p1")
			while Net.live and not Net.live.inlob: await _w(.1)
			await _w(.4); if DisplayServer.get_name()!="headless": await _snap("p2")
			print("khach vao phong cho: ",Net.live.pname); Net.live.pick(mapk); await _w(.3); Net.live.begin_()
		return
	var n=war.net; var W:=func(t:float): while is_inside_tree() and sim.time<t and sim.over<0: await get_tree().process_frame
	if war.co and Cdich.on(n.map): await _netcd(h,n); return
	if war.co: await _netco(h,n,W); return
	await W.call(3.0)
	if not h:
		print("khach: quan ",roster().size()," me ",sim.me); while roster().size()<7: await _w(.2)
		if not is_inside_tree(): return
		var q=roster()[0]; cmd(["move",ids([q]),Vector3(20,0,-30),true,-1,Vector3.ZERO]); cmd(["buy","rifle"]); var e=sim.squads.filter(func(x): return x.kind=="eng" and x.team==1)[0]; cmd(["build","trench",Vector3(12,0,-56),Vector3(22,0,-52),ids([e])])
		n.send(["buy","khong_co"]); n.send(["move",5,"x"]); n.send(["xoa"]); n.send([])
	else: war.ai(0,2)
	await W.call(22.0)
	if not is_inside_tree(): return
	rig.tf=Vector3(20,0,-50); await _w(1.2); if DisplayServer.get_name()!="headless": await _snap("n1")
	for t in [32.0,46.0]:
		await W.call(t)
		if not is_inside_tree(): return
		print("t%.0f %s "%[t,"CHU  " if h else "KHACH"]," linh ",sim.units.filter(func(u): return u.st!=Unit.DEAD).size()," doi ",sim.squads.size()," xe ",sim.vehs.filter(func(v): return not v.dead).size()," works ",works.items.size(),"/",works.items.filter(func(i): return i.done).size()," nha ",town.blds.map(func(b): return Array(b.top).reduce(func(a,b2): return a+b2,0)).reduce(func(a,b2): return a+b2,0)," o thung ",town.blds.map(func(b): return b.pan.values().filter(func(p): return p[0]==9).size()).reduce(func(a,b2): return a+b2,0)," do vat ",town.props.filter(func(p): return p.hp<=0).size()," co ",town.flags.map(func(f): return f.own)," ve ",sim.tickets.map(func(x): return int(x))," diem ",int(sim.pts[1])," KB/s %.1f"%((n.bytes if h else n.got)/1024.0/maxf(1,sim.time)))
		var L:=[]; for u in sim.units: if u.st==Unit.ALIVE and u.id%9==0: L.append("%d:%.0f,%.0f"%[u.id,u.pos.x,u.pos.z])
		print("   vi tri "," ".join(L))
	if DisplayServer.get_name()!="headless": var hot=sim.units.filter(func(u): return u.st==Unit.ALIVE and u.team==0 and u.seen>0); if hot.size()>0: rig.tf=hot[0].pos*Vector3(1,0,1); await _w(1.0); await _snap("n2")
	if h: await _w(2.0); sim.tickets[0]=0; await _w(2.0)
	else:
		await W.call(999.0)
		if not is_inside_tree(): return
		await _w(.3); print("khach thay ket thuc: over=",sim.over," me ",sim.me); await _snap("n3")
	get_tree().quit()
func _sum()->String: # tom tat de so hai may
	var f:=func(n): return "%d/%d/%d"%[sim.pop(n),sim.squads.filter(func(q): return q.seat==n and not q.living().is_empty()).size(),sim.vehs.filter(func(v): return v.seat==n and not v.dead).size()]
	return "t%.0f ghe %s diem %s ve %s co %s ct %d ke chet %d"%[sim.time,range(4).map(f),sim.pts.map(func(x): return int(x)),sim.tickets.map(func(x): return int(x)),town.flags.map(func(q): return q.own),works.items.size(),sim.units.filter(func(u): return u.st==Unit.DEAD).size()]
func _netcd(h:bool,n)->void: # chien dich qua mang: nut rieng, ket thuc, ve ban do, tran sau
	var R:=func(s:String): print("CHU   " if h else "KHACH ",s," | ",_sum()," | ",war.M.n," xong ",war.done," ",war.status()," nut ",war.tw.x.ab," thuc ",war.tw.x.awake," cap ",sim.squads.map(func(q): return q.sk))
	var t0:=Time.get_ticks_msec(); while Time.get_ticks_msec()-t0<12000: await get_tree().process_frame
	if stage==6: # tran thu hai: chi can vao duoc va dung quan cu
		R.call("tran hai"); await _w(3); get_tree().quit(); return
	R.call("dau"); print("ghe ",sim.seat," quan minh ",roster().map(func(q): return q.name)," muc tieu tren ban do ",war.aims().size())
	if not h and stage==0 and OS.has_environment("VANG"): stage=1; print("khach tu ngat mang"); n._left(n.other); n.peer.close(); n.ct=float(OS.get_environment("VANG")); return
	if h and OS.has_environment("VANG"):
		var tv:=sim.time; while sim.time<tv+60 and not (n.rejoin>1 and n.ready_): await _w(.5); if int(sim.time)%6==0: print("  t%.0f may thay %s xe cua khach %d"%[sim.time,sim.ais.any(func(a): return a.n==2),sim.vehs.filter(func(v): return v.seat==2 and v.kind=="truck").size()])
	if not h: cmd(["tw","open",Vector3.ZERO]); await _w(1.5); print("khach no sung -> ",war.tw.x.awake); cmd(["retreat",ids(roster().slice(0,1))]); await _w(1.5); print("khoi thay o khach ",sim.smokes.size())
	else: await _w(4)
	R.call("giua")
	if h: await _w(3); print("khoi o chu ",sim.smokes.size()); war.end(0); await _w(4); print("ket qua ",Cdich.rep," cho thuong ",Cdich.S().pend); stage=5; act("cd:ve")
	else:
		var a:=0; while sim.over<0 and a<400: a+=1; await _w(.1)
		await _w(2); print("khach thay het tran ",sim.over," ",Cdich.rep," so doi ",Cdich.S().r2.size()); stage=5
func _netcd2(h:bool)->void:
	await _w(3.0); var L=Net.live; print("CHU   " if h else "KHACH ","ve phong: trang ",page," noi ",L!=null and L.linked," ban do ",L.map if L else ""," cho thuong ",Cdich.S().pend," da chiem ",Cdich.S().own," quan ",Cdich.S().r0.size(),"/",Cdich.S().r2.size())
	if DisplayServer.get_name()!="headless": await _snap("q1")
	if h: act("cd:w:"+Cdich.opts()[0]); await _w(2)
	else: await _w(3.5)
	print("CHU   " if h else "KHACH ","sau thuong: map ",L.map," cho ",Cdich.S().pend," pw ",Cdich.S().pw," quan ",Cdich.S().r2.map(func(q): return q.n)); stage=6
	if DisplayServer.get_name()!="headless": await _snap("q2")
	if h: await _w(3); act("net:go")
	await _w(25); print("khong vao tran hai"); get_tree().quit()
func _netco(h:bool,n,W:Callable)->void: # hai nguoi chong hai may
	await W.call(3.0); var R:=func(s:String): print("CHU   " if h else "KHACH ",s," | ",_sum())
	if h: war.ai(0,1); print("may dich ",sim.ais.map(func(a): return [a.n,a.cm,a.lv]))
	else:
		while roster().size()<4: await _w(.2)
		if not is_inside_tree(): return
		var q=roster()[0]; var c0:Vector3=q.center(); var p0:float=sim.pts[0]; var n0:=roster().size(); print("ghe ",sim.seat," quan ",roster().map(func(x): return x.name))
		cmd(["move",ids([q]),Vector3(56,0,30),false,-1,Vector3.ZERO]); cmd(["buy","rifle"]); cmd(["build","trench",Vector3(48,0,56),Vector3(56,0,56),ids(roster().filter(func(x): return x is Squad and x.kind=="eng"))]); cmd(["ping",Vector3(0,0,0)])
		var al=sim.squads.filter(func(x): return x.seat==0)[0]; cmd(["move",[[true,al.id]],Vector3(-80,0,60),false,-1,Vector3.ZERO]); await _w(3.0)
		print("lenh: di duoc ",c0.distance_to(q.center())>3," mua duoc ",roster().size()>n0," hao ",works.items.filter(func(i): return i.k=="trench" and i.seat==2).size()," danh dau ",sim.pings.size()," khong dieu duoc quan ban ",al.dest.distance_to(Vector3(-80,0,60))>5)
		p0=sim.pts[0]; var p2:float=sim.pts[2]; cmd(["gift"]); await _w(1.0); print("gui diem: ",int(p2)," -> ",int(sim.pts[2])," ban ",int(p0)," -> ",int(sim.pts[0]))
		for i in 60: cmd(["buy","rifle"])
		await _w(1.0); print("mua lien tuc: quan ",sim.pop(2)," gioi han ",sim.limit)
	await W.call(24.0); R.call("truoc"); rig.tf=Vector3(54,0,34) if not h else Vector3(-54,0,34); await _w(1.0)
	if DisplayServer.get_name()!="headless": await _snap("h1" if h else "k1")
	if not h and stage==0: stage=1; print("khach tu ngat mang"); n._left(n.other); n.peer.close(); n.ct=float(OS.get_environment("VANG")) if OS.has_environment("VANG") else 14.0; return
	if h:
		var was:=false; var t0:=sim.time
		while is_inside_tree() and sim.over<0 and sim.time<t0+45:
			if not was and sim.ais.any(func(a): return a.n==2): was=true; print("may giu quan thay luc ",int(sim.time)," | ",war.net.status())
			if was and not sim.ais.any(func(a): return a.n==2): print("ban quay lai luc ",int(sim.time)); break
			await get_tree().process_frame
		await _w(6.0); R.call("sau"); await _w(1.0); sim.tickets[1]=0; await _w(3.0)
	else:
		await _w(6.0); R.call("sau")
		if DisplayServer.get_name()!="headless": await _snap("k2")
		while is_inside_tree() and sim.over<0: await _w(.1)
		if not is_inside_tree(): return
		await _w(.3); print("khach thay ket thuc over=",sim.over," thang ",sim.over==sim.me); if DisplayServer.get_name()!="headless": await _snap("k3")
	get_tree().quit()
func _inp()->void: # menu
	await _w(.6); await _snap("m0")
	for q in [["pg:camp","m1"],["pg:skir","m2"],["pg:load","m3"],["pg:net","m4"],["pg:help","m5"]]: await _click(_btn(q[0]),1); await _w(.15); await _snap(q[1]); print(q[0]," -> ",page); await _click(_btn("pg:main"),1)
	await _click(_btn("pg:net"),1); await _w(.2); await _click(_btn("net:host"),1); await _w(.3); await _snap("m9"); print("tao phong: ",Net.live!=null and Net.live.host," so dia chi ",Net.addrs().map(func(a): return a[1])); await _click(_btn("net:stop"),1); await _w(.2); print("huy phong: ",Net.live==null); await _click(_btn("pg:main"),1)
	print("nhan dia chi: ",[Net.parse("100.101.2.3"),Net.parse(" 26.1.2.3:24555 "),Net.parse("may-ban"),Net.parse("a b"),Net.parse("1.2.3.4:x"),Net.parse("")]," ",[Net.label("100.100.1.1","x"),Net.label("26.1.1.1","x"),Net.label("10.147.1.1","ZeroTier One"),Net.label("169.254.1.1","x"),Net.label("172.20.0.1","vEthernet (WSL)"),Net.label("100.10.1.1","Eth")])
	await _click(_btn("pg:set"),1); await _w(.1); var r:=Rect2(); for b in hud.btn: if b[1]=="sl:sfx": r=b[0]
	await _click(r.position+Vector2(r.size.x*.9,8),1,r.position+Vector2(r.size.x*.3,8)); print("thanh keo sfx=",Cfg.v.sfx); await _click(_btn("op:shadow:0"),1); print("bong do=",Cfg.v.shadow); await _click(_btn("op:shadow:2"),1)
	await _click(_btn("key:run"),1); await _w(.1); await _key(KEY_J); print("phim chay thang=",Cfg.key("run")); await _snap("m6"); await _click(_btn("defkeys"),1); print("mac dinh=",Cfg.key("run")); await _click(_btn("pg:main"),1)
	await _click(_btn("pg:skir"),1); await _click(_btn("df:2"),1); stage=1; await _click(_btn("go:sk"),1)
func _inp2()->void:
	await _w(1); print("vao tran: ",state," do kho ",cf," quan ",roster().size()); sim.pts[0]=2000
	var q=roster()[0]; await _click(hud.scr(q.center()+Vector3(0,4.2,0)),1); print("chon linh: ",sel.map(func(x): return x.name))
	var b:Building=town.blds[2]; rig.tf=b.center(); rig.tsize=34; await _w(1.5); var at:=hud.scr(b.center()+Vector3(0,3,0)); await _mv(at); await _key(KEY_R); await _key(KEY_R); await _click(at,2); print("vao nha: ",town.bld_at(q.dest)==b," tang ",floor_)
	rig.tf=Vector3(20,0,62); rig.tsize=40; await _w(1.5); await _key(KEY_1); sel=[sim.squads.filter(func(x): return x.kind=="eng" and x.team==0)[0]]; await _click(_btn("tab:2"),1); await _click(_btn("b:trench"),1); print("che do ",mode)
	var A:=hud.scr(Vector3(12,0,58)); var B:=hud.scr(Vector3(23,0,54)); mouse=A; await _mv(A); bpress=true; ba=Vector3(12,0,58); await _mv(B); await _w(.2); await _snap("i1"); bpress=false; var n:=works.items.size(); await _click(A,1,B); print("dat hao: +",works.items.size()-n); await _click(A,2); print("thoat che do: '",mode,"'")
	await _click(_btn("b:nest"),1); await _click(hud.scr(Vector3(27,0,62)),1); print("dat u sung: ",works.items.any(func(i): return i.k=="nest"))
	var ap=sim.vehs.filter(func(v): return v.kind=="apc" and v.team==0)[0]; sel=[sim.squads.filter(func(x): return x.kind=="mg" and x.team==0)[0]]; rig.tf=ap.pos; await _w(1.2); await _click(hud.scr(ap.pos+Vector3(0,1,0)),2); print("ra lenh len xe: ",sel[0].ride==ap)
	n=squads_n(); await _click(_btn("tab:0"),1); await _click(_btn("buy:rifle"),1); await _click(_btn("tab:1"),1); await _w(.1); await _click(_btn("buy:sph"),1); await _click(_btn("buy:drone"),1); print("mua: doi +",squads_n()-n," xe ",sim.vehs.filter(func(v): return v.team==0).map(func(v): return v.kind))
	Engine.time_scale=3; rig.tf=Vector3(20,0,60); await get_tree().create_timer(36).timeout; Engine.time_scale=1; await _w(.4); await _snap("i2"); print("cong trinh xong: ",works.items.filter(func(i): return i.done).map(func(i): return i.k)," tren xe ",ap.aboard())
	sel=[ap]; await _w(.1); await _click(_btn("ord:unload"),1); await _w(2.5); print("xuong xe con ",ap.aboard())
	await _key(KEY_F5); print("luu nhanh ",Store.has("nhanh")); await _click(Vector2(250,240),1,Vector2(1000,600)); print("keo khung: ",sel.size()); mode=""; await _key(KEY_ESCAPE); await _w(.1); print("esc: ",state); await _snap("i3"); await _click(_btn("pg:set"),1); await _w(.1); await _snap("i4"); await _click(_btn("pg:main"),1); await _click(_btn("resume"),1); print("tiep tuc: ",state)
	sim.tickets[1]=0; await _w(.5); await _snap("i5"); stage=2; await _click(_btn("again"),1)
func _cdui()->void: # chup cac trang cua chien dich
	if stage==0:
		get_tree().paused=true; Cfg.v.cd=Cdich.fresh(); await _w(.5); await _snap("g0"); await _click(_btn("pg:cd"),1); await _w(1.0); await _snap("g1"); print("trang ",page," vung ",Cdich.sel)
		var Q:=func(L:Array): return L.map(func(q): return {n=q[1],k=q[0],xp=float(q[2]),kl=3,tr=1})
		Cfg.v.cd={own=[0,1,2],r0=Q.call([["rifle","Sói Xám",210],["mg","Ưng Lửa",70],["at","Báo Bạc",460],["tank","Tăng Thép",65]]),r2=Q.call([["rifle","Gấu Đêm",90],["eng","Cáo Sương",10],["apc","BTR Gió",220]]),pw={diem=1,phao=1},pend=2,d=1,win=3,lost=1,end=false}
		await _w(.4); await _snap("g2"); await _click(_btn("cd:w:xe"),1); await _w(.3); print("thuong ",Cfg.v.cd.r0.map(func(q): return q.n)," cho ",Cfg.v.cd.pend," chon ",Cdich.sel)
		await _click(hud.cd.pt(5),1); await _w(.3); print("bam vung 5 -> ",Cdich.sel); await _snap("g3"); await _click(_btn("cd:moi"),1); await _w(.5); await _snap("g4"); print("trang ",page," ",Net.mkey("")); await _click(_btn("pg:cd"),1); await _w(.2)
		await _click(hud.cd.pt(4),1); await _w(.2); stage=1; Cfg.v.cd.d=0; await _click(_btn("cd:go"),1); await _w(6); print("khong nap duoc"); get_tree().quit()
	elif stage==1:
		await _w(5.0); print("vao tran ",war.cf," quan ",roster().size()," cuu binh ",sim.squads.filter(func(q): return q.rid==1).map(func(q): return q.name)); await _snap("g5"); await _w(3); await _snap("g6")
		stage=2; war.end(0); await _w(2.0); await _snap("g7"); print(Cdich.rep); await _click(_btn("cd:ve"),1); await _w(6); print("khong ve duoc"); get_tree().quit()
	else: await _w(1.2); await _snap("g8"); print("ve trang ",page," cho thuong ",Cdich.S().pend," quan ",Cdich.S().r0.size(),"/",Cdich.S().r2.size()); get_tree().quit()
func _truyen()->void: # thu giao dien cot truyen bang chuot ao
	if OS.has_environment("SAU"): # chuong VI, vao thang tu tien trinh da xong 25 phan cu
		if stage==0:
			get_tree().paused=true; Cfg.v.camp=25; await _w(.5); await _click(_btn("pg:camp"),1); await _mv(Vector2(5,5)); await _w(2.0); await _snap("s1"); await _click(_btn("ch:5"),1); await _w(2.2); await _snap("s4"); print("trang chuong: ",page," phan ",hud.st.mi)
			stage=1; await _click(_btn("doi:25"),1); await _w(.8); await _snap("s5a"); await _click(_btn("go:camp:25"),1); await _w(8); print("khong nap duoc"); get_tree().quit()
		else:
			print("vao tran: ",war.cf," vung ",Biome.cur," ",state); await _w(7); await _snap("s7"); war.cf.id=29; war.M=Story.M[29]; sim.lost=[20,90]; war.end(0); await _w(3.6); await _snap("s10"); print("camp ",Cfg.v.camp," tong ",Story.total()); page="camp"; get_tree().paused=true; await _w(1.5); await _snap("s12"); get_tree().quit()
		return
	if stage==0:
		get_tree().paused=true; Cfg.v.camp=int(OS.get_environment("N")) if OS.has_environment("N") else 7; Cfg.v.star={0:3,1:2,2:3,3:1,4:2,5:3}; await _w(.5); await _snap("s0"); await _click(_btn("pg:camp"),1); await _w(1.2); await _snap("s1")
		await _mv(_btn("ch:0")+Vector2(10,0)); await _w(1.2); await _snap("s2"); await _mv(_btn("ch:3")); await _w(1.2); await _snap("s3"); var pc:=page; await _click(_btn("ch:3"),1); print("chuong khoa bam khong vao: ",page==pc)
		await _mv(Vector2(5,5)); await _w(1); await _click(_btn("ch:1"),1); await _w(2.2); await _snap("s4"); print("trang chuong: ",page," phan ",hud.st.mi); await _click(_btn("mi:5"),1); await _w(1.6); await _snap("s5"); print("chon phan: ",hud.st.mi)
		stage=1; await _click(_btn("doi:5"),1); await _w(.8); await _snap("s5a"); print("trang doi: ",page," ",hud.st.lo); await _dtest(); await _click(_btn("go:camp:5"),1); await _w(.2); await _snap("s6"); await _w(5); print("khong nap duoc"); get_tree().quit()
	else:
		print("vao tran: ",war.cf," vung ",Biome.cur," ",state); await _w(.25); await _snap("s7"); await _w(2.2); await _snap("s8"); await _w(2.6); await _snap("s9"); sim.lost=[4,21]; war.end(0); await _w(3.4); await _snap("s10")
		await _click(_btn("mi:6"),1); await _w(1.5); await _snap("s11"); print("sang phan sau: ",page," ",hud.st.mi); page="main"; war.cf.id=9; hud.st.endT=-1; war.M=Story.M[9]; await _w(3); await _snap("s12"); sim.over=1; hud.st.endT=-1; await _w(2); await _snap("s13"); get_tree().quit()
func _again()->void: # dem vat can trong khong gian vat ly: phai bang so da dang ky
	for i in 30: await get_tree().process_frame
	var n:=0; var q:=PhysicsShapeQueryParameters3D.new(); var s:=BoxShape3D.new(); s.size=Vector3(400,60,400); q.shape=s; var ids:={}
	for h in sim.spc.intersect_shape(q,20000): ids[h.rid]=1
	for k in ids: n+=int(not town.bodies.has(k))
	print("danh lai: ",state," over=",sim.over," time=%.1f"%sim.time," vat can ",ids.size()," sot lai ",n," quan ",roster().size()); await _snap("i6"); get_tree().quit()
func squads_n()->int: return sim.squads.size()
func valid_b(u)->bool: return u.tgt!=null and u.burst>0
func _cmd(c:String)->void:
	var a:=c.split(","); var R:=roster()
	match a[0]:
		"k": key_order(a[1])
		"sel": sel=[] if a[1]=="-" else ([R[int(a[1])]] if a[1]!="all" else R)
		"go": sim.order_move(sel,Vector3(float(a[1]),0,float(a[2])),a.size()>3 and a[3]=="1",int(a[4]) if a.size()>4 else -1)
		"fire": for q in sel: if q is Vehicle: q.gp=Vector3(float(a[1]),float(a[2]),float(a[3]))
		"fpvm": # tat ca drone cam tu danh vao phao da khoanh, bam dung nhu nguoi choi (pick_e)
			var F:=sim.vehs.filter(func(v): return v.kind=="fpv" and v.team==0 and not v.dead); print("danh dau ",sim.marks.size()," cam tu ",F.size())
			for id in sim.marks: rig.tf=sim.marks[id][0]; rig.focus=rig.tf; rig.apply(); var e=pick_e(hud.scr(sim.marks[id][0]+Vector3(0,1,0))); print("  nham trung ",e.kind+str(int(e.hp)) if e is Vehicle else "truot"," lo=",e.seen>0 if e else false); if e: cmd(["atk",ids(F),"v",e.id]); break
		"raze": for i in works.items: if i.k=="hq" and i.team==1: rig.tf=i.p; rig.focus=i.p; rig.apply(); var e=pick_w(hud.scr(i.p)); print("bam trung ",e!=null); if e: order(hud.scr(i.p))
		"ket": war.end(int(a[1]),"Địch giữ điểm A quá 40 giây.",War.TIP.giu)
		"sou": sel=roster().filter(func(q): return q.kind==a[1]); print("chon ",a[1]," ",sel.size())
		"thu":
			for q in sel: print("t=%.0f %s con %d tai %s lenh %s vi %s raze %s"%[sim.time,q.kind,q.alive().size() if q is Squad else int(q.hp),(q.center() if q is Squad else q.pos).round(),q.order,(q.alive()[0].why if q is Squad and q.alive().size()>0 else ""),sim.raze.has(q)]," ",q.alive().map(func(u): return [u.w,u.rock,snappedf(u.cd,.1),snappedf(u.rel,.1),snappedf(u.supp,.1)]) if q is Squad else "")
		"nohud": shown=not shown
		"tw": war.tw.x.ab[a[1]]=maxi(1,war.tw.x.ab.get(a[1],0)); print("dung ",a[1]," ",war.tw.use(a[1],Vector3(float(a[2]),0,float(a[3])) if a.size()>3 else Vector3.INF))
		"conv":
			var tr:=war.marked(0); print("doan xe di, con ",tr.size()," o ",tr.map(func(v): return [v.pos.round(),int(v.hp)])); 
			if war.tw.id==6: war.tw.use("south")
			else: war.run(0,["move",ids(tr),war.dest(),false,-1,Vector3.ZERO])
		"truck": var v=sim.spawn(1,"truck",Vector3(float(a[1]),0,float(a[2]))); v.auto=true; v.path=town.vpath(v.pos,Vector3(float(a[3]),0,float(a[4]))); v.order="move"
		"wipev": for v in sim.vehs.duplicate(): if v.team==1: sim.hurt_v(v,99999,v.pos,null)
		"wipe": for u in sim.units: if u.team==1 and u.st<=Unit.DOWN: u.st=Unit.DEAD
		"hq": for i in works.items: if i.k=="hq" and i.team==1: print("t=%.0f so chi huy %d/%d ket qua %d"%[sim.time,i.hp,i.mhp,sim.over])
		"bar": var z=sim.ais[0]; z.bars.append([Vector3(float(a[1]),0,float(a[2])),sim.time+7]); z.act_("Pháo địch đang lấy phần tử: rời khỏi vòng đỏ!",Vector3(float(a[1]),0,float(a[2]))); war.speak(z.cm,Tuong.T[z.cm].say[0])
		"full": # day tieu doan, mo trang chon doi
			for i in 15: var kk:String=(Doi.INF+Doi.VEH)[i%6]; Doi._new(kk,[20,90,250,700][i%4],Doi.name(kk,[]),i)
			Doi.data().r.resize(15); sim.over=1; page="doi"; hud.st.pick_open(int(a[1])); if a.size()>2: hud.st.sl=int(a[2])
		"buy": print("mua ",a[1]," ",cmd(["buy",a[1]]))
		"kill": for v in sim.vehs: if v.kind==a[1] and not v.dead: v.hp=0; break
		"cam": rig.tf=Vector3(float(a[1]),0,float(a[2])); rig.focus=rig.tf; rig.tsize=float(a[3]); rig.size=rig.tsize
		"boom": sim.explode(Vector3(float(a[1]),float(a[2]),float(a[3])),"shell",null)
