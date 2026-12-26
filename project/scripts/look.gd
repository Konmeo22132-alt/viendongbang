extends Node3D
# canh thu hinh anh
func _ready()->void:
	MB.setup(); SoldierMesh.load_all(); var g:=Ground.new(); add_child(g); var r:=Rig.new(); r.free=false; add_child(r); var f:FX=FX.new(); f.rig=r; add_child(f); r.fx=f; var t:=Town.new(); t.fx=f; t.ground=g; f.town=t; add_child(t); var t0:=Time.get_ticks_msec(); t.build(); print("build ms ",Time.get_ticks_msec()-t0); t.sim=self
	var a:=OS.get_environment("VIEW").split(","); r.tf=Vector3(float(a[0]),0,float(a[1])); r.focus=r.tf; r.tsize=float(a[2]); r.size=r.tsize
	for i in 3: await get_tree().process_frame
	for q in OS.get_environment("FALL").split(",",false): var z:=q.split(":"); t.fall(t.blds[int(z[0])],int(z[1]),int(z[2]))
	if OS.has_environment("FALL"): await get_tree().create_timer(float(OS.get_environment("FT"))).timeout
	if a.size()>3: 
		f.explosion(r.tf,12); g.crater(r.tf,3); g.crater(r.tf+Vector3(8,0,3),1.6); t.blast(r.tf+Vector3(0,2,0),5,120)
		for i in int(a[3]): await get_tree().process_frame
	else: for i in 40: await get_tree().process_frame
	var m:=0.0; for i in 30: await get_tree().process_frame; m+=get_process_delta_time()
	get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT")); print("fps ",30/m," prim ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," dc ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)); get_tree().quit()
func splash(_a,_b,_c,_d)->void: pass
func crushed(_b,_r=null,_f=0)->void: pass
