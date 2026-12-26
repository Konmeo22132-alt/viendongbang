class_name Hud extends Control
const BG:=Color(.055,.065,.075,.80); const BD:=Color(.42,.45,.46,.55); const TX:=Color(.88,.88,.84); const DIM:=Color(.60,.62,.61); const US:=Color(.36,.60,1); const EN:=Color(1,.38,.30); const ACC:=Color(.95,.72,.30)
var g; var f:Font; var btn:=[]; var bf:FontVariation; var tip:=""; var miniR:=Rect2()
func _ready()->void: set_anchors_preset(PRESET_FULL_RECT); f=ThemeDB.fallback_font; bf=FontVariation.new(); bf.base_font=f; bf.variation_embolden=.7; bf.spacing_glyph=1; mouse_filter=MOUSE_FILTER_IGNORE
func t(p:Vector2,s:String,c:=TX,z:=12,b:=false,al:=0,w:=-1.0)->void: draw_string(bf if b else f,p,s,al,w,z,c)
func panel(r:Rect2,c:=BG)->void: draw_rect(r,c); draw_rect(r,BD,false,1)
func button(r:Rect2,id:String,on:=false,en:=true)->bool:
	var h:=r.has_point(g.mouse); draw_rect(r,Color(.26,.24,.16,.92) if on else (Color(.17,.19,.20,.92) if h and en else Color(.09,.10,.11,.88))); draw_rect(r,ACC if on else BD,false,1); btn.append([r,id,en]); return h
func scr(p:Vector3)->Vector2: return g.rig.cam.unproject_position(p)
func ring(p:Vector3,r:float,c:Color,w:=1.6)->void:
	var a:=PackedVector2Array(); for i in 25: a.append(scr(p+Vector3(cos(i*TAU/24)*r,.05,sin(i*TAU/24)*r)))
	draw_polyline(a,c,w,true)
func bar(r:Rect2,k:float,c:Color)->void: draw_rect(r,Color(0,0,0,.6)); draw_rect(Rect2(r.position,Vector2(r.size.x*clampf(k,0,1),r.size.y)),c)
func icon(k:String,p:Vector2,c:Color,s:=1.0)->void:
	match k:
		"rifle": draw_line(p+Vector2(-7,3)*s,p+Vector2(7,-3)*s,c,2*s); draw_line(p+Vector2(-3,1)*s,p+Vector2(-1,5)*s,c,2*s)
		"mg": draw_line(p+Vector2(-7,0)*s,p+Vector2(8,0)*s,c,3*s); draw_line(p+Vector2(4,0)*s,p+Vector2(1,5)*s,c,1.5*s); draw_line(p+Vector2(4,0)*s,p+Vector2(7,5)*s,c,1.5*s)
		"at": draw_line(p+Vector2(-7,2)*s,p+Vector2(4,-1)*s,c,2*s); draw_colored_polygon(PackedVector2Array([p+Vector2(3,-4)*s,p+Vector2(9,-2.5)*s,p+Vector2(4,2)*s]),c)
		"tank": draw_rect(Rect2(p+Vector2(-7,0)*s,Vector2(14,5)*s),c); draw_rect(Rect2(p+Vector2(-3.5,-4)*s,Vector2(7,4)*s),c); draw_line(p+Vector2(3,-2)*s,p+Vector2(11,-3)*s,c,1.6*s)
		"apc": draw_rect(Rect2(p+Vector2(-8,-3)*s,Vector2(16,5)*s),c); for i in 4: draw_circle(p+Vector2(-6+i*4,3.5)*s,1.8*s,c)
