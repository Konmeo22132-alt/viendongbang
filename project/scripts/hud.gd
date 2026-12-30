class_name Hud extends Control
const BG:=Color(.055,.065,.075,.80); const BD:=Color(.42,.45,.46,.55); const TX:=Color(.88,.88,.84); const DIM:=Color(.60,.62,.61); const US:=Color(.36,.60,1); const EN:=Color(1,.38,.30); const ALLY:=Color(.30,.86,.72); const EN2:=Color(1,.62,.22); const ACC:=Color(.95,.72,.30)
var g; var f:Font; var btn:=[]; var bf:FontVariation; var tip:=""; var miniR:=Rect2(); var pans:=[]; var eds:={}; var clip:={}; var bk:=Sach.new(); var cd:=HudCdich.new(); const LS:=[["rifle","mg","at","eng"],["apc","truck","tank","sph","drone","fpv"],["trench","bags","wire","teeth","mine","nest","bunker"],["rally","depot","medic","repair"]]; var ghosts:=[]; var st:HudStory; var gkey:=""
# --- tach lop cho trinh duyet: bang dieu khien (md 1) ve vao mot tam anh, chi ve lai khi can; phan bam theo quan (md 2) ve moi khung
var md:=0; var chu:Hud; var vp:SubViewport; var tam:Hud; var tr:TextureRect; var acc:=0.0; var kc:=0; var mp:=Vector2.ZERO
func tach()->void:
	md=1; var cl:=get_parent(); cl.remove_child(self); vp=SubViewport.new(); vp.transparent_bg=true; vp.disable_3d=true; vp.gui_disable_input=true; vp.size_2d_override_stretch=true; vp.render_target_update_mode=SubViewport.UPDATE_DISABLED; cl.add_child(vp)
	tam=Hud.new(); tam.g=g; tam.md=2; tam.chu=self; cl.add_child(tam); vp.add_child(self)
	tr=TextureRect.new(); tr.texture=vp.get_texture(); tr.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; tr.mouse_filter=MOUSE_FILTER_IGNORE; tr.set_anchors_preset(PRESET_FULL_RECT); var m:=CanvasItemMaterial.new(); m.blend_mode=CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA; tr.material=m; cl.add_child(tr)
func _nhip(d:float)->void: # khi nao can ve lai bang dieu khien
	var ws:=get_window().size; var ls_:Vector2=g.get_viewport().get_visible_rect().size; if vp.size!=ws or vp.size_2d_override!=Vector2i(ls_.ceil()): vp.size=ws; vp.size_2d_override=Vector2i(ls_.ceil()); acc=9
	var s:Sim=g.sim; var k:=hash([g.sel,g.mode,g.tab,g.page,g.state,g.shown,g.floor_,s.over,s.msgs.size(),Input.get_mouse_button_mask()]); if k!=kc: kc=k; acc=9
	acc+=d; var hv:bool=g.mouse!=mp and (solid(g.mouse) or miniR.has_point(g.mouse) or solid(mp)); mp=g.mouse
	var L:=.125; if hv or g.state!="play" or g.touch: L=.045
	if s.over>=0 or s.time<8 or g.war.tut or st.dep>=0: L=0.0
	if acc>=L: acc=0; queue_redraw(); vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func _ready()->void:
	if md==2: set_anchors_preset(PRESET_FULL_RECT); f=chu.f; bf=chu.bf; mouse_filter=MOUSE_FILTER_IGNORE; st=HudStory.new(); st.setup(self); return
	set_anchors_preset(PRESET_FULL_RECT); f=ThemeDB.fallback_font; bf=FontVariation.new(); bf.base_font=f; bf.variation_embolden=.7; bf.spacing_glyph=1; mouse_filter=MOUSE_FILTER_IGNORE; st=HudStory.new(); st.setup(self); bk.h=self; bk.g=g; bk.st=st; cd.setup(st)
	for k in EDS:
		var e:=LineEdit.new(); e.visible=false; e.placeholder_text=EDS[k][0]; e.max_length=EDS[k][1]; e.add_theme_font_override("font",st.fb); e.add_theme_font_size_override("font_size",20); var bx:=StyleBoxFlat.new(); bx.bg_color=Color(.07,.08,.09,.96); bx.set_corner_radius_all(6); bx.set_border_width_all(1); bx.border_color=Color(1,1,1,.35); bx.content_margin_left=12; bx.content_margin_right=8; var bf_:=bx.duplicate(); bf_.border_color=ACC; e.add_theme_stylebox_override("normal",bx); e.add_theme_stylebox_override("focus",bf_); add_child(e); eds[k]=e; e.text_changed.connect(func(x): Cfg.v[k]=x); e.focus_exited.connect(Cfg.save)
const EDS:={ip=["Mã phòng, đường dẫn hoặc IP",120],name=["Tên của bạn",16],sv=["vd: game.tenmien.com hoặc 1.2.3.4:20123",120]}
func typing()->bool: return eds.values().any(func(e): return e.has_focus() and e.is_visible_in_tree())
func field(k:String,r:Rect2)->void: # o nhap chu; tren dien thoai mo hop nhap cua trinh duyet cho chac
	if Net.web() and g.touch: st.rr(r,Color(.05,.06,.07,.95),6,Color(1,1,1,.4),1); st.t(r.position+Vector2(12,r.size.y*.5+7),Cfg.v[k] if Cfg.v[k]!="" else EDS[k][0],18,TX if Cfg.v[k]!="" else DIM,false,0,r.size.x-20); btn.append([r,"ed:"+k,true]); return
	var e:LineEdit=eds[k]; if not e.has_focus() and e.text!=Cfg.v[k]: e.text=Cfg.v[k]
	e.visible=true; e.position=r.position; e.size=r.size; btn.append([r,"ed:"+k,true])
func type(k:String)->void:
	if not (Net.web() and g.touch): return
	var x=JavaScriptBridge.eval("prompt(%s,%s)"%[JSON.stringify(EDS[k][0]),JSON.stringify(Cfg.v[k])],true); g.th.reset()
	if x!=null: Cfg.v[k]=str(x).strip_edges().left(EDS[k][1]); Cfg.save()
func solid(p:Vector2)->bool: return pans.any(func(r): return r.has_point(p))
func t(p:Vector2,s:String,c:=TX,z:=12,b:=false,al:=0,w:=-1.0)->void: draw_string(bf if b else f,p,s,al,w,z,c)
func panel(r:Rect2,c:=BG)->void: pans.append(r); rec(r,c); rec(r,BD,false,1)
func button(r:Rect2,id:String,on:=false,en:=true)->bool:
	var h:=r.has_point(g.mouse); rec(r,Color(.26,.24,.16,.92) if on else (Color(.17,.19,.20,.92) if h and en else Color(.09,.10,.11,.88))); rec(r,ACC if on else BD,false,1); btn.append([r,id,en]); return h
func chu_()->Hud: return chu if md==2 else self
func scr(p:Vector3)->Vector2: return g.rig.cam.unproject_position(p)
static var V24:PackedVector2Array; static var VT:ImageTexture; var bx:=Vector2.ZERO; var bz:=Vector2.ZERO; var bf_:=-1
func truc()->void: # truc x, z cua mat dat tren man hinh, tinh mot lan moi khung
	if bf_==Engine.get_process_frames(): return
	bf_=Engine.get_process_frames(); var o:=scr(Vector3.ZERO); bx=scr(Vector3.RIGHT)-o; bz=scr(Vector3.BACK)-o
	if V24.is_empty():
		for i in 25: V24.append(Vector2(cos(i*TAU/24),sin(i*TAU/24)))
		var im:=Image.create(64,64,true,Image.FORMAT_RGBA8)
		for y in 64: for x in 64: var q:=Vector2(x-31.5,y-31.5).length(); im.set_pixel(x,y,Color(1,1,1,clampf(2.9-absf(q-27.0),0,1)))
		im.generate_mipmaps(); VT=ImageTexture.create_from_image(im)
