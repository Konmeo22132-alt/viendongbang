class_name Town extends Node3D
const N:=320; const C:=.6
var fx:FX; var ground:Ground; var sim; var h:=PackedFloat32Array(); var astar:=AStarGrid2D.new(); var vg:=AStarGrid2D.new(); var bodies:={}; var blds:Array[Building]=[]; var props:=[]; var trees:=[]; var flags:=[]; var nav_dirty:=false; var _sh:={}; var rng:=RandomNumberGenerator.new(); var tmat:ShaderMaterial; var falling:=[]; var fl2:=PackedByteArray(); var works
func cell(p:Vector3)->Vector2i: return Vector2i(clampi(int((p.x+96)/C),0,N-1),clampi(int((p.z+96)/C),0,N-1))
func pos(c:Vector2i)->Vector3: return Vector3((c.x+.5)*C-96,0,(c.y+.5)*C-96)
func set_h(p:Vector3,v:float)->void: var c:=cell(p); h[c.y*N+c.x]=v; astar.set_point_solid(c,v>0)
func _exit_tree()->void: # tra lai vat can, neu khong tran sau bi tuong vo hinh
	for b in bodies.keys(): PhysicsServer3D.free_rid(b)
	for s in _sh.values(): PhysicsServer3D.free_rid(s)
	bodies.clear(); _sh.clear()
func gh(x:int,y:int)->float: return h[y*N+x] if x>=0 and y>=0 and x<N and y<N else 3.0
func box_shape(s:Vector3)->RID:
	s=s.snapped(Vector3.ONE*.02)
	if not _sh.has(s): var r:=PhysicsServer3D.box_shape_create(); PhysicsServer3D.shape_set_data(r,s*.5); _sh[s]=r
	return _sh[s]
func solid(at:Vector3,s:Vector3,yaw:float,ow)->RID:
	assert(is_inside_tree()); var b:=PhysicsServer3D.body_create(); PhysicsServer3D.body_set_mode(b,PhysicsServer3D.BODY_MODE_STATIC); PhysicsServer3D.body_set_space(b,get_world_3d().space); PhysicsServer3D.body_set_collision_layer(b,1); PhysicsServer3D.body_add_shape(b,box_shape(s)); PhysicsServer3D.body_set_state(b,PhysicsServer3D.BODY_STATE_TRANSFORM,Transform3D(Basis(Vector3.UP,yaw),at)); bodies[b]=ow; return b
func trench(p:Vector3)->bool: var c:=cell(p); return fl2[c.y*N+c.x]&1
func wired(p:Vector3)->bool: var c:=cell(p); return fl2[c.y*N+c.x]&2
func block(at:Vector3,sx:float,sz:float,yaw:float,v:float)->void:
	var b:=Basis(Vector3.UP,yaw); var x:=-sx*.5
	while x<=sx*.5+.01:
		var z:=-sz*.5
		while z<=sz*.5+.01: set_h(at+b*Vector3(x,0,z),v); z+=.45
		x+=.45
func free_at(p:Vector3)->bool: var c:=cell(p); return h[c.y*N+c.x]<=0
func road(r:Rect2,ax:int)->void:
	ground.paint(r,Color(1,0,0,0),0); var w:=r.size.y if ax==0 else r.size.x
	for o in [.18,.36,.62,.80]:
		if ax==0: ground.paint(Rect2(r.position.x,r.position.y+w*o,r.size.x,.55),Color(1,0,0,.9),3)
		else: ground.paint(Rect2(r.position.x+w*o,r.position.y,.55,r.size.y),Color(1,0,0,.9),3)