func _process(_d:float)->void: position=Vector2.ZERO; size=get_viewport_rect().size; queue_redraw()
func _draw()->void:
	btn.clear(); var W:=size.x; var H:=size.y; var s:Sim=g.sim
	if not g.shown: return
	if g.state=="menu": _menu(W,H); return
	_world(s)
	if g.drag and g.d0.distance_to(g.mouse)>6: var r:=Rect2(g.d0,g.mouse-g.d0).abs(); draw_rect(r,Color(.4,.65,1,.10)); draw_rect(r,US,false,1)
	# --- ve va co
	panel(Rect2(W/2-190,8,380,46)); t(Vector2(W/2-178,28),"TA",US,12,true); t(Vector2(W/2+116,28),"ĐỊCH",EN,12,true,2,62); t(Vector2(W/2-178,47),"%d"%ceil(s.tickets[0]),TX,17,true); t(Vector2(W/2+116,47),"%d"%ceil(s.tickets[1]),TX,17,true,2,62)
	bar(Rect2(W/2-132,38,92,5),s.tickets[0]/250,US); bar(Rect2(W/2+40,38,92,5),s.tickets[1]/250,EN)
	for i in s.town.flags.size():
		var fl=s.town.flags[i]; var c:=Color(.7,.7,.7) if fl.own<0 else [US,EN][fl.own] as Color; var p:=Vector2(W/2+(i-1)*24,30); draw_circle(p,9,Color(.05,.05,.06)); draw_arc(p,9,0,TAU,24,c,2,true); if fl.own<0 and absf(fl.prog)>.03: draw_arc(p,9,-PI/2,-PI/2+TAU*absf(fl.prog),24,US if fl.prog>0 else EN,3,true)
		t(p+Vector2(-9,5),fl.name,c,12,true,1,18)
	# --- the bai tieu doi
	var y:=8.0; var n:=0
	for q in g.roster():
		n+=1; var r:=Rect2(8,y,186,34); var on:bool=g.sel.has(q); button(r,"sq:%d"%n,on); icon(q.kind,Vector2(26,y+16),US if q.team==0 else EN,1.15); t(Vector2(46,y+14),q.name,TX,11,true); t(Vector2(168,y+14),str(n%10) if n<11 else "",DIM,10,false,2,20)
		if q is Squad:
			for i in q.m.size():
				var u:Unit=q.m[i]; var c:=Color(.45,.80,.45) if u.st==Unit.ALIVE else (Color(1,.62,.15) if u.st==Unit.DOWN else Color(.28,.28,.28)); if u.st==Unit.ALIVE and u.supp>.6: c=Color(.95,.85,.35)
				draw_rect(Rect2(46+i*17,y+20,14,7),Color(0,0,0,.6)); draw_rect(Rect2(46+i*17,y+20,14*(u.hp/100.0 if u.st==Unit.ALIVE else 1.0),7),c)
		else: bar(Rect2(46,y+20,110,7),q.hp/q.mhp,Color(.45,.80,.45) if q.hp>q.mhp*.45 else Color(1,.55,.2))
		y+=37; if y>H-250: break
	# --- mini map
	var ms:=176.0; miniR=Rect2(W-ms-8,8,ms,ms); panel(miniR); var k:=ms/192.0; var O:=miniR.position+Vector2.ONE*ms/2
	for b in s.town.blds: var rr:Rect2=b.rect(); draw_rect(Rect2(O+rr.position*k,rr.size*k),Color(.52,.52,.50,.9) if not b.collapsed else Color(.28,.22,.19))
	for z in [[-96,-3,96,-3],[27,-96,27,96],[-96,51.5,24,51.5],[-72,-51.7,24,-51.7],[-40,29.7,24,29.7]]: draw_line(O+Vector2(z[0],z[1])*k,O+Vector2(z[2],z[3])*k,Color(.75,.75,.75,.25),3)
	for fl in s.town.flags: var c:=Color(.8,.8,.8) if fl.own<0 else [US,EN][fl.own] as Color; draw_circle(O+Vector2(fl.p.x,fl.p.z)*k,5,Color(0,0,0,.6)); t(O+Vector2(fl.p.x,fl.p.z)*k+Vector2(-6,4),fl.name,c,11,true,1,12)
	for u in s.units: if u.st==Unit.ALIVE and (u.team==0 or u.seen>0): draw_rect(Rect2(O+Vector2(u.pos.x,u.pos.z)*k-Vector2.ONE,Vector2(2.4,2.4)),US if u.team==0 else EN)
	for v in s.vehs: if not v.dead and (v.team==0 or v.seen>0): draw_rect(Rect2(O+Vector2(v.pos.x,v.pos.z)*k-Vector2(2.5,2.5),Vector2(5,5)),US if v.team==0 else EN)
	var vp:=PackedVector2Array(); for c in [Vector2(0,0),Vector2(W,0),Vector2(W,H),Vector2(0,H),Vector2(0,0)]: var q:Vector3=g.rig.ground_at(c); vp.append((O+Vector2(q.x,q.z)*k).clamp(miniR.position,miniR.end))
	draw_polyline(vp,Color(1,1,1,.6),1)
	# --- tiep vien
	var x:=W-184.0; y=ms+16; panel(Rect2(x,y,176,174)); t(Vector2(x+10,y+18),"TIẾP VIỆN",TX,11,true); t(Vector2(x+80,y+18),"%d điểm"%int(s.pts[0]),ACC,12,true,2,86)
	var i:=0
	for kk in ["rifle","mg","at","apc","tank"]:
		var en:bool=s.pts[0]>=s.KIND[kk][2] and s.pop(0)<46; var r:=Rect2(x+8,y+26+i*28,160,25); button(r,"buy:"+kk,false,en); icon(kk,r.position+Vector2(17,12),TX if en else Color(.4,.4,.4)); t(r.position+Vector2(36,17),s.KIND[kk][0],TX if en else Color(.45,.45,.45),11); t(r.position+Vector2(100,17),str(s.KIND[kk][2]),ACC if en else Color(.45,.4,.3),11,true,2,52); i+=1
	# --- nhat ky
	y=H-16.0
	for m in range(s.msgs.size()-1,-1,-1):
		var q=s.msgs[m]; var al:=clampf(9-(s.time-q[0]),0,1); if al<=0: break
		var cc:Color=q[3]; cc.a=al; draw_rect(Rect2(8,y-13,f.get_string_size(q[1],0,-1,12).x+14,18),Color(0,0,0,.5*al)); t(Vector2(15,y),q[1],cc,12); y-=20
	# --- thanh lenh
	if g.sel.size()>0:
		var os:=[["attack","Tiến công","C"],["stop","Dừng","X"],["fire","Bắn vào","F"],["hold","Bắn tự do" if g.held() else "Ngừng bắn","V"],["retreat","Rút lui","B"]]
		var bw:=92.0; var x0:=W/2-os.size()*(bw+4)/2; panel(Rect2(x0-8,H-82,os.size()*(bw+4)+12,74)); t(Vector2(x0,H-66),g.describe(),TX,11,false,0,os.size()*(bw+4))
		for j in os.size(): var r:=Rect2(x0+j*(bw+4),H-56,bw,40); button(r,"ord:"+os[j][0],g.mode==os[j][0]); t(r.position+Vector2(0,17),os[j][1],TX,11,true,1,bw); t(r.position+Vector2(0,33),os[j][2],DIM,10,false,1,bw)
	if g.mode!="": t(g.mouse+Vector2(16,-6),"Chọn mục tiêu bắn" if g.mode=="fire" else "Chọn nơi tiến công",ACC,12,true)
	elif g.hover_b and g.sel.size()>0: t(g.mouse+Vector2(16,-6),"Vào nhà · tầng %d/%d  (R/T đổi tầng)"%[g.floor_+1,g.hover_b.fl],TX,12,true)
	t(Vector2(W-150,H-10),"%d FPS · %.1fx"%[Engine.get_frames_per_second(),Engine.time_scale],Color(.1,.1,.12,.8),11,false,2,142)
	if g.state=="pause": draw_rect(Rect2(0,0,W,H),Color(0,0,0,.45)); t(Vector2(0,H/2-20),"TẠM DỪNG",TX,30,true,1,W); t(Vector2(0,H/2+14),"Esc để tiếp tục",DIM,14,false,1,W); button(Rect2(W/2-70,H/2+34,140,34),"quit"); t(Vector2(W/2-70,H/2+56),"Thoát game",TX,13,true,1,140)
	if s.over>=0:
		draw_rect(Rect2(0,H/2-80,W,160),Color(0,0,0,.72)); t(Vector2(0,H/2-24),"CHIẾN THẮNG" if s.over==0 else "THẤT BẠI",ACC if s.over==0 else EN,38,true,1,W); t(Vector2(0,H/2+8),"Tổn thất hai bên: %d người · Cứu sống: %d · Đạn đã bắn: %d"%[s.stat.dead,s.stat.healed,s.stat.shots],TX,14,false,1,W); button(Rect2(W/2-80,H/2+26,160,36),"again"); t(Vector2(W/2-80,H/2+49),"Đánh lại",TX,14,true,1,160)