func ring(p:Vector3,r:float,c:Color,w:=1.6)->void:
	truc(); var o:=scr(p+Vector3(0,.05,0))
	if r<1.0: draw_set_transform_matrix(Transform2D(bx*r*1.19,bz*r*1.19,o)); draw_texture_rect(VT,Rect2(-1,-1,2,2),false,c); draw_set_transform_matrix(Transform2D.IDENTITY)
	else: pln(Transform2D(bx*r,bz*r,o)*V24,c,w,true)
# --- hinh nho ve bang mot tam mau chung (AT): khong tao vung nho dem rieng cho tung hinh, trinh duyet gop duoc nhieu hinh vao mot lan ve
static var AT:ImageTexture; const RT:=[.09,.16,.28,.48] # do day / ban kinh cua bon o vong tron
static func mau()->void:
	var im:=Image.create(384,64,false,Image.FORMAT_RGBA8); im.fill(Color(1,1,1,0))
	for y in 64: for x in 64:
		var q:=Vector2(x-31.5,y-31.5).length()
		for i in 4: var hw:float=28.0*RT[i]*.5; im.set_pixel(i*64+x,y,Color(1,1,1,clampf(hw+.7-absf(q-28.0+hw*.0),0,1)))
		im.set_pixel(256+x,y,Color(1,1,1,clampf(30.5-q,0,1))); im.set_pixel(320+x,y,Color(1,1,1,clampf(minf(y+.5,63.5-y)/20.0,0,1)))
	AT=ImageTexture.create_from_image(im)
func cir(p:Vector2,r:float,c:Color,fi:=true,w:=-1.0,aa:=false)->void:
	if not fi: arc_(p,r,0,TAU,24,c,maxf(w,1),aa); return
	if r>40: draw_circle(p,r,c); return
	if AT==null: mau()
	var k:=r*1.05; draw_texture_rect_region(AT,Rect2(p-Vector2(k,k),Vector2(k,k)*2),Rect2(256.5,.5,63,63),c)
func arc_(p:Vector2,r:float,a0:float,a1:float,n:int,c:Color,w:=-1.0,_aa:=false)->void:
	w=maxf(w,1.0)
	if r>44 or r<=0: draw_arc(p,maxf(r,.1),a0,a1,n,c,w,true); return
	if absf(a1-a0)>=TAU-.01:
		if AT==null: mau()
		var q:=w/r; var i:=0 if q<.12 else (1 if q<.21 else (2 if q<.37 else 3)); var k:=r*31.5/28.0; draw_texture_rect_region(AT,Rect2(p-Vector2(k,k),Vector2(k,k)*2),Rect2(i*64+.5,.5,63,63),c); return
	n=clampi(n-1,3,20); var o:=p+Vector2(cos(a0),sin(a0))*r
	for i in range(1,n+1): var a:=lerpf(a0,a1,float(i)/n); var e:=p+Vector2(cos(a),sin(a))*r; lin(o,e,c,w,true); o=e
func lin(a:Vector2,b:Vector2,c:Color,w:=-1.0,aa:=false)->void:
	if not aa: draw_line(a,b,c,w); return
	if AT==null: mau()
	var n:=(b-a).orthogonal().normalized()*(maxf(w,1)*.5+.6); draw_primitive(PackedVector2Array([a-n,a+n,b+n,b-n]),PackedColorArray([c,c,c,c]),PackedVector2Array([Vector2(.875,.01),Vector2(.875,.99),Vector2(.9,.99),Vector2(.9,.01)]),AT)
func pln(a:PackedVector2Array,c:Color,w:=-1.0,_aa:=false)->void: for i in a.size()-1: lin(a[i],a[i+1],c,w,true)
func pol(a:PackedVector2Array,c:Color)->void:
	if a.size()<=4: var cs:=PackedColorArray(); cs.resize(a.size()); cs.fill(c); draw_primitive(a,cs,PackedVector2Array())
	else: draw_colored_polygon(a,c)
func rec(r:Rect2,c:Color,fi:=true,w:=-1.0,_aa:=false)->void:
	if fi: draw_rect(r,c); return
	r=r.abs(); w=maxf(w,1.0); var k:=w*.5; var x:=r.position.x-k; var y:=r.position.y-k; var W:=r.size.x+w; var H:=r.size.y+w
	draw_rect(Rect2(x,y,W,w),c); draw_rect(Rect2(x,y+H-w,W,w),c); draw_rect(Rect2(x,y+w,w,H-w*2),c); draw_rect(Rect2(x+W-w,y+w,w,H-w*2),c)
func bar(r:Rect2,k:float,c:Color)->void: rec(r,Color(0,0,0,.6)); rec(Rect2(r.position,Vector2(r.size.x*clampf(k,0,1),r.size.y)),c)
func icon(k:String,p:Vector2,c:Color,s:=1.0)->void:
	match k:
		"rifle": lin(p+Vector2(-7,3)*s,p+Vector2(7,-3)*s,c,2*s); lin(p+Vector2(-3,1)*s,p+Vector2(-1,5)*s,c,2*s)
		"mg": lin(p+Vector2(-7,0)*s,p+Vector2(8,0)*s,c,3*s); lin(p+Vector2(4,0)*s,p+Vector2(1,5)*s,c,1.5*s); lin(p+Vector2(4,0)*s,p+Vector2(7,5)*s,c,1.5*s)
		"at": lin(p+Vector2(-7,2)*s,p+Vector2(4,-1)*s,c,2*s); pol(PackedVector2Array([p+Vector2(3,-4)*s,p+Vector2(9,-2.5)*s,p+Vector2(4,2)*s]),c)
		"tank": rec(Rect2(p+Vector2(-7,0)*s,Vector2(14,5)*s),c); rec(Rect2(p+Vector2(-3.5,-4)*s,Vector2(7,4)*s),c); lin(p+Vector2(3,-2)*s,p+Vector2(11,-3)*s,c,1.6*s)
		"eng": lin(p+Vector2(-6,5)*s,p+Vector2(4,-4)*s,c,2*s); pol(PackedVector2Array([p+Vector2(1,-5)*s,p+Vector2(8,-6)*s,p+Vector2(6,1)*s]),c)
		"truck": rec(Rect2(p+Vector2(-8,-4)*s,Vector2(10,7)*s),c); rec(Rect2(p+Vector2(3,-1.5)*s,Vector2(5,4.5)*s),c); for x in [-5,5]: cir(p+Vector2(x,4)*s,2*s,c)
		"sph": rec(Rect2(p+Vector2(-8,0)*s,Vector2(13,5)*s),c); rec(Rect2(p+Vector2(-7,-4)*s,Vector2(8,5)*s),c); lin(p+Vector2(0,-2)*s,p+Vector2(10,-7)*s,c,2*s)
		"drone": cir(p,2.6*s,c); for x in [-5,5]: for y in [-4,4]: lin(p,p+Vector2(x,y)*s,c,1.2*s); arc_(p+Vector2(x,y)*s,2.6*s,0,TAU,10,c,1.2*s)
		"fpv": pol(PackedVector2Array([p+Vector2(0,7)*s,p+Vector2(-3,0)*s,p+Vector2(3,0)*s]),c); for x in [-6,6]: lin(p,p+Vector2(x,-3)*s,c,1.4*s); arc_(p+Vector2(x,-3)*s,2.6*s,0,TAU,10,c,1.2*s)
		"hmg": lin(p+Vector2(-4,-2)*s,p+Vector2(9,-2)*s,c,2.4*s); for x in [-4,0,4]: lin(p+Vector2(0,-1)*s,p+Vector2(x,6)*s,c,1.4*s)
		"trench": pln(PackedVector2Array([p+Vector2(-9,-3)*s,p+Vector2(-5,-3)*s,p+Vector2(-3,4)*s,p+Vector2(3,4)*s,p+Vector2(5,-3)*s,p+Vector2(9,-3)*s]),c,1.8*s)
		"bags": for q in [[-7,1],[-2.3,1],[2.4,1],[-4.6,-3],[0,-3]]: rec(Rect2(p+Vector2(q[0],q[1])*s,Vector2(4.2,3.4)*s),c)
		"wire": for x in [-6,-2,2,6]: arc_(p+Vector2(x,0)*s,3.2*s,0,TAU,10,c,1.2*s)
		"teeth": for x in [-6,0,6]: pol(PackedVector2Array([p+Vector2(x-3,4)*s,p+Vector2(x,-4)*s,p+Vector2(x+3,4)*s]),c)
		"mine": cir(p,4.5*s,c); cir(p,1.8*s,Color(.1,.1,.1))
		"nest": arc_(p+Vector2(0,1)*s,6*s,PI*.95,PI*2.05,12,c,3*s); lin(p,p+Vector2(9,-1)*s,c,1.8*s)
		"bunker": rec(Rect2(p+Vector2(-8,-4)*s,Vector2(16,9)*s),c); rec(Rect2(p+Vector2(-5,-1)*s,Vector2(10,2)*s),Color(.1,.1,.1))
		"rally": lin(p+Vector2(-3,6)*s,p+Vector2(-3,-7)*s,c,1.8*s); pol(PackedVector2Array([p+Vector2(-3,-7)*s,p+Vector2(7,-4)*s,p+Vector2(-3,-1)*s]),c)
		"depot": rec(Rect2(p+Vector2(-7,-5)*s,Vector2(14,10)*s),c,false,1.8*s); lin(p+Vector2(-7,-5)*s,p+Vector2(7,5)*s,c,1.4*s); lin(p+Vector2(7,-5)*s,p+Vector2(-7,5)*s,c,1.4*s)
		"medic": rec(Rect2(p+Vector2(-2,-6)*s,Vector2(4,12)*s),c); rec(Rect2(p+Vector2(-6,-2)*s,Vector2(12,4)*s),c)
		"repair": lin(p+Vector2(-6,5)*s,p+Vector2(4,-4)*s,c,2.6*s); arc_(p+Vector2(5,-5)*s,3.4*s,PI*.1,PI*1.6,10,c,2*s)
		"apc": rec(Rect2(p+Vector2(-8,-3)*s,Vector2(16,5)*s),c); for i in 4: cir(p+Vector2(-6+i*4,3.5)*s,1.8*s,c)