func build()->void:
	rng.seed=11; h.resize(N*N); h.fill(0); fl2.resize(N*N); fl2.fill(0); astar.region=Rect2i(0,0,N,N); astar.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; astar.update(); vg.region=Rect2i(0,0,128,128); vg.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; vg.update()
	var B:Dictionary=Biome.d(); var std:=not B.has("roads"); var sn:=1.0 if std else 0.0
	for f in B.get("fields",[]): ground.paint(f[0],Color(0,.95 if B.g.paddy>0 else .8,f[1],0),1)
	if std: for f in Biome.TUYET.fields: ground.paint(f[0],Color(0,.8,f[1],0),1)
	for q in B.get("roads",[]): road(q[0],q[1])
	if not std: ground.done()
	else: road(Rect2(-96,-7,192,8),0); road(Rect2(23.5,-96,7,192),1); road(Rect2(-96,49,120,5),0); road(Rect2(-72,-54,96,4.5),0); road(Rect2(-40,28,64,3.5),0); ground.done()
	var apt:Array=B.apts if not std else Biome.TUYET.apts
	for a in apt:
		var b:=Building.new(); b.ruin=B.get("ruin",0.0); b.id=blds.size(); b.tint=a[5]; b.lay=a[6] if a.size()>6 else 0; blds.append(b); b.setup(self,a[0],a[1],a[2],a[3],a[4],rng)
	var hs:Array=B.houses if not std else Biome.TUYET.houses
	var tn:Array=B.get("tints",[Color(.92,.90,.82),Color(.55,.68,.72),Color(.78,.62,.42),Color(.62,.72,.55),Color(.80,.80,.80),Color(.72,.42,.34)]); var rf:Array=B.get("roofs",[Color(.55,.55,.56),Color(.42,.52,.66),Color(.62,.36,.30),Color(.45,.42,.40)])
	for a in hs:
		var b:=Building.new(); b.id=blds.size(); b.gable=not B.has("flat"); b.lay=B.get("hl",1) if b.gable else [3,7,7][b.id%3]; b.tint=tn[rng.randi()%tn.size()]; b.rooftint=rf[rng.randi()%rf.size()]; blds.append(b); b.setup(self,a[0],a[1],a[2],a[3],a[4] if a.size()>4 else 1,rng); plot(b)
	var cs:Array=B.cars if not std else [[-62,-9.5,0,14],[-28,3.4,0,8],[34,-64,1,13],[57,-54,1,10],[-34,30,0,5]]
	for r in cs:
		for i in r[3]:
			if rng.randf()<.55:
				var q:=Vector3(r[0]+(i*7 if r[2]==0 else 0),0,r[1]+(i*5.2 if r[2]==1 else 0)); car(q+Vector3(rng.randf_range(-.8,.8),0,rng.randf_range(-.3,.3)),(PI/2 if r[2]==0 else 0.0)+rng.randf_range(-.14,.14)+(PI if rng.randf()<.5 else 0.0))
	var pm:=MB.new(); var zr:Rect2=Rect2(0,-7,0,8) if std else B.roads[0][0]; var zp:=zr.end.y+1.6; var zc:=zr.get_center().y
	for i in 14:
		for q in [Vector3(-92+i*14,0,zp),Vector3(32,0,-90+i*14)]:
			if absf(q.x-27)<6 and absf(q.z-zc)<7 or not free_at(q): continue
			pm.box(q+Vector3(0,3.6,0),Vector3(.2,7.2,.2),Color(.33,.24,.17,0),1); pm.box(q+Vector3(0,6.7,0),(Vector3(.12,.12,1.7) if is_equal_approx(q.z,zp) else Vector3(1.7,.12,.12)),Color(.33,.24,.17,1),1); set_h(q,3.0); solid(q+Vector3(0,2,0),Vector3(.25,4,.25),0,null)
	var fs:Array=B.flags if not std else Biome.TUYET.flags
	for f in fs:
		flags.append({p=f,own=-1,prog=0.0,name="ABC"[flags.size()],node=null}); pm.box(f+Vector3(0,3.5,0),Vector3(.1,7,.1),Color(.75,.75,.75,0),7); pm.box(f+Vector3(0,.15,0),Vector3(1,.3,1),Color(.6,.6,.6,1),7); var fm:=MeshInstance3D.new(); var fb:=MB.new(); fb.box(Vector3(1.05,0,0),Vector3(2,1.25,.05),Color(1,0,1,0),7); fm.mesh=fb.mesh(); fm.material_override=MB.variant({team_col=Color(.75,.75,.75),snow_amt=0.0}); fm.position=f+Vector3(0,6.2,0); add_child(fm); flags[-1].node=fm; block(f,.5,.5,0,3.0)
	var bs:Array=B.bags if not std else [[8,-10,0],[17,-9,PI/2],[10,-19,0],[53,20,PI/2],[62,19.5,0],[55,28.5,0],[-77,8.5,0],[-67,7.5,PI/2],[-76,2,0]]
	for g in bs: bags(Vector3(g[0],0,g[1]),g[2],pm)
	var pi_:=MeshInstance3D.new(); pi_.mesh=pm.mesh(); add_child(pi_)
	var ls:Array=B.lines if not std else [[Vector3(-66,0,-95),Vector3(-66,0,-54)],[Vector3(56,0,-95),Vector3(56,0,-64)],[Vector3(60,0,-56),Vector3(95,0,-56)],[Vector3(-95,0,56),Vector3(-42,0,56)],[Vector3(-40,0,60),Vector3(-40,0,95)],[Vector3(52,0,72),Vector3(52,0,95)],[Vector3(-30,0,-78),Vector3(20,0,-78)]]
	var mx:Array=B.get("mix",[0,1,2,3,4,5,5,6,7,4]); var rm:Array=B.get("rim",[0,1,2,3,4,5,6,7])
	for l in ls:
		var L:float=l[0].distance_to(l[1]); var k:=0.0
		while k<L: tree(l[0].lerp(l[1],k/L)+Vector3(rng.randf_range(-1.3,1.3),0,rng.randf_range(-1.3,1.3)),rng.randi()%4 if rng.randf()<.6 else 4+rng.randi()%2); k+=rng.randf_range(1.8,3.6)
	for i in B.get("n",330):
		var q:=Vector3(rng.randf_range(-93,93),0,rng.randf_range(-93,93)); var ok:=true
		var mk:=ground.mask.get_pixel(int((q.x+96)*5.33),int((q.z+96)*5.33)); if mk.r>.1 or (mk.g>.1 and rng.randf()<.93): ok=false
		for b in blds: if b.rect().grow(2.6 if b.gable else 3.5).has_point(Vector2(q.x,q.z)): ok=false
		for f in flags: if f.p.distance_to(q)<9: ok=false
		if ok and free_at(q): tree(q,mx[rng.randi()%mx.size()])
	for i in 9: for j in 15: # vien rung ngoai ban do
		var a:=rng.randf()*TAU; tree(Vector3(cos(a),0,sin(a))*rng.randf_range(138,175),rm[rng.randi()%rm.size()],false)
	grove(); vnav()