func _world(s:Sim)->void:
	for q in g.sel:
		if q is Squad:
			for u in q.m:
				if u.st==Unit.DEAD: continue
				ring(u.pos,.55,Color(.55,.78,1,.9) if u.st==Unit.ALIVE else Color(1,.6,.2))
				if u.pi<u.path.size(): var e:Vector3=u.path[-1]; ring(e,.3,Color(.7,.9,1,.65),1.2)
		else: ring(q.pos,3.3,Color(.55,.78,1,.9),2); if q.pi<q.path.size(): ring(q.path[-1],1.5,Color(.7,.9,1,.65))
		if q is Vehicle and q.gp: var p:=scr(q.gp); draw_arc(p,9,0,TAU,20,EN,2,true); draw_line(p-Vector2(13,0),p+Vector2(13,0),EN,1.5); draw_line(p-Vector2(0,13),p+Vector2(0,13),EN,1.5)
	for u in s.units:
		if u.st==Unit.DOWN and (u.team==0 or u.seen>0):
			var p:=scr(u.pos+Vector3(0,1.2,0)); draw_circle(p,7,Color(0,0,0,.65)); draw_arc(p,7,-PI/2,-PI/2+TAU*clampf(u.bleed/60,0,1),20,Color(1,.6,.15),2,true); draw_line(p-Vector2(3,0),p+Vector2(3,0),Color(1,.3,.25),2); draw_line(p-Vector2(0,3),p+Vector2(0,3),Color(1,.3,.25),2)
	for q in s.squads+s.vehs:
		if q is Squad and q.alive().is_empty() or q is Vehicle and (q.dead or (q.team==1 and q.seen<=0)): continue
		if q is Squad and q.team==1 and not q.m.any(func(u): return u.st==Unit.ALIVE and u.seen>0): continue
		var c:=US if q.team==0 else EN; var p:=scr((q.center() if q is Squad else q.pos)+Vector3(0,4.2 if q is Squad else 5.0,0)); var on:bool=g.sel.has(q); draw_rect(Rect2(p-Vector2(14,9),Vector2(28,18)),Color(.05,.06,.07,.82)); draw_rect(Rect2(p-Vector2(14,9),Vector2(28,18)),Color.WHITE if on else c,false,2 if on else 1); icon(q.kind,p,c,.9)
		if q is Vehicle and q.hp<q.mhp: bar(Rect2(p+Vector2(-14,10),Vector2(28,3)),q.hp/q.mhp,Color(.5,.85,.5))
	for fl in s.town.flags: var p:=scr(fl.p+Vector3(0,8.6,0)); t(p+Vector2(-20,0),fl.name,Color(.15,.15,.17) if fl.own<0 else [Color(.1,.25,.7),Color(.7,.1,.08)][fl.own],18,true,1,40); ring(fl.p,12,Color(.3,.3,.35,.35) if fl.own<0 else Color([US,EN][fl.own],.45),1.5)
	if g.face_on: var a:=scr(g.r0); draw_line(a,g.mouse,ACC,2,true); draw_circle(a,4,ACC)