func _process(_d:float)->void:
	position=Vector2.ZERO
	if md==1: size=g.get_viewport().get_visible_rect().size; _nhip(_d); return
	size=get_viewport_rect().size; queue_redraw()
func _the()->void: # lop bam theo quan
	var s:Sim=g.sim; if g.state=="menu" or not g.shown or chu.st.dep>=0 or s.over>=0 and g.page in ["camp","chap","doi"]: return
	st.tick(); _world(s); _keo(); _chuot()
func _keo()->void: if g.drag and g.d0.distance_to(g.mouse)>6: var r:=Rect2(g.d0,g.mouse-g.d0).abs(); rec(r,Color(.4,.65,1,.10)); rec(r,US,false,1)
func _draw()->void:
	var _t:=Do.b()
	if md==2: _the()
	else: _ve()
	Do.e("lop" if md==2 else "hud",_t)
func _ve()->void:
	btn.clear(); pans.clear(); var W:=size.x; var H:=size.y; var s:Sim=g.sim
	var pn:bool=g.state=="menu" and g.page=="net"; if not pn: for e in eds.values(): e.visible=false
	if not g.shown:
		if not clip.is_empty(): st.tick(); st.pointer(clip)
		return
	st.tick()
	if st.deploying(W,H): return
	if g.state=="menu": _menu(W,H); return
	if s.over>=0 and g.page=="camp": st.chapters(W,H); return
	if s.over>=0 and g.page=="chap": st.chapter(W,H); return
	if s.over>=0 and g.page=="doi": st.squad_page(W,H); return
	var me:int=s.me; var CT:=[US,EN] if me==0 else [EN,US]
	if md==0: _world(s); _keo()
	# --- ve va co
	var tu=g.war.tut if s.over<0 else null
	if not g.war.M.is_empty(): # nhiem vu: thang thua theo muc tieu, khong hien quan luc cho do roi
		if g.war.co: _mate(s,W,0)
	elif tu==null or not tu.hide("ve"):
		var fw:=24.0*(s.town.flags.size()-3)/2; panel(Rect2(W/2-190-fw,8,380+fw*2,46)); t(Vector2(W/2-178-fw,28),"TA",US,12,true); t(Vector2(W/2+116+fw,28),"ĐỊCH",EN,12,true,2,62); t(Vector2(W/2-178-fw,47),"%d"%ceil(s.tickets[me]),TX,17,true); t(Vector2(W/2+116+fw,47),"%d"%ceil(s.tickets[1-me]),TX,17,true,2,62)
		bar(Rect2(W/2-132-fw,38,92,5),s.tickets[me]/s.tmax,US); bar(Rect2(W/2+40+fw,38,92,5),s.tickets[1-me]/s.tmax,EN); if g.war.co: _mate(s,W,fw)
		for i in s.town.flags.size():
			var fl=s.town.flags[i]; var c:=Color(.7,.7,.7) if fl.own<0 else CT[fl.own] as Color; var p:=Vector2(W/2+(i-(s.town.flags.size()-1)*.5)*24,30); cir(p,9,Color(.05,.05,.06)); arc_(p,9,0,TAU,24,c,2,true); if fl.own<0 and absf(fl.prog)>.03: arc_(p,9,-PI/2,-PI/2+TAU*absf(fl.prog),24,CT[0] if fl.prog>0 else CT[1],3,true)
			t(p+Vector2(-9,5),fl.name,c,12,true,1,18)
	# --- the bai tieu doi
	var y:=8.0; var n:=0
	if g.touch: g.th.squads(H)
	for q in ([] if g.touch else g.roster()):
		n+=1; var r:=Rect2(8,y,186,34); var on:bool=g.sel.has(q); button(r,"sq:%d"%q.so,on); icon(q.kind,Vector2(26,y+16),US,1.15); t(Vector2(46,y+14),q.name,TX,12,true); if q.sk>0: st.chev(Vector2(156,y+15),q.sk,Color(1,.84,.42),.8)
		t(Vector2(168,y+14),str(q.so%10) if q.so<11 else "",DIM,10,false,2,20)
		if q is Squad:
			for i in q.m.size():
				var u:Unit=q.m[i]; var c:=Color(.45,.80,.45) if u.st==Unit.ALIVE else Color(.4,.62,.95) if u.st==Unit.RIDE else (Color(1,.62,.15) if u.st==Unit.DOWN else Color(.28,.28,.28)); if u.st==Unit.ALIVE and u.supp>.6: c=Color(.95,.85,.35)
				rec(Rect2(46+i*17,y+20,14,7),Color(0,0,0,.6)); rec(Rect2(46+i*17,y+20,14*(u.hp/100.0 if u.st==Unit.ALIVE or u.st==Unit.RIDE else 1.0),7),c)
		else: bar(Rect2(46,y+20,110,7),q.hp/q.mhp,Color(.45,.80,.45) if q.hp>q.mhp*.45 else Color(1,.55,.2))
		y+=37; if y>H-250: break
	# --- mini map
	var ms:=200.0; if not clip.is_empty() and not clip.mua: ms=0.0
	miniR=Rect2(W-ms-8,8,ms,ms); panel(miniR); var k:=ms/192.0; var O:=miniR.position+Vector2.ONE*ms/2
	for b in s.town.blds: var rr:Rect2=b.rect(); rec(Rect2(O+rr.position*k,rr.size*k),Color(.52,.52,.50,.9) if not b.collapsed else Color(.28,.22,.19))
	st.land(miniR,Biome.P,Color(.75,.75,.75,.25))
	for it in s.works.items: if it.done and (it.team==me or it.k!="mine"): rec(Rect2(O+Vector2(it.p.x,it.p.z)*k-Vector2.ONE*(1.0 if Works.K[it.k].l>0 else 2.6),Vector2.ONE*(2.0 if Works.K[it.k].l>0 else 5.2)),Color(hue(it),.75),Works.K[it.k].l>0)
	for fl in s.town.flags: var c:=Color(.8,.8,.8) if fl.own<0 else CT[fl.own] as Color; cir(O+Vector2(fl.p.x,fl.p.z)*k,5,Color(0,0,0,.6)); t(O+Vector2(fl.p.x,fl.p.z)*k+Vector2(-6,4),fl.name,c,11,true,1,12)
	for u in s.units: if u.st==Unit.ALIVE and (u.team==me or u.seen>0): rec(Rect2(O+Vector2(u.pos.x,u.pos.z)*k-Vector2.ONE,Vector2(2.4,2.4)),hue(u.sq))
	for v in s.vehs: if not v.dead and (v.team==me or v.seen>0): rec(Rect2(O+Vector2(v.pos.x,v.pos.z)*k-Vector2(2.5,2.5),Vector2(5,5)),hue(v))
	for q in g.war.aims(): var mp:Vector2=O+Vector2(q[0].x,q[0].z)*k; var fz:=fmod(s.time*1.1,1); arc_(mp,6+6*fz,0,TAU,22,Color(EN if q[1] else Color(.45,.85,1),1-fz),2,true); arc_(mp,5,0,TAU,18,EN if q[1] else Color(.45,.85,1),1.6,true)
	if g.war.tw: for q in g.war.tw.marks(): var mp:Vector2=O+Vector2(q[0].x,q[0].z)*k; arc_(mp,maxf(4,q[1]*k),0,TAU,20,q[2],1.8,true)
	for p in s.pings: if s.time-p[1]<7: var mp:Vector2=O+Vector2(p[0].x,p[0].z)*k; for i in 2: arc_(mp,4+12*fmod(s.time*1.2+i*.5,1),0,TAU,20,Color(US if p[2]==s.seat else ALLY,1-fmod(s.time*1.2+i*.5,1)),2,true)
	for b in bars(s): arc_(O+Vector2(b[0].x,b[0].z)*k,10*k+2*fmod(s.time*2,1),0,TAU,20,Color(1,.25,.15),2,true)
	for id in s.marks: # phao dich da lo: vong do nhap nhay
		var mk=s.marks[id]; var a:=clampf(1.2-(s.time-mk[1])/60.0,.35,1.0); var mp:Vector2=(O+Vector2(mk[0].x,mk[0].z)*k).clamp(miniR.position+Vector2(6,6),miniR.end-Vector2(6,6)); arc_(mp,5+3.5*fmod(s.time*1.3,1),0,TAU,20,Color(1,.25,.15,a),2,true); cir(mp,2.6,Color(1,.25,.15,a))
	var vp:=PackedVector2Array(); for c in [Vector2(0,0),Vector2(W,0),Vector2(W,H),Vector2(0,H),Vector2(0,0)]: var q:Vector3=g.rig.ground_at(c); vp.append((O+Vector2(q.x,q.z)*k).clamp(miniR.position,miniR.end))
	pln(vp,Color(1,1,1,.6),1)
	# --- bang mua va xay: 4 the
	if g.touch: g.th.column(W,ms,tu); g.th.buy(W,ms)
	elif ms>0 and (tu==null or not tu.hide("mua")):
		var x:=W-ms-8; y=ms+16; var L:Array=LS[g.tab]; panel(Rect2(x,y,ms,54+L.size()*28)); var dm:="%d điểm"%int(s.pts[s.seat]); t(Vector2(x+10,y+17),dm,ACC,14,true); t(Vector2(x+15+bf.get_string_size(dm,0,-1,14).x,y+17),nhip(s),DIM,10); t(Vector2(x+104,y+17),"quân %d/%d"%[s.pop(s.seat),s.limit],DIM if s.pop(s.seat)<s.limit else EN,12,false,2,88)
		for q in 4: var r:=Rect2(x+6+q*47.5,y+23,46,21); button(r,"tab:%d"%q,g.tab==q); t(r.position+Vector2(0,14),["Quân","Xe","Công sự","Căn cứ"][q],TX if g.tab==q else DIM,10,false,1,46)
		for i in L.size():
			var kk:String=L[i]; var B:=Works.K.has(kk); var c:int=Works.K[kk].c if B else s.KIND[kk][2]; var en:bool=s.pts[s.seat]>=c and (B or s.pop(s.seat)<s.limit); var r:=Rect2(x+8,y+48+i*28,184,25); var h:=button(r,("b:" if B else "buy:")+kk,g.mode=="b:"+kk,en); icon(kk,r.position+Vector2(17,12),TX if en else Color(.4,.4,.4)); t(r.position+Vector2(34,17),Works.K[kk].n if B else s.KIND[kk][0],TX if en else Color(.45,.45,.45),12); t(r.position+Vector2(132,17),str(c),ACC if en else (EN if s.pts[s.seat]<c else Color(.45,.4,.3)),12,true,2,46)
			if h: var tx:String=Works.K[kk].d if B else {rifle="6 người, có quân y và lính cứu thương",mg="2 súng máy, áp chế mạnh",at="2 RPG, diệt xe",eng="Đào hào và xây nhanh gấp đôi",apc="Pháo tự động, chở 8 người",truck="Cấp đạn, sửa xe, chở 10 người",tank="Phá nhà và diệt xe",sph="Bắn cầu vồng, cần người quan sát",drone="Bay cao, soi địch cho pháo",fpv="Lao vào mục tiêu rồi nổ"}[kk]; tx=("" if en else ("Còn thiếu %d điểm · "%ceil(c-s.pts[s.seat]) if s.pts[s.seat]<c else "Đã đủ quân, chờ có chỗ trống · "))+tx; var tw:=f.get_string_size(tx,0,-1,13).x+16; rec(Rect2(x-tw-6,r.position.y+2,tw,20),BG); t(Vector2(x-tw+2,r.position.y+16),tx,TX,13)
	_goals(s,W); _twist(W,H)
	# --- nhat ky
	y=H-16.0
	for m in range(s.msgs.size()-1,-1,-1):
		var q=s.msgs[m]; var al:=clampf(9-(s.time-q[0]),0,1); if al<=0: break
		var cc:Color=q[3]; cc.a=al; var mr:=Rect2(8,y-13,f.get_string_size(q[1],0,-1,12).x+14,18); var ov:bool=q[2]!=null and mr.has_point(g.mouse)
		rec(mr,Color(.24,.22,.14,.9*al) if ov else Color(0,0,0,.5*al)); t(Vector2(15,y),q[1],Color(1,1,1,al) if ov else cc,12); y-=20 # tin co vi tri: bam de bay toi
		if q[2]!=null and s.over<0: btn.append([mr,"at:%.1f:%.1f"%[q[2].x,q[2].z],true])
	# --- thanh lenh
	if g.touch:
		if tu==null or not tu.hide("ord"): g.th.bar(W,H)
		g.th.hint(W,H)
	elif g.sel.size()>0 and (tu==null or not tu.hide("ord")):
		var os:=[["run","Chạy thẳng","C"],["stop","Dừng","X"],["fire","Bắn vào","F"],["hold","Bắn tự do" if g.held() else "Ngừng bắn","V"],["retreat","Rút lui","B"],["unload","Xuống xe","U"]]
		for q in os: q[2]=Cfg.key(q[0])
		if not g.sel.any(func(q): return q is Vehicle and q.cargo.size()>0): os.pop_back()
		var bw:=92.0; var x0:=W/2-os.size()*(bw+4)/2; panel(Rect2(x0-8,H-82,os.size()*(bw+4)+12,74)); t(Vector2(x0,H-66),g.describe(),TX,13,false,0,os.size()*(bw+4))
		for j in os.size(): var r:=Rect2(x0+j*(bw+4),H-56,bw,40); button(r,"ord:"+os[j][0],g.mode==os[j][0]); t(r.position+Vector2(0,17),os[j][1],TX,11,true,1,bw); t(r.position+Vector2(0,33),os[j][2],DIM,10,false,1,bw)
	if md==0: _chuot()
	if g.war.net:
		var ns:String=g.war.net.status(); if ns!="": var ny:=88.0 if g.war.co else 64.0; panel(Rect2(W/2-270,ny,540,30)); t(Vector2(W/2-270,ny+20),ns,ACC,14,true,1,540)
		var pg:int=g.war.net.ping(); if pg>=0: t(Vector2(W-150,H-26),"ping %d ms"%pg,Color(.1,.1,.12,.8) if pg<150 else Color(.8,.1,.05),11,false,2,142)
	if Cfg.v.fps: t(Vector2(W-150,H-10),"%d FPS · %.1fx"%[Engine.get_frames_per_second(),Engine.time_scale],Color(.1,.1,.12,.8),11,false,2,142)
	if tu and g.state=="play": st.tutor(W,H,tu)
	if g.state=="play" and s.over<0: st.radio(W,H); st.intro(W,H)
	if not clip.is_empty(): st.pointer(clip)
	if g.state=="pause": btn.clear(); rec(Rect2(0,0,W,H),Color(0,0,0,.55)); _pause(W,H)
	elif s.over>=0 and g.war.cf.get("mode","")=="mission": btn.clear(); st.finish(W,H)
	elif s.over>=0 and g.war.co and g.war.M.size()>0: btn.clear(); cd.finish(W,H)
	elif s.over>=0 and g.war.tut: btn.clear(); st.tut_done(W,H)
	elif s.over>=0:
		btn.clear(); var win:bool=s.over==me; rec(Rect2(0,H/2-90,W,200 if g.war.why!="" else 180),Color(0,0,0,.76)); t(Vector2(0,H/2+20),g.war.why,TX,15,true,1,W); t(Vector2(0,H/2-34),"CHIẾN THẮNG" if win else "THẤT BẠI",ACC if win else EN,38,true,1,W); t(Vector2(0,H/2-2),"Trận kéo dài %d:%02d · Ta mất %d người, địch mất %d · Cứu sống %d"%[int(s.time)/60,int(s.time)%60,s.lost[me],s.lost[1-me],s.stat.healed],TX,14,false,1,W)
		var A:=[["menu","Về menu"]]; var nt=g.war.net
		if nt==null: A.push_front(["again","Đánh lại"])
		elif nt.linked and not nt.left: A.push_front(["net:re",("Đấu lại" if nt.host else ("Đã rủ đấu lại" if nt.want else "Rủ đấu lại"))]); if nt.want and nt.host: t(Vector2(0,H/2+100),"%s muốn đấu lại"%nt.pname,ACC,15,true,1,W)
		var x2:=W/2-A.size()*85; for q in A: button(Rect2(x2,H/2+(24 if g.war.why=="" else 44),160,36),q[0]); t(Vector2(x2,H/2+(47 if g.war.why=="" else 67)),q[1],TX,14,true,1,160); x2+=170