func grove()->void: # cay 3D: gop theo loai va theo o 48 m de phan ngoai man hinh khong phai ve
	tmat=ShaderMaterial.new(); tmat.shader=load("res://shaders/tree.gdshader"); var im:=MB.img("tla.png"); im.fix_alpha_edges(); im.generate_mipmaps(); tmat.set_shader_parameter("atlas",ImageTexture.create_from_image(im)); tmat.set_shader_parameter("cap",{bang=.85,tro=.30}.get(Biome.cur,0.0)); tmat.set_shader_parameter("gust",{cat=1.7,lua=1.5,thu=1.3}.get(Biome.cur,1.0))
	var G:={}
	for i in trees.size():
		var c:=Vector3i(floori(trees[i].p.x/48),floori(trees[i].p.z/48),trees[i].k)
		if not G.has(c): G[c]=[]
		G[c].append(i)
	for c in G:
		var m:=MultiMesh.new(); m.transform_format=MultiMesh.TRANSFORM_3D; m.mesh=MB.msh("t3_%s_%d"%[Biome.cur,c.z]); m.instance_count=G[c].size(); m.custom_aabb=AABB(Vector3(c.x*48-9,-3,c.y*48-9),Vector3(66,18,66))
		for j in G[c].size(): var t=trees[G[c][j]]; t.mm=m; t.j=j; t.yaw=fposmod(sin(t.p.x*12.9898+t.p.z*78.233)*43758.5453,TAU); tset(G[c][j])
		var n:=MultiMeshInstance3D.new(); n.multimesh=m; n.material_override=tmat; add_child(n); var sn:="t3_%s_%ds"%[Biome.cur,c.z]
		if FileAccess.file_exists("res://assets/%s.msh"%sn): # tan day: do bong bang luoi gon
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var sm:=MultiMesh.new(); sm.transform_format=MultiMesh.TRANSFORM_3D; sm.mesh=MB.msh(sn); sm.instance_count=m.instance_count; sm.custom_aabb=m.custom_aabb; var o:=MultiMeshInstance3D.new(); o.multimesh=sm; o.material_override=MB.mat; o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; add_child(o)
			for i in G[c]: trees[i].sm=sm; tset(i)
