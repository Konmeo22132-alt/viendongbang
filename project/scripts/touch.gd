class_name Touch
# Dieu khien cam ung. Cham: chon hoac ra lenh. Giu: luon la ra lenh, keo them de chon huong. Mot ngon keo: nhin quanh. Hai ngon: phong to, xoay.
static var seen:=false; static var last:=-9999
const HOLD:=.42; const SLOP:=16.0
var g; var f:={}; var kind:=""; var t0:=0.0; var boxm:=false; var open:=false; var d2:=0.0; var a2:=0.0; var m2:=Vector2.ZERO; var acc:=0.0; var one:=-1
static func boot()->void:
	seen=OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_environment("TOUCH")
	if Net.web(): seen=seen or bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches",true))
static func on()->bool: return Cfg.v.touch==1 or (Cfg.v.touch==0 and seen)
func playing()->bool: return g.state=="play" and g.sim.over<0
func now()->float: return Time.get_ticks_msec()*.001
func free_()->Array: return f.keys().filter(func(k): return not f[k].ui)
func input(e:InputEvent)->void:
	seen=true; last=Time.get_ticks_msec()
	if e is InputEventScreenTouch and e.pressed:
		f[e.index]={p=e.position,p0=e.position,ui=not playing() or g.over_ui(e.position)}; var F:=free_()
		if f[e.index].ui: return
		if F.size()==1:
			one=e.index; t0=now(); kind=""; g.mouse=e.position
			if g.mode.begins_with("b:"): kind="build"; g.ba=g.rig.ground_at(e.position); g.bpress=true
			elif boxm: kind="box"; g.drag=true; g.d0=e.position
		elif F.size()==2: cancel(); kind="two"; _two(F)
	elif e is InputEventScreenTouch:
		if not f.has(e.index): return
		var u:Dictionary=f[e.index]; f.erase(e.index)
		if u.ui: return
		if e.index==one and playing() and not e.canceled:
			g.mouse=e.position
			match kind:
				"": tap(e.position)
				"hold": g.rdown=false; g.face_on=false; if g.sel.size()>0: g.order(g.rs,(g.rig.ground_at(e.position)-g.r0).normalized() if g.rs.distance_to(e.position)>28 else Vector3.ZERO)
				"build": g.build_end(false)
				"box": g.drag=false; g.select(false); boxm=false
		else: cancel()
		if kind!="two" or free_().is_empty(): kind="" if free_().is_empty() else "dead"
		if kind=="two": kind="dead"
		one=-1
	elif e is InputEventScreenDrag and f.has(e.index):
		var u:Dictionary=f[e.index]; var o:Vector2=u.p; u.p=e.position
		if u.ui: return
		if e.index==one: g.mouse=e.position
		if kind=="" and e.index==one and u.p0.distance_to(e.position)>SLOP: kind="pan"; o=u.p0
		if kind=="pan" and e.index==one: pan(o,e.position)
		elif kind=="two": _pinch()
func cancel()->void: g.bpress=false; g.drag=false; g.rdown=false; g.face_on=false
func reset()->void: f.clear(); kind=""; one=-1; cancel()
func pan(a:Vector2,b:Vector2)->void:
	var R:Rig=g.rig; var v:=(R.ground_at(a)-R.ground_at(b))*Vector3(1,0,1); var o:=R.tf; R.tf+=v; R.tf.x=clampf(R.tf.x,-92,92); R.tf.z=clampf(R.tf.z,-92,92); R.focus+=R.tf-o
func _two(F:Array)->void: var a:Vector2=f[F[0]].p; var b:Vector2=f[F[1]].p; d2=maxf(20,a.distance_to(b)); a2=(b-a).angle(); m2=(a+b)*.5; acc=0
func _pinch()->void:
	var F:=free_(); if F.size()<2: return
	var a:Vector2=f[F[0]].p; var b:Vector2=f[F[1]].p; var d:=maxf(20,a.distance_to(b)); var an:=(b-a).angle(); var m:=(a+b)*.5; var R:Rig=g.rig
	R.tsize=clampf(R.tsize*d2/d,13,105); R.size=R.tsize; pan(m2,m); acc+=angle_difference(a2,an)
	if absf(acc)>.65: R.tyaw+=signf(acc)*PI/2; acc=-signf(acc)*.5; Input.vibrate_handheld(20)
	d2=d; a2=an; m2=m
func process()->void:
	if not playing() and f.size()>0 and kind!="": reset()
	if kind=="" and one>=0 and f.has(one) and now()-t0>HOLD and g.sel.size()>0 and g.mode=="": kind="hold"; g.rdown=true; g.rs=f[one].p0; g.r0=g.rig.ground_at(g.rs); Input.vibrate_handheld(35)