func _chuot()->void: # chu di theo con tro
	if g.touch or g.mode.begins_with("b:") and chu_().solid(g.mouse): pass
	elif g.mode.begins_with("b:"): var K:Dictionary=Works.K[g.mode.substr(2)]; t(g.mouse+Vector2(16,-6),("%s: giữ chuột trái và kéo thành đường" if K.l>0 else "%s: bấm để đặt, giữ và kéo để xoay hướng")%K.n,ACC,12,true)
	elif g.mode!="" and not g.mode.begins_with("tw:"): t(g.mouse+Vector2(16,-6),"Chọn mục tiêu bắn" if g.mode=="fire" else "Chọn nơi chạy tới, không dừng bắn",ACC,12,true)
	elif g.hover_b and g.sel.size()>0: t(g.mouse+Vector2(16,-6),"Vào nhà · tầng %d/%d  (%s/%s đổi tầng)"%[g.floor_+1,g.hover_b.fl,Cfg.key("up"),Cfg.key("down")],TX,12,true)
	if md==2 and g.mode.begins_with("tw:") and not g.touch: t(g.mouse+Vector2(16,-6),Twist.AB[g.mode.substr(3)][2],ACC,12,true)
func hue(q)->Color: # mau theo ghe: minh, dong doi, hai chi huy dich
	var s:Sim=g.sim; return US if q.seat==s.seat else (ALLY if q.team==s.me else (EN2 if q.seat==3 else EN))