func tset(i:int)->void: # dung thang, hoac do xoay quanh goc
	var t=trees[i]; var b:=Basis(Vector3.UP,t.yaw); if t.fall>0: b=Basis(Vector3.UP.cross(t.dir*Vector3(1,0,1)).normalized(),t.fall*deg_to_rad(80 if t.k<6 else 85))*b
	var X:=Transform3D(b.scaled(Vector3.ONE*t.s),t.p+Vector3(0,.035*t.s*t.fall,0)); t.mm.set_instance_transform(t.j,X); if t.sm: t.sm.set_instance_transform(t.j,X)
func tree(p:Vector3,k:int,sol:=true)->void:
	var s:=rng.randf_range(7.5,11) if k<4 else (rng.randf_range(3.2,4.6) if k<6 else rng.randf_range(7,11)); var t:={p=p,k=k,s=s,dir=Vector3.RIGHT,fall=0.0,b=RID(),mm=null,j=0,yaw=0.0,sm=null}; trees.append(t)
	if sol and k!=4 and k!=5: set_h(p,3.0); t.b=solid(p+Vector3(0,1.5,0),Vector3(.4,3,.4),0,t)
func plot(b:Building)->void:
	var r:=b.rect().grow_individual(3.6,3.6,5.4,3.6); var m:=[Color(.62,.55,.45),Color(.45,.52,.58),Color(.7,.7,.66)][rng.randi()%3] as Color; if Biome.d().has("flat"): m=b.tint.darkened(.12)
	for s in 4:
		var L:=r.size.y if s<2 else r.size.x; var i:=0.0; var gate:=rng.randi_range(1,2)
		while i<L-1.4:
			var u:=i+1.5; var q:=Vector3(r.end.x if s==0 else (r.position.x if s==1 else r.position.x+u),0,r.end.y if s==2 else (r.position.y if s==3 else r.position.y+u))
			if int(i/3)!=gate and rng.randf()<.80 and free_at(q) and ground.mask.get_pixel(clampi(int((q.x+96)*5.33),0,1023),clampi(int((q.z+96)*5.33),0,1023)).r<.1: fence(q,PI/2 if s<2 else 0.0,m)
			i+=3
	if rng.randf()<.8:
		var q:=Vector3(r.position.x+2.2,0,r.position.y+2.0); var p:=MB.new(); p.box(Vector3(0,1.1,0),Vector3(2.6,2.2,2.2),m,1); p.box(Vector3(0,2.5,.62),Vector3(3,.1,1.6),Color(.5,.5,.5,1),2,63,Basis(Vector3.RIGHT,.5)); p.box(Vector3(0,2.5,-.62),Vector3(3,.1,1.6),Color(.5,.5,.5,1),2,63,Basis(Vector3.RIGHT,-.5)); prop(q,0,p.mesh(),Vector3(2.6,2.4,2.2),60,"shed",null); block(q,2.4,2.0,0,3.0)
func fence(q:Vector3,yaw:float,c:Color)->void:
	if not MB.cache.has(c): var b:=MB.new(); b.box(Vector3(0,.75,0),Vector3(3,1.1,.06),c*Color(1,1,1,0),1); b.box(Vector3(0,1.32,0),Vector3(3,.07,.12),c*Color(1,1,1,1),1); b.box(Vector3(-1.45,.7,0),Vector3(.12,1.4,.12),c.darkened(.2),1); MB.cache[c]=b.mesh()
	prop(q,yaw,MB.cache[c],Vector3(3,1.35,.12),18,"fence",null); block(q,2.7,.0,yaw,1.0)
func bags(q:Vector3,yaw:float,m:MB)->void:
	var b:=Basis(Vector3.UP,yaw)
	for r in 3: for i in 6-r: m.box(q+b*Vector3((i-(5-r)*.5)*.62,.15+r*.26,randf_range(-.05,.05)),Vector3(.6,.25,.38),Color(.56,.50,.38,1 if r==2 else 0).darkened(rng.randf()*.2),7,63,b*Basis(Vector3.UP,rng.randf_range(-.12,.12)))
	solid(q+Vector3(0,.42,0),Vector3(3.6,.85,.45),yaw,null); block(q,3.2,.0,yaw,.85)