func _menu(W:float,H:float)->void:
	draw_rect(Rect2(0,0,W,H),Color(.03,.05,.08,.35)); draw_rect(Rect2(70,0,470,H),Color(.04,.05,.06,.82)); draw_rect(Rect2(70,0,3,H),ACC)
	t(Vector2(100,120),"VIỄN ĐÔNG BĂNG",TX,40,true); t(Vector2(102,148),"Trận đánh thị trấn tuyết",ACC,15)
	var y:=195.0
	for l in ["Giữ các điểm A, B, C để rút cạn quân lực của địch.","","Chuột trái: chọn, kéo khung để chọn nhiều","Chuột phải: ra lệnh đi (giữ và kéo để chọn hướng canh)","Chuột phải lên nhà: vào chiếm, R / T đổi tầng","C rồi bấm: tiến công, vừa đi vừa bắn","F rồi bấm: xe bắn vào điểm đó, kể cả tòa nhà","X dừng · V ngừng bắn · B rút lui · 1–0 chọn đội","WASD hoặc bấm bản đồ nhỏ: di chuyển · Q / E xoay · con lăn: zoom","Cách: chậm / thường · Esc: tạm dừng · M: tắt tiếng · F11: toàn màn hình"]: t(Vector2(102,y),l,TX if y<200 else DIM,13); y+=23
	button(Rect2(102,y+16,200,46),"start"); t(Vector2(102,y+45),"VÀO TRẬN",ACC,16,true,1,200); button(Rect2(312,y+16,110,46),"quit"); t(Vector2(312,y+45),"Thoát",TX,14,true,1,110)