func _mate(s:Sim,W:float,fw:float)->void: # dai dong doi: ten, so doi, diem, nut gui diem
	var o:=s.seat^2; var n:=0; for q in s.squads: n+=int(q.seat==o and not q.living().is_empty())
	for v in s.vehs: n+=int(v.seat==o and not v.dead and not v.auto and v.kind!="hmg")
	var hh:=48.0 if g.touch else 26.0; var bw:=150.0 if g.touch else 106.0; var ty:=hh*.5+5; var r:=Rect2(W/2-190-fw,57 if g.war.M.is_empty() else 8,380+fw*2,hh); panel(r); cir(r.position+Vector2(13,hh*.5),5,ALLY); t(r.position+Vector2(25,ty),g.war.mate().left(16),ALLY,13,true); t(r.position+Vector2(r.size.x-bw-162,ty),("%d đội · %d điểm" if g.touch else "%d đơn vị · %d điểm")%[n,int(s.pts[o])],TX,12,false,2,150)
	var b:=Rect2(r.end.x-bw-4,r.position.y+3,bw,hh-6); button(b,"gift",false,s.pts[s.seat]>=50); t(b.position+Vector2(0,(hh-6)*.5+4),"Gửi 50 điểm",TX if s.pts[s.seat]>=50 else DIM,13 if g.touch else 11,true,1,bw)
func _twist(W:float,H:float)->void: # nut rieng cua nhiem vu, nam tren thanh lenh
	var w=g.war.tw; if w==null or g.state!="play" or g.sim.over>=0: return
	var L:Array=w.btns(); if L.is_empty(): return
	var bw:=136.0; var x0:=W/2-L.size()*(bw+6)/2; var y:=H-(134.0 if g.sel.size()>0 else 54.0)-(16.0 if g.touch else 0.0)
	for i in L.size():
		var k:String=L[i]; var q:Array=Twist.AB[k]; var r:=Rect2(x0+i*(bw+6),y,bw,40); pans.append(r); rec(r,Color(.05,.06,.07,.92)); var on:bool=g.mode=="tw:"+k; var hv:=button(r,"tw:"+k,on); rec(r,ACC if on or fmod(g.sim.time,1.4)<.7 and g.sim.time<14 else Color(ACC,.55),false,2)
		var n:int=w.x.ab[k]; t(r.position+Vector2(0,25),q[0]+("  ×%d"%n if n>1 else ""),ACC,13,true,1,bw)
		if hv: var tw_:=f.get_string_size(q[2],0,-1,12).x+20; rec(Rect2(W/2-tw_/2,y-28,tw_,23),BG); t(Vector2(W/2-tw_/2+10,y-12),q[2],TX,12)
	if md==0 and g.mode.begins_with("tw:") and not g.touch: t(g.mouse+Vector2(16,-6),Twist.AB[g.mode.substr(3)][2],ACC,12,true)
func _goals(s:Sim,W:float)->void: # muc tieu nhiem vu, buoc huan luyen
	var w:War=g.war; var y:=8.0 if not w.co else (63.0 if g.touch else 41.0)
	if w.tut: return
	elif not w.M.is_empty():
		var st:=w.status(); var L:Array=w.M.goal; var tw:=250.0; for q in L: tw=maxf(tw,f.get_string_size(q,0,-1,12).x+44)
		var nt:String=w.tw.note() if w.tw else ""; if nt!="": tw=maxf(tw,bf.get_string_size(nt,0,-1,12).x+34)
		var hh:=12+L.size()*19+(20 if st!="" else 0)+(20 if nt!="" else 0); panel(Rect2(W/2-tw/2,y,tw,hh))
		for i in L.size(): var c:=ACC if w.done[i] else TX; rec(Rect2(W/2-tw/2+12,y+11+i*19,9,9),c,w.done[i],1.4 if not w.done[i] else -1.0); t(Vector2(W/2-tw/2+30,y+20+i*19),L[i],c,12)
		if st!="": t(Vector2(W/2-tw/2,y+20+L.size()*19),st,ACC,13,true,1,tw)
		if nt!="": t(Vector2(W/2-tw/2,y+20+L.size()*19+(20 if st!="" else 0)),nt,Color(.55,.85,1),12,true,1,tw)
func nhip(s:Sim)->String: return ("+%.1f/s"%s.rt[s.seat]).replace(".",",") if not s.puppet and s.rt[s.seat]>0 else ""
func bars(s:Sim)->Array: # vong phao sap roi, ca hai may deu thay
	if s.puppet: return s.nbars
	var o:=[]; for a in s.ais: o.append_array(a.bars)
	return o