func car(q:Vector3,yaw:float)->void:
	var van:=rng.randf()<.25; var c:=[Color(.50,.16,.14),Color(.66,.58,.36),Color(.38,.45,.52),Color(.8,.8,.78),Color(.18,.30,.22),Color(.5,.5,.52),Color(.30,.36,.46)][rng.randi()%7] as Color
	var s:=Vector3(1.75,1.9 if van else 1.35,4.4); prop(q,yaw,MB.msh("van" if van else "car"),s,45,"car",MB.variant({paint=c,snow_amt=rng.randf_range(.7,1.4)})); block(q,1.4,3.9,yaw,1.7 if van else 1.1)
func prop(q:Vector3,yaw:float,m:Mesh,s:Vector3,hp:float,k:String,mt)->void:
	var n:=MeshInstance3D.new(); n.mesh=m; n.position=q; n.rotation.y=yaw; add_child(n); if mt: n.material_override=mt
	var p:={p=q,yaw=yaw,s=s,hp=hp,k=k,n=n,b=RID()}; p.b=solid(q+Vector3(0,s.y*.5,0),s,yaw,p); props.append(p)
func hurt_prop(p:Dictionary,d:float,from:Vector3)->void:
	if p.has("wk"): works.hurt(p,d); return
	if p.hp<=0 or sim.puppet: return
	p.hp-=d; if p.hp<=0: kill_prop(p,from)
func kill_prop(p:Dictionary,from:Vector3)->void:
	p.hp=0; sim.net_ev(["pk",props.find(p),from])
	if p.k=="car":
		fx.explosion(p.p,6.5); fx.sound("boom1",p.p,-3); p.n.material_override=MB.variant({burn=1.0}); p.n.rotation.z=randf_range(-.12,.12); fx.fires.append([p.p+Vector3(0,.8,0),0.0,.35,2.6]); ground.scorch(p.p,3); sim.splash(p.p+Vector3(0,.5,0),3.6,70,null)
	else:
		p.n.queue_free(); fx.debris(p.p+Vector3(0,.6,0),(p.p-from).normalized()*3,14 if p.k=="fence" else 34,Color(.5,.42,.33),.35,3); PhysicsServer3D.free_rid(p.b); bodies.erase(p.b); block(p.p,2.7 if p.k=="fence" else 2.4,0.0 if p.k=="fence" else 2.0,p.yaw,0.0); nav_dirty=true
func blast(at:Vector3,r:float,dmg:float)->void:
	for b in blds: b.blast(at,r,dmg)
	for p in props: 
		var d:float=p.p.distance_to(at); if p.hp>0 and d<r+1.2: hurt_prop(p,dmg*clampf(1.2-d/(r+1.2),0,1),at)
	for i in trees.size():
		var t=trees[i]; if t.fall==0 and t.p.distance_to(at)<r*.75 and dmg>40 and t.k<8: fell(i,(t.p-at)*Vector3(1,0,1))
	if works: works.blast(at,r,dmg)
func fell(i:int,d:Vector3)->void:
	var t=trees[i]; if t.fall>0: return
	t.dir=d.normalized(); t.dir.y=.05; t.fall=.01; falling.append(i); sim.net_ev(["tf",i,d]); if t.b.is_valid(): PhysicsServer3D.free_rid(t.b); bodies.erase(t.b); t.b=RID(); set_h(t.p,0.0)
func collapse(b:Building)->void: # ca toa nha do day chuyen
	for k in b.ns: if b.top[k]>0: get_tree().create_timer(k*.32,false).timeout.connect(fall.bind(b,k,0))