func own(p:Vector2):
	var b=null; var bd:=40.0
	for q in g.roster():
		var L:=[g.hud.scr((q.center() if q is Squad else q.pos)+Vector3(0,4.2 if q is Squad else 5.0,0))]
		if q is Squad:
			for u in q.alive(): L.append(g.hud.scr(u.pos+Vector3(0,.9,0)))
		else: L.append(g.hud.scr(q.pos+Vector3(0,1,0)))
		for x in L: var d:float=x.distance_to(p); if d<bd: bd=d; b=q
	return b
func tap(p:Vector2)->void:
	g.floor_=0
	if g.mode=="ping": g.cmd(["ping",g.world_at(p)*Vector3(1,0,1)]); g.mode=""; return
	if g.mode!="": g.mode_click(); return
	if g.sel.size()>0 and g.pick_e(p)!=null: g.order(p); return
	var q=own(p)
	if q!=null: g.sel=[q]; g.fx.ui("click",-10); return
	if g.sel.size()>0: g.order(p)
func act(k:String)->void:
	match k:
		"buy": open=not open
		"box": boxm=not boxm; g.mode=""
		"all": g.sel=g.roster()
		"none": g.sel=[]; g.mode=""
		"ping": g.mode="" if g.mode=="ping" else "ping"; boxm=false
		"rot": g.rig.tyaw-=PI/2
		"slow": if not g.war.net: Engine.time_scale=.35 if Engine.time_scale>.9 else 1.0
		"pause": g.toggle_pause()
		"trench": g.mode="" if g.mode=="b:trench" else "b:trench"
		"up","down": var d:=1 if k=="up" else -1; for q in g.sel: if q is Squad: for u in q.alive(): if u.bld: g.cmd(["move",g.ids([q]),q.center()*Vector3(1,0,1),false,clampi(u.fl+d,0,u.bld.fl-1),Vector3.ZERO]); break
# ---------- ve: nut to vua ngon tay
func key(r:Rect2,id:String,s:String,on:=false,en:=true,z:=14)->void:
	var h:Hud=g.hud; var c:=Color(.95,.72,.30); h.pans.append(r); h.st.rr(r,Color(.26,.23,.13,.95) if on else Color(.06,.07,.08,.88),8,c if on else Color(1,1,1,.28),2 if on else 1); h.st.t(r.position+Vector2(0,r.size.y*.5+z*.36),s,z,(c if on else Color(.93,.93,.9)) if en else Color(.45,.45,.45),true,1,r.size.x); h.btn.append([r,id,en])
func squads(H:float)->void:
	var h:Hud=g.hud; var R:Array=g.roster(); var ph:=minf(58,(H-120)/maxf(1,mini(R.size(),10))); var n:=0; var y:=8.0
	for q in R.slice(0,10):
		n+=1; var r:=Rect2(8,y,168,ph-6); var on:bool=g.sel.has(q); key(r,"sq:%d"%q.so,"",on); h.icon(q.kind,r.position+Vector2(20,r.size.y*.5),Hud.US,1.3); h.st.t(r.position+Vector2(40,r.size.y*.5-3),q.name,14); if q.sk>0: h.st.chev(r.position+Vector2(152,14),q.sk,Color(1,.84,.42),.9)
		var k:float=q.hp/q.mhp if q is Vehicle else float(q.alive().size())/maxf(1,q.m.size()); h.bar(Rect2(r.position+Vector2(40,r.size.y*.5+5),Vector2(116,8)),k,Color(.45,.80,.45) if k>.5 else Color(1,.55,.2)); y+=ph
func column(W:float,ms:float,tu)->void:
	var x:=W-86; var y:=ms+18; var L:=[]
	if tu==null or not tu.hide("mua"): L.append(["tc:buy","Gọi quân",open])
	L.append_array([["tc:box","Khung",boxm],["tc:all","Tất cả",false],["tc:rot","Xoay",false]])
	if g.war.net==null: L.append(["tc:slow","Chậm",Engine.time_scale<.9])
	if g.war.co: L.append(["tc:ping","Chỉ chỗ",g.mode=="ping"])
	L.append(["tc:pause","Menu",false])
	for q in L: key(Rect2(x,y,78,54),q[0],q[1],q[2],true,13); y+=59