func _world(s:Sim)->void:
	var me:int=s.me; _place(s); _reach(s)
	for q in g.sel:
		if q is Squad:
			for u in q.m:
				if u.st==Unit.DEAD: continue
				ring(u.pos,.55,Color(.55,.78,1,.9) if u.st==Unit.ALIVE else Color(1,.6,.2))
				if u.pi<u.path.size(): var e:Vector3=u.path[-1]; ring(e,.3,Color(.7,.9,1,.65),1.2)
		else:
			ring(q.pos*Vector3(1,0,1),3.3 if not q.air else 1.2,Color(.55,.78,1,.9),2)
			if q.air: lin(scr(q.pos*Vector3(1,0,1)),scr(q.pos),Color(.55,.78,1,.5),1,true)
			if q.pi<q.path.size(): ring(q.path[-1]*Vector3(1,0,1),1.5,Color(.7,.9,1,.65))
		if q is Vehicle and q.gp: var p:=scr(q.gp); arc_(p,9,0,TAU,20,EN,2,true); lin(p-Vector2(13,0),p+Vector2(13,0),EN,1.5); lin(p-Vector2(0,13),p+Vector2(0,13),EN,1.5)
	for id in s.marks:
		var mk=s.marks[id]; var p:=scr(mk[0]); var R:=Rect2(Vector2(190,80),size-Vector2(400,150)); var a:=clampf(1.2-(s.time-mk[1])/60.0,.4,1.0); var c:=Color(1,.27,.16,a)
		if R.has_point(p): ring(mk[0]*Vector3(1,0,1),4.2+sin(s.time*4)*.35,c,2.5); t(p+Vector2(-60,34),"PHÁO ĐỊCH",c,12,true,1,120)
		else: # ngoai man hinh: mui ten o mep
			var o:=R.get_center(); var dv:=(p-o).normalized(); var e:=o+dv*minf(R.size.x*.5/maxf(.001,absf(dv.x)),R.size.y*.5/maxf(.001,absf(dv.y))); var n:=Vector2(-dv.y,dv.x)
			pol(PackedVector2Array([e+dv*13,e-dv*7+n*9,e-dv*7-n*9]),c); t(e-dv*22+Vector2(-50,5),"pháo địch",c,11,true,1,100)
	if g.war.tw: for q in g.war.tw.marks():
		ring(q[0],q[1],q[2],2.2); if q[3]!="": t(scr(q[0]+Vector3(0,3.4,0))+Vector2(-70,0),q[3],q[2],12,true,1,140)
	for p in s.pings: if s.time-p[1]<7: var pc:=US if p[2]==s.seat else ALLY; ring(p[0],1.2+3*fmod(s.time*1.2,1),Color(pc,1-fmod(s.time*1.2,1)),3); var pp:=scr(p[0]+Vector3(0,4.5+.5*sin(s.time*6),0)); pol(PackedVector2Array([pp,pp+Vector2(-11,-18),pp+Vector2(11,-18)]),pc)
	for b in bars(s): ring(b[0],10,Color(1,.25,.16),2.6); t(scr(b[0]+Vector3(0,3,0))+Vector2(-70,0),"đạn pháo sau %d"%ceil(b[1]-s.time) if b[1]>s.time else "đang pháo",Color(1,.4,.3),13,true,1,140)
	for u in s.units:
		if u.st==Unit.DOWN and (u.team==me or u.seen>0):
			var p:=scr(u.pos+Vector3(0,1.2,0)); cir(p,7,Color(0,0,0,.65)); arc_(p,7,-PI/2,-PI/2+TAU*clampf(u.bleed/60,0,1),20,Color(1,.6,.15),2,true); lin(p-Vector2(3,0),p+Vector2(3,0),Color(1,.3,.25),2); lin(p-Vector2(0,3),p+Vector2(0,3),Color(1,.3,.25),2)
	for q in s.squads+s.vehs:
		if q is Squad and q.alive().is_empty() or q is Vehicle and (q.dead or (q.team!=me and q.seen<=0) or (q.kind=="hmg" and q.crewed and q.hp>=q.mhp)): continue
		if q is Squad and q.team!=me and not q.m.any(func(u): return u.st==Unit.ALIVE and u.seen>0): continue
		var c:=hue(q); var p:=scr((q.center() if q is Squad else q.pos)+Vector3(0,4.2 if q is Squad else (5.0 if not q.air and q.kind!="hmg" else 2.0),0)); var on:bool=g.sel.has(q); rec(Rect2(p-Vector2(14,9),Vector2(28,18)),Color(.05,.06,.07,.82)); rec(Rect2(p-Vector2(14,9),Vector2(28,18)),Color.WHITE if on else c,false,2 if on else 1); icon(q.kind,p,c,.9); if q.sk>0: st.chev(p+Vector2(0,-13),q.sk,Color(1,.84,.42),.9)
		if q is Squad and q.team==me and q.alive().size()*2<=q.alive().filter(func(u): return u.mags<=1 and u.w!=3 or u.w==3 and u.rock<=0).size()*2+0 and q.kind!="eng": t(p+Vector2(-40,-13),"hết đạn",Color(1,.6,.3),10,true,1,80)
		if q is Vehicle and q.kind=="hmg" and q.team==me and not q.crewed: t(p+Vector2(-60,-13),"cần lính giữ",Color(1,.7,.35),10,true,1,120)
		if q is Vehicle and q.cargo.size()>0 and q.team==me: t(p+Vector2(-40,-13),"%d người"%q.aboard(),Color(.6,.8,1),10,true,1,80)
		if q is Vehicle and q.hp<q.mhp: bar(Rect2(p+Vector2(-14,10),Vector2(28,3)),q.hp/q.mhp,Color(.5,.85,.5))
	for fl in s.town.flags: var p:=scr(fl.p+Vector3(0,8.6,0)); t(p+Vector2(-20,0),fl.name,Color(.15,.15,.17) if fl.own<0 else [Color(.1,.25,.7),Color(.7,.1,.08)][fl.own if me==0 else 1-fl.own],18,true,1,40); ring(fl.p,12,Color(.3,.3,.35,.35) if fl.own<0 else Color([US,EN][fl.own if me==0 else 1-fl.own],.45),1.5)
	if g.face_on: var a:=scr(g.r0); lin(a,g.mouse,ACC,2,true); cir(a,4,ACC)
static var V72:PackedVector2Array
func V24_()->PackedVector2Array:
	if V72.is_empty(): for i in 73: V72.append(Vector2(cos(i*TAU/72),sin(i*TAU/72)))
	return V72
func _reach(s:Sim)->void: # vong tam ban cua quan dang chon; nhieu doi thi chi ve vien ngoai chung
	var C:=[]; for q in g.sel: var r:=s.reach(q); if r>0: C.append([(q.center() if q is Squad else q.pos)*Vector3(1,0,1),r])
	for c in C:
		truc(); var o0:=scr(c[0]); if C.size()==1: pln(Transform2D(bx*c[1],bz*c[1],o0)*V24_(),Color(.05,.08,.12,.55),4.0); pln(Transform2D(bx*c[1],bz*c[1],o0)*V24_(),Color(.62,.84,1,.85),2.0); continue
		for i in 72:
			var a:=i*TAU/72; var p:Vector3=c[0]+Vector3(cos(a),0,sin(a))*c[1]; var q:Vector3=c[0]+Vector3(cos(a+.052),0,sin(a+.052))*c[1]
			if C.any(func(o): return o!=c and o[0].distance_squared_to(p)<(o[1]-.2)*(o[1]-.2)): continue
			var u:=scr(p); var v:=scr(q); if Rect2(Vector2(-60,-60),size+Vector2(120,120)).has_point(u): lin(u,v,Color(.05,.08,.12,.55),4.0); lin(u,v,Color(.62,.84,1,.85),2.0)