func fall(b:Building,k:int,f:int)->void: # doan k do tu tang f tro len
	if f>=b.top[k]: return
	sim.net_ev(["bf",b.id,k,f])
	var t:=b.top[k]; var r:=b.srect(k); var c:=Vector3(r.get_center().x,0,r.get_center().y); var T:=1.0+(t-f)*.32; var tw:=create_tween().set_parallel(true); var gs:=[]
	b.show_floor(99)
	for q in range(f,t+1):
		var n:=MeshInstance3D.new(); n.mesh=b.ghost(k,q); add_child(n); gs.append(n); var u:=float(q-f+1)/(t-f+1)
		tw.tween_property(n,"position",Vector3(randf_range(-.8,.8),-(q-f)*b.H-(1.0 if f==0 else b.H*.8),randf_range(-.8,.8)),T*(.45+.55*u)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_property(n,"rotation",Vector3(randf_range(-.07,.07),0,randf_range(-.07,.07)),T*(.45+.55*u)).set_ease(Tween.EASE_IN)
	b.top[k]=f; if b.top.max()==0: b.collapsed=true
	b.fix_stairs(); for q in b.fl+1: b.build(q)
	b.phys(); b.dirty.clear(); fx.sound("collapse",c,6 if t-f>1 else 0); fx.shake=minf(1.5,fx.shake+.25+.15*(t-f)); sim.crushed(b,r,f)
	for q in range(f,t):
		get_tree().create_timer((q-f)*.26,false).timeout.connect(func():
			for i in 5+int(r.size.length()*.35): var p:=Vector3(randf_range(r.position.x,r.end.x),randf_range(.5,3+(t-q)*1.4)+f*b.H*.6,randf_range(r.position.y,r.end.y)); var o:Vector3=p-c; o.y=0; fx.puff(p+o.normalized()*2,randf_range(7,13),Color(.66,.62,.57,.85),randf_range(4,8),o.normalized()*randf_range(1.5,4)+Vector3(0,.7,0))
			fx.debris(c+Vector3(0,(t-q)*2.0+f*b.H*.5,0),Vector3.ZERO,34,b.tint*Color(.7,.68,.64),.5,8))
	tw.chain().tween_callback(func():
		for n in gs: n.queue_free()
		if f==0: rubble(b,k)
		else: spill(b,k))
	for j in [k-1,k+1]: # keo do doan ben canh neu no cung da yeu
		if j>=0 and j<b.ns and not sim.puppet and b.top[j]>f and b.weak(j,f)>(.2 if f==0 else .3): get_tree().create_timer(.7,false).timeout.connect(fall.bind(b,j,f))
func _rub(m:MB,g:RandomNumberGenerator,q:Vector3,b:Building)->void:
	var big:=g.randf()<.35; m.box(q,Vector3(g.randf_range(1.2,2.8),.2,g.randf_range(1,2)) if big else Vector3(g.randf_range(.3,1),g.randf_range(.2,.7),g.randf_range(.3,1)),(b.tint*Color(.8,.78,.74) if g.randf()<.6 else Color(.36,.31,.27)).darkened(g.randf()*.35)*Color(1,1,1,0),b.lay if big else (5 if g.randf()<.25 else 7),63,Basis(Vector3(g.randf()-.5,.3,g.randf()-.5).normalized(),g.randf_range(-.7,.7)))
func spill(b:Building,k:int)->void: # gach do ra chan tuong khi chi gay tang tren
	var g:=RandomNumberGenerator.new(); g.seed=b.id*100+k; var r:=b.srect(k); var m:=MB.new()
	for i in int(r.size.length()*2.2): var s:=(2 if g.randf()<.5 else 3) if b.ax==0 else (0 if g.randf()<.5 else 1); var u:=g.randf_range(b.sa(k),b.sb(k)); _rub(m,g,b.pt(s,u,g.randf_range(.1,.5),-g.randf_range(.3,2.8)),b)
	var n:=MeshInstance3D.new(); n.mesh=m.mesh(); add_child(n)
func rubble(b:Building,k:int)->void:
	var g:=RandomNumberGenerator.new(); g.seed=b.id*100+k; var r:=b.srect(k); var m:=MB.new(); var c:=r.get_center(); var hh:=.5+b.fl*.35
	for i in int(r.get_area()*.42):
		var q:=Vector3(g.randf_range(r.position.x-1,r.end.x+1),0,g.randf_range(r.position.y-1,r.end.y+1)); var e:=1-maxf(absf(q.x-c.x)/r.size.x,absf(q.z-c.y)/r.size.y)*1.5; q.y=maxf(.05,e*hh*g.randf_range(.4,1.1)); _rub(m,g,q,b)
	for s in 4: for i in b.cnt(s):
		if b.sec(s,i)==k and g.randf()<.45: var hg:=g.randf_range(.7,2.3); m.box(b.pt(s,(i+.5)*3,hg*.5,.15),(Vector3(.3,hg,g.randf_range(1,2.9)) if s<2 else Vector3(g.randf_range(1,2.9),hg,.3)),b.tint.darkened(.3)*Color(1,1,1,0),b.lay)
	var n:=MeshInstance3D.new(); n.mesh=m.mesh(); add_child(n)
	for i in int(r.get_area()/9): ground.crater(Vector3(g.randf_range(r.position.x,r.end.x),0,g.randf_range(r.position.y,r.end.y)),2.2,.8)
	var x:=r.position.x+.3
	while x<r.end.x:
		var z:=r.position.y+.3
		while z<r.end.y:
			var lo:=g.randf()<.13; set_h(Vector3(x,0,z),.9 if lo else 0.0); if lo: solid(Vector3(x,.4,z),Vector3(.6,.8,.6),0,null)
			z+=.6
		x+=.6
	b.nav(); nav_dirty=true
func vnav()->void: # luoi xe 1.5 m
	nav_dirty=false
	for y in 128: for x in 128:
		var p:=Vector3(x*1.5-95.25,0,y*1.5-95.25); var c:=cell(p); var s:=false
		for o in [[0,0],[2,0],[-2,0],[0,2],[0,-2],[2,2],[-2,-2],[2,-2],[-2,2]]: var v:=gh(c.x+o[0],c.y+o[1]); if v>0 and v!=1.0 and x>2 and y>2 and x<125 and y<125: s=true; break
		vg.set_point_solid(Vector2i(x,y),s)
func path(a:Vector3,b:Vector3)->PackedVector3Array:
	var ca:=near_free(cell(a)); var cb:=near_free(cell(b)); var ids:=astar.get_id_path(ca,cb,true); var out:=PackedVector3Array(); if ids.is_empty(): return out
	var i:=0
	while i<ids.size()-1:
		var j:=mini(i+14,ids.size()-1)
		while j>i+1 and not clear(ids[i],ids[j]): j-=3 if j-i>4 else 1
		j=maxi(j,i+1); out.append(pos(ids[j])); i=j
	return out
func near_free(c:Vector2i)->Vector2i:
	if gh(c.x,c.y)<=0: return c
	for r in range(1,9): for y in range(-r,r+1): for x in range(-r,r+1): 
		if maxi(absi(x),absi(y))==r and gh(c.x+x,c.y+y)<=0: return c+Vector2i(x,y)
	return c
func clear(a:Vector2i,b:Vector2i)->bool:
	var d:=b-a; var n:=maxi(absi(d.x),absi(d.y))*2
	for i in range(1,n): var p:=Vector2(a)+Vector2(d)*(float(i)/n)+Vector2(.5,.5); if h[int(p.y)*N+int(p.x)]>0: return false
	return true
func vpath(a:Vector3,b:Vector3)->PackedVector3Array:
	var f:=func(p:Vector3)->Vector2i:
		var c:=Vector2i(clampi(int((p.x+96)/1.5),0,127),clampi(int((p.z+96)/1.5),0,127))
		if not vg.is_point_solid(c): return c
		for r in range(1,14): for y in range(-r,r+1): for x in range(-r,r+1):
			var q:=c+Vector2i(x,y); if maxi(absi(x),absi(y))==r and vg.is_in_boundsv(q) and not vg.is_point_solid(q): return q
		return c
	var ids:=vg.get_id_path(f.call(a),f.call(b),true); var out:=PackedVector3Array(); var pr:=Vector2i(9,9)
	for i in range(1,ids.size()):
		var d:=ids[i]-ids[i-1]; var q:=Vector3(ids[i].x*1.5-95.25,0,ids[i].y*1.5-95.25)
		if d==pr and out.size()>0: out[-1]=q
		else: out.append(q)
		pr=d
	return out
func bld_at(p:Vector3)->Building:
	for b in blds: if not b.collapsed and b.rect().has_point(Vector2(p.x,p.z)) and b.top_at(p)>0: return b
	return null
var _n:=0
func _process(d:float)->void:
	for b in blds: b.flush()
	_n+=1; if nav_dirty and _n%20==0: vnav()
	var k:=0
	while k<falling.size():
		var t=trees[falling[k]]; t.fall=minf(1,t.fall+d*(.25+t.fall*2.2)); tset(falling[k])
		if t.fall>=1: fx.puff(t.p+t.dir*t.s*.6,5,Color(.95,.95,1,.7),2); falling.remove_at(k)
		else: k+=1