func buy(W:float,ms:float)->void:
	if not open: return
	var h:Hud=g.hud; var s:Sim=g.sim; var w:=324.0; var x:=W-94-w; var y:=ms+18; var L:Array=Hud.LS[g.tab]; var me:int=s.me; h.panel(Rect2(x,y,w,86+ceilf(L.size()*.5)*62)); h.st.t(Vector2(x+10,y+20),"%d điểm"%int(s.pts[s.seat]),16,Hud.ACC); h.st.t(Vector2(x+100,y+20),h.nhip(s),13,Hud.DIM,false); h.st.t(Vector2(x+150,y+20),"quân %d/%d"%[s.pop(s.seat),s.limit],14,Hud.DIM if s.pop(s.seat)<s.limit else Hud.EN,false,2,164)
	for i in 4: key(Rect2(x+6+i*79,y+28,75,46),"tab:%d"%i,["Quân","Xe","Công sự","Căn cứ"][i],g.tab==i)
	for i in L.size():
		var k:String=L[i]; var B:=Works.K.has(k); var c:int=Works.K[k].c if B else s.KIND[k][2]; var en:bool=s.pts[s.seat]>=c and (B or s.pop(s.seat)<s.limit); var r:=Rect2(x+6+(i%2)*158,y+80+(i/2)*62,154,57); key(r,("b:" if B else "buy:")+k,"",g.mode=="b:"+k,en)
		h.icon(k,r.position+Vector2(20,28),Color.WHITE if en else Color(.4,.4,.4),1.2); h.st.t(r.position+Vector2(40,25),Works.K[k].n if B else s.KIND[k][0],14,Hud.TX if en else Color(.45,.45,.45)); h.st.t(r.position+Vector2(40,45),"%d điểm"%c,14,Hud.ACC if en else (Hud.EN if s.pts[s.seat]<c else Color(.45,.4,.3)))
func bar(W:float,H:float)->void:
	if g.sel.is_empty(): return
	var h:Hud=g.hud; var L:=[["ord:run","Chạy thẳng",g.mode=="run"],["ord:stop","Dừng lại",false],["ord:hold","Bắn tự do" if g.held() else "Ngừng bắn",g.held()],["ord:retreat","Rút lui",false]]
	if g.sel.any(func(q): return q is Vehicle and q.kind!="truck" and q.kind!="apc"): L.insert(1,["ord:fire","Bắn vào",g.mode=="fire"])
	if g.sel.any(func(q): return q is Vehicle and q.cargo.size()>0): L.append(["ord:unload","Xuống xe",false])
	if g.sel.any(func(q): return q is Squad and q.kind=="eng"): L.append(["tc:trench","Đào hào",g.mode=="b:trench"])
	if g.sel.any(func(q): return q is Squad and q.alive().any(func(u): return u.bld!=null and u.bld.fl>1)): L.append_array([["tc:up","Lên tầng",false],["tc:down","Xuống tầng",false]])
	L.append(["tc:none","Bỏ chọn",false]); var bw:=minf(104,(W-190-100)/L.size()); var x:=clampf(W/2-L.size()*bw/2,184,maxf(184,W-94-L.size()*bw)); h.panel(Rect2(x-6,H-92,L.size()*bw+8,86)); h.st.t(Vector2(x+2,H-74),g.describe(),14,Hud.TX,false,0,L.size()*bw)
	for i in L.size(): key(Rect2(x+i*bw,H-66,bw-4,54),L[i][0],L[i][1],L[i][2],true,14 if bw>88 else 12)
func hint(W:float,H:float)->void:
	var s:=""
	if boxm: s="Kéo ngón tay quanh các đội muốn chọn"
	elif g.mode.begins_with("b:"): s=("Kéo ngón tay để vẽ %s" if Works.K[g.mode.substr(2)].l>0 else "Chạm chỗ muốn đặt %s, kéo để xoay hướng")%Works.K[g.mode.substr(2)].n.to_lower()
	elif g.mode=="ping": s="Chạm nơi muốn chỉ cho đồng đội"
	elif g.mode=="fire": s="Chạm vào điểm cần bắn"
	elif g.mode=="run": s="Chạm nơi cần chạy tới, đội sẽ không dừng lại bắn"
	elif g.mode.begins_with("tw:"): s=Twist.AB[g.mode.substr(3)][2]
	elif kind=="hold": s="Kéo để chọn hướng canh, thả tay để ra lệnh"
	if s!="": var w:float=g.hud.st.wid(s,16)+30; var y:=H-(150.0 if g.sel.size()>0 else 70.0); g.hud.st.rr(Rect2(W/2-w/2,y,w,34),Color(.05,.06,.07,.92),8,Hud.ACC,1); g.hud.st.t(Vector2(0,y+23),s,16,Hud.ACC,true,1,W)
	if kind=="hold": var u:=clampf((now()-t0-HOLD)*4,0,1); g.hud.arc_(g.rs,34+10*(1-u),0,TAU,32,Hud.ACC,3,true)