func _place(s:Sim)->void: # xem truoc cho dat, thanh tien do xay
	var want:=""; var L:=[]
	if g.mode.begins_with("b:") and g.state=="play":
		var k:String=g.mode.substr(2); var m:Vector3=g.rig.ground_at(g.mouse); L=s.works.pieces(k,g.ba if g.bpress else m,m); want=k+str(L)
	if want!=gkey:
		gkey=want; for n in ghosts: n.queue_free()
		ghosts.clear()
		if want!="":
			var k:String=g.mode.substr(2); var c:=0.0
			for q in L: c+=Works.K[k].c; var ok:bool=s.works.ok(s.me,k,q[0],q[1]) and c<=s.pts[s.seat]; var n:=MeshInstance3D.new(); n.mesh=s.works.preview(k); n.material_override=s.works.ghost if ok else s.works.bad; n.position=q[0]; n.rotation.y=q[1]; n.cast_shadow=0; s.works.add_child(n); ghosts.append(n)
	if L.size()>0: t(g.mouse+Vector2(16,12),"%d điểm"%(L.size()*Works.K[g.mode.substr(2)].c),TX,11)
	for i in s.works.items:
		if i.team!=s.me and not i.done: continue
		if not i.done and i.prog>0: bar(Rect2(scr(i.p+Vector3(0,.6,0))-Vector2(16,2),Vector2(32,4)),i.prog,Color(.5,.75,1))
		elif i.done and i.k=="hq" and i.team!=s.me and g.war.M.get("win","")=="hq":
			var hp:=scr(i.p+Vector3(0,5.5,0)); t(hp+Vector2(-110,-6),"SỞ CHỈ HUY ĐỊCH %d%%"%ceil(i.hp/i.mhp*100),Color(1,.42,.3),13,true,1,220); bar(Rect2(hp-Vector2(45,0),Vector2(90,6)),i.hp/i.mhp,Color(1,.35,.25))
		elif i.done and i.hp<i.mhp and Works.K[i.k].l<=0 and i.v==null: bar(Rect2(scr(i.p+Vector3(0,3.4,0))-Vector2(22,2),Vector2(44,4)),i.hp/i.mhp,Color(.5,.85,.5))
func big(r:Rect2,id:String,s:String,c:=TX,en:=true,z:=14)->void: button(r,id,false,en); t(r.position+Vector2(0,r.size.y*.5+z*.36),s,c if en else Color(.42,.42,.42),z,true,1,r.size.x)
func _pause(W:float,H:float)->void:
	if g.page=="set": _settings(W/2-330,H/2-250); return
	if g.page=="help": bk.draw(W,H); return
	var x:=W/2-120; var y:=H/2-172; t(Vector2(0,y),"TẠM DỪNG" if g.war.net==null else "MENU (trận vẫn chạy)",TX,28,true,1,W); y+=26
	var A:=[["resume","Tiếp tục"]]
	if g.war.net==null: A.append_array([["save:1","Lưu vào ô 1"],["save:2","Lưu vào ô 2"],["again","Chơi lại từ đầu"]])
	A.append_array([["pg:help","Sách hướng dẫn"],["pg:set","Cài đặt"],["menu","Về menu chính"],["quit","Thoát game"]])
	if Net.web(): A.pop_back()
	for q in A: big(Rect2(x,y,240,36),q[0],q[1]); y+=43
	if g.info!="": t(Vector2(0,y+16),g.info,ACC,13,false,1,W)
func slider(x:float,y:float,n:String,k:String,mx:=1.0)->void:
	t(Vector2(x,y+12),n,TX,12); var r:=Rect2(x+150,y,170,16); btn.append([r,"sl:"+k,true]); rec(Rect2(r.position+Vector2(0,6),Vector2(170,4)),Color(.2,.22,.23)); var u:float=Cfg.v[k]/mx; rec(Rect2(r.position+Vector2(0,6),Vector2(170*u,4)),ACC); cir(r.position+Vector2(170*u,8),6,TX); t(Vector2(x+326,y+12),"%d%%"%int(Cfg.v[k]*100),DIM,11,false,2,36)
func opts(x:float,y:float,n:String,k:String,L:Array)->void:
	t(Vector2(x,y+13),n,TX,12); for i in L.size(): var w:=170.0/L.size(); var r:=Rect2(x+150+i*w,y-2,w-3,20); button(r,"op:%s:%d"%[k,i],Cfg.v[k]==i); t(r.position+Vector2(0,14),L[i],TX,10,Cfg.v[k]==i,1,w-3)
func tog(x:float,y:float,n:String,k:String)->void: t(Vector2(x,y+13),n,TX,12); var r:=Rect2(x+150,y-2,56,20); button(r,"tg:"+k,Cfg.v[k]); t(r.position+Vector2(0,14),"Bật" if Cfg.v[k] else "Tắt",TX,10,true,1,56)
func _set_touch()->void: # trang cai dat cho ngon tay: nut to, bo cot phim
	var W:=size.x; var H:=size.y; var x:=W/2-500; var y:=H/2-300; panel(Rect2(x-24,y-20,1048,640),Color(.045,.055,.065,.96)); t(Vector2(x,y+16),"CÀI ĐẶT",TX,24,true); y+=44; var y0:=y
	for q in [["Âm lượng tổng","vol",1.0],["Súng, nổ, xe","sfx",1.0],["Gió nền","wind",1.0],["Nút bấm, bộ đàm","ui",1.0],["Độ phân giải 3D","scale",1.0],["Tốc độ nhìn quanh","cam",2.0]]:
		t(Vector2(x,y+20),q[0],TX,14); t(Vector2(x+410,y+20),"%d%%"%int(Cfg.v[q[1]]*100),DIM,14,false,2,60); var r:=Rect2(x,y+26,470,44); btn.append([r,"sl:"+q[1],true]); var u:float=Cfg.v[q[1]]/q[2]; rec(Rect2(x,y+45,470,6),Color(.2,.22,.23)); rec(Rect2(x,y+45,470*u,6),ACC); cir(Vector2(x+470*u,y+48),13,TX); y+=82
	x+=530; y=y0
	for q in [["Bóng đổ","shadow",["Tắt","Vừa","Nét"]],["Khói lửa, mảnh văng","fxq",["Ít","Vừa","Nhiều"]],["Điều khiển cảm ứng","touch",["Tự nhận","Bật","Tắt"]]]:
		t(Vector2(x,y+20),q[0],TX,14)
		for i in 3: var r:=Rect2(x+i*158,y+28,152,46); button(r,"op:%s:%d"%[q[1],i],Cfg.v[q[1]]==i); t(r.position+Vector2(0,29),q[2][i],TX,14,true,1,152)
		y+=88
	for q in [["Tuyết, mưa, cát bay","snow"],["Hiện số khung hình (FPS)","fps"]]: t(Vector2(x,y+30),q[0],TX,14); var r:=Rect2(x+316,y,152,46); button(r,"tg:"+q[1],Cfg.v[q[1]]); t(r.position+Vector2(0,29),"Bật" if Cfg.v[q[1]] else "Tắt",TX,14,true,1,152); y+=56
	big(Rect2(x+236,H/2+246,232,54),"pg:main","Quay lại",ACC,true,17)
func _settings(x:float,y:float)->void:
	if g.touch: _set_touch(); return
	panel(Rect2(x-20,y-20,720,540),Color(.045,.055,.065,.94)); t(Vector2(x,y+8),"CÀI ĐẶT",TX,20,true); y+=34; var y0:=y
	t(Vector2(x,y),"Âm lượng",ACC,12,true); y+=12
	for q in [["Tổng","vol"],["Súng, nổ, xe","sfx"],["Gió nền","wind"],["Nút bấm, bộ đàm","ui"]]: slider(x,y,q[0],q[1]); y+=25
	y+=16; t(Vector2(x,y),"Đồ họa",ACC,12,true); y+=14
	opts(x,y,"Bóng đổ","shadow",["Tắt","Vừa","Nét"]); y+=26; opts(x,y,"Khói lửa, mảnh văng","fxq",["Ít","Vừa","Nhiều"]); y+=26; opts(x,y,"Khử răng cưa","msaa",["Tắt","2x","4x"]); y+=28; slider(x,y,"Độ phân giải 3D","scale"); y+=26
	for q in [["Tuyết, mưa, cát bay","snow"],["Đồng bộ dọc","vsync"],["Toàn màn hình","full"],["Hiện số khung hình (FPS)","fps"]]: tog(x,y,q[0],q[1]); y+=26
	y+=14; t(Vector2(x,y),"Camera",ACC,12,true); y+=12; slider(x,y,"Tốc độ di chuyển","cam",2.0); y+=26; tog(x,y,"Cuộn khi chạm mép","edge"); y+=26; opts(x,y,"Điều khiển cảm ứng","touch",["Tự nhận","Bật","Tắt"])
	y=y0; x+=390; t(Vector2(x,y),"Phím",ACC,12,true); t(Vector2(x+60,y),"bấm vào ô rồi nhấn phím mới",DIM,11); y+=10
	for a in Cfg.ACTS: t(Vector2(x,y+13),a[1],TX,11); var r:=Rect2(x+170,y,104,18); var on:bool=g.bindk==a[0]; button(r,"key:"+a[0],on); t(r.position+Vector2(0,13),"nhấn phím..." if on else Cfg.key(a[0]),ACC if on else TX,10,true,1,104); y+=22
	big(Rect2(x+170,y+4,104,22),"defkeys","Về mặc định",DIM,true,10); big(Rect2(x-390,y0+452,140,30),"pg:main","Quay lại")
	if not Net.web(): tog(x-230,y0+457,"Tự tải bản mới","upd")
