extends Node3D
# canh thu hinh anh
func _ready()->void:
	if OS.has_environment("TOUR"): tour(); return
	if OS.has_environment("BIO"): Biome.cur=OS.get_environment("BIO")
	MB.setup(); SoldierMesh.load_all(); var g:=Ground.new(); add_child(g); var r:=Rig.new(); r.free=false; add_child(r); var f:FX=FX.new(); f.rig=r; add_child(f); r.fx=f; var t:=Town.new(); t.fx=f; t.ground=g; f.town=t; add_child(t); var t0:=Time.get_ticks_msec(); t.build(); print("build ms ",Time.get_ticks_msec()-t0); t.sim=self
	var a:=OS.get_environment("VIEW").split(","); r.tf=Vector3(float(a[0]),0,float(a[1])); r.focus=r.tf; r.tsize=float(a[2]); r.size=r.tsize
	if OS.has_environment("YAW"): r.tyaw+=float(OS.get_environment("YAW"))*PI/2; r.yaw=r.tyaw
	match OS.get_environment("DO"): # tat tung phan de do
		"bong": for n in t.get_children(): if n is MultiMeshInstance3D: n.cast_shadow=0
		"cay": for n in t.get_children(): if n is MultiMeshInstance3D: n.visible=false
		"mua": f.snow_on(false)
		"dat": g.visible=false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for q in OS.get_environment("TF").split(",",false): for i in t.trees.size(): if t.trees[i].p.distance_to(r.tf)<float(q) and i%2==0: t.trees[i].dir=Vector3(cos(i),0,sin(i)); t.trees[i].fall=1.0; t.tset(i)
	for i in 3: await get_tree().process_frame
	if OS.has_environment("WK"): # "k:x:z:x2:z2,..." dat san cong trinh
		var w=Works.new(); w.sim=self; w.town=t; w.fx=f; w.ground=g; t.works=w; add_child(w)
		for q in OS.get_environment("WK").split(","):
			var z:=q.split(":"); for e in w.pieces(z[0],Vector3(float(z[1]),0,float(z[2])),Vector3(float(z[3]),0,float(z[4]))): w.add(0,z[0],e[0],e[1],true)
	for q in OS.get_environment("FALL").split(",",false): var z:=q.split(":"); t.fall(t.blds[int(z[0])],int(z[1]),int(z[2]))
	if OS.has_environment("FALL"): await get_tree().create_timer(float(OS.get_environment("FT"))).timeout
	if a.size()>3: 
		f.explosion(r.tf,12); g.crater(r.tf,3); g.crater(r.tf+Vector3(8,0,3),1.6); t.blast(r.tf+Vector3(0,2,0),5,120)
		for i in int(a[3]): await get_tree().process_frame
	else: for i in 40: await get_tree().process_frame
	var m:=0.0; for i in 90: await get_tree().process_frame; m+=get_process_delta_time()
	get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT")); print("fps ",90/m," prim ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," dc ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)); get_tree().quit()
func splash(_a,_b,_c,_d)->void: pass
func crushed(_b,_r=null,_f=0)->void: pass
var puppet:=false; var me:=0
func net_ev(_e)->void: pass
var units:=[]; var vehs:=[]
func say(_a,_b=null,_c=null,_d=0)->void: pass
func explode(_a,_b,_c)->void: pass
func spawn(_t,k,p):
	var v:=Vehicle.new(); var n:=MeshInstance3D.new(); n.mesh=MB.msh(k+"_hull"); var u:=MeshInstance3D.new(); u.mesh=MB.msh(k+"_turret"); u.position.y=.78; n.add_child(u); n.position=p; n.rotation.y=PI; add_child(n); return v

func tour()->void: # TOUR="phan:x:z:co ..." chup nhieu ban do trong mot lan mo
	MB.setup(); SoldierMesh.load_all(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for q in OS.get_environment("TOUR").split(" ",false):
		var a:=q.split(":"); var i:=int(a[0]); Biome.cur=Biome.ORDER[i/5]; Biome.mi=i; Biome.P=Maps.L[i]; var R:=Node3D.new(); add_child(R)
		var g:=Ground.new(); R.add_child(g); var r:=Rig.new(); r.free=false; R.add_child(r); var f:FX=FX.new(); f.rig=r; R.add_child(f); r.fx=f; var t:=Town.new(); t.fx=f; t.ground=g; f.town=t; R.add_child(t); t.build(); t.sim=self
		var w=Works.new(); w.sim=self; w.town=t; w.fx=f; w.ground=g; t.works=w; R.add_child(w); var D:Dictionary=Biome.P
		for x in D.get("wall",[]): 
			var A:=Vector3(x[0],0,x[1]); var B:=Vector3(x[2],0,x[3]); var n:=int(round(A.distance_to(B)/3)); for k in n: w.add(1,"wall",A.lerp(B,(k+.5)/n),atan2(B.x-A.x,B.z-A.z)-PI/2,true)
		r.tf=Vector3(float(a[1]),0,float(a[2])); r.focus=r.tf; r.tsize=float(a[3]); r.size=r.tsize
		if a.size()>4: t.level(float(a[4]))
		for k in 30: await get_tree().process_frame
		var t0:=Time.get_ticks_usec(); for k in 30: await get_tree().process_frame
		print("fps %d map %d"%[30e6/(Time.get_ticks_usec()-t0),i]); get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT").get_base_dir()+"/t%02d.png"%i); R.free(); await get_tree().process_frame
	get_tree().quit()