func _menu(W:float,H:float)->void:
	if g.page=="camp": st.chapters(W,H); return
	if g.page=="chap": st.chapter(W,H); return
	if g.page=="doi": st.squad_page(W,H); return
	if g.page=="cd" or g.page=="net" and Net.live and Net.live.inlob and Cdich.on(Net.live.map): cd.draw(W,H); return
	rec(Rect2(0,0,W,H),Color(.03,.05,.08,.35))
	if g.page=="set": _settings(W/2-330,H/2-250); return
	if g.page=="main": _main(W,H); return
	if g.page=="help": bk.draw(W,H); return
	if g.page=="net": st.net_page(W,H); return
	st.quad(Rect2(0,0,820,H),Color(.02,.03,.04,.94),Color(.02,.03,.04,0),Color(.02,.03,.04,0),Color(.02,.03,.04,.94)); rec(Rect2(70,0,520,H),Color(.03,.04,.05,.62)); rec(Rect2(70,0,3,H),ACC); st.t(Vector2(100,100),{skir="Đánh nhanh",load="Tải trận",net="Chơi mạng",help="Cách chơi"}.get(g.page,""),46); var y:=140.0
	match g.page:
		"skir":
			m(Vector2(102,y),"Độ khó",TX,13,true); y+=12
			for i in 4: var r:=Rect2(102+i*108,y,102,36); button(r,"df:%d"%i,g.diff==i); t(r.position+Vector2(0,23),War.DIFF[i],TX,13,true,1,102)
			y+=62; for l in [["Địch bắn kém, chỉ có nửa số quân, đứng yên phút đầu.","Bạn được thêm nhiều điểm tiếp viện."],["Địch biết đánh vòng sườn, rút lui, xây công sự.",""],["Địch dùng pháo, chọn sườn yếu, chờ đủ quân mới đánh.","Quân địch gần ngang bạn."],["Như Khó, phản ứng nhanh hơn, bắn chính xác hơn","và đông ngang bạn."]][g.diff]: m(Vector2(102,y),l,DIM,13); y+=20
			m(Vector2(102,y+14),"Giữ nhiều cờ hơn để rút cạn quân lực địch, hoặc đánh tan họ.",DIM,13); y+=44
			m(Vector2(102,y),"Bản đồ",TX,13,true); y+=12
			for i in 5: var k:String=Biome.ORDER[i]; var r:=Rect2(102+i*92,y,87,54); st.cover(k,r,Color.WHITE if g.mapk==k else Color(.45,.45,.45)); rec(r,ACC if g.mapk==k else BD,false,2 if g.mapk==k else 1); btn.append([r,"mp:"+k,true]); m(Vector2(r.position.x,r.end.y+15),Biome.NAME[k],TX if g.mapk==k else DIM,10,false,1,87)
			y+=92
			big(Rect2(102,y,200,46),"go:sk","VÀO TRẬN",ACC,true,16); big(Rect2(314,y,140,46),"pg:main","Quay lại")
		"load":
			for q in ["nhanh","1","2"]: var en:=Store.has(q); button(Rect2(102,y,456,48),"go:load:"+q,false,en); m(Vector2(116,y+20),Store.label(q),TX if en else DIM,14,true); m(Vector2(116,y+38),Store.info(q) if en else "trống",DIM,12); y+=56
			m(Vector2(102,y+14),"Trong trận: %s lưu nhanh, %s tải nhanh, hoặc lưu vào ô ở menu Esc."%[Cfg.key("save"),Cfg.key("load")],DIM,12); big(Rect2(102,y+34,140,32),"pg:main","Quay lại")
		"help": pass
func m(p:Vector2,s:String,c:=TX,z:=12,b:=false,al:=0,w:=-1.0)->void: st.t(p,s,z+3,c,b,al,w)
func _main(W:float,H:float)->void: # menu chinh, cung kieu voi cot truyen
	var c:=st.cur(); var C:Dictionary=Story.CH[c/5]; st.quad(Rect2(0,0,W*.72,H),Color(.02,.03,.04,.95),Color(.02,.03,.04,0),Color(.02,.03,.04,0),Color(.02,.03,.04,.95)); st.fall(Biome.cur,Rect2(0,0,W,H),40,.6)
	st.t(Vector2(72,74),st.ls("TIỂU ĐOÀN SÓI"),16,C.ac); st.t(Vector2(68,164),"SALIENT",76); rec(Rect2(72,180,90,4),C.ac)
	st.btn(Rect2(72,214,400,72),"pg:camp","",C.ac,20,true,true); st.t(Vector2(96,247),"CỐT TRUYỆN",26,Color(.05,.05,.06)); st.t(Vector2(96,270),"Chương %s · %s · %d/%d phần"%[C.r,C.n,Cfg.v.camp,Story.M.size()],14,Color(.08,.08,.09,.85),false)
	var y:=304.0; var L:=[["go:tut","Huấn luyện"+("" if Cfg.v.tut else "  (nên chơi trước)")],["pg:cd","Chiến dịch hai người"],["pg:skir","Đánh nhanh"],["pg:net","Chơi mạng"],["pg:load","Tải trận"],["pg:set","Cài đặt"],["pg:help","Sách hướng dẫn"],["quit","Thoát"]]
	if Net.web(): L.pop_back()
	for q in L: st.btn(Rect2(72,y,400,40),q[0],q[1],ACC if q[0]=="go:tut" and not Cfg.v.tut else TX,18); y+=46
	if g.info!="": t(Vector2(72,H-24),g.info,ACC,13)
	if not Net.web(): _ban(W,H)
func _ban(W:float,H:float)->void: # phien ban va tinh trang cap nhat, goc duoi phai
	var p:=Vector2(W-392,H-106); st.t(Vector2(W-272,H-22),"Bản %s"%Upd.N,14,Color(1,1,1,.55),false,2,240); if Upd.st=="": return
	var L:Array={co=["Có bản mới %s"%Upd.ver,"Tải bản mới"],tai=["Đang tải bản %s"%Upd.ver,""],ghep=["Đang chuẩn bị bản %s"%Upd.ver,""],xong=["Bản %s đã sẵn sàng"%Upd.ver,"Mở lại để cập nhật"],tay=["Bản %s cần tải lại cả gói"%Upd.ver,"Mở trang tải"],loi=[Upd.err,"Thử lại"]}[Upd.st]
	var bt:bool=L[1]!=""; var r:=Rect2(p-Vector2(0,44 if bt else 0),Vector2(360,108 if bt else 64)); st.rr(r,Color(.03,.04,.05,.88),8,Color(1,1,1,.16),1); st.t(r.position+Vector2(18,28),L[0],17)
	if bt: st.btn(Rect2(r.position+Vector2(18,48),Vector2(324,44)),"upd",L[1],ACC if Upd.st=="xong" else TX,17)
	else: var f:float=Upd.live.part() if Upd.st=="tai" and Upd.live else 1.0; rec(Rect2(r.position+Vector2(18,44),Vector2(324,6)),Color(1,1,1,.15)); rec(Rect2(r.position+Vector2(18,44),Vector2(324*f,6)),ACC)
