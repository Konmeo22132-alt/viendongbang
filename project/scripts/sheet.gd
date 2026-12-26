extends Node3D
var NF:=int(OS.get_environment("NF")) if OS.has_environment("NF") else 5; var CO:=int(OS.get_environment("CO")) if OS.has_environment("CO") else 4
# Bang xem truoc animation: moi hang 1 clip, 6 khung
func _ready()->void:
	SoldierMesh.load_all()
	var c:=Camera3D.new(); add_child(c); c.projection=0+1; c.size=19; c.position=Vector3(9.5,30,30*1.3); c.look_at(Vector3(9.5,0,8.3))
	var l:=DirectionalLight3D.new(); add_child(l); l.rotation_degrees=Vector3(-40,-50,0); l.shadow_enabled=true
	var e:=WorldEnvironment.new(); e.environment=Environment.new(); add_child(e); e.environment.background_mode=1; e.environment.background_color=Color(.6,.6,.62); e.environment.ambient_light_source=2; e.environment.ambient_light_color=Color(.6,.65,.8)
	var g:=MeshInstance3D.new(); var p:=PlaneMesh.new(); p.size=Vector2(80,80); g.mesh=p; add_child(g)
	var mm:=MultiMesh.new(); mm.transform_format=1; mm.use_colors=true; mm.use_custom_data=true; mm.mesh=SoldierMesh.mesh
	var ks:Array=SoldierMesh.clips.keys(); if OS.has_environment("KS"): ks=Array(OS.get_environment("KS").split(","))
	mm.instance_count=ks.size()*NF
	var i:=0
	for k in ks.size():
		var cl:Dictionary=SoldierMesh.clips[ks[k]]
		for j in NF:
			mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,.9),Vector3((k%CO)*(32.0/CO)-6+j*(28.0/CO/NF),0,(k/CO)*(14.0/((ks.size()+CO-1)/CO))+1)))
			var fr:=float(cl.s)+float(int(cl.n-1)*j/(NF-1) if not cl.loop else int(cl.n)*j/NF)
			mm.set_instance_color(i,Color(.75,.12,.1) if j%2 else Color(.1,.25,.8)); mm.set_instance_custom_data(i,Color(fr,fr,0,5 if ks[k]=="dig" else 1)); i+=1
	var x:=MultiMeshInstance3D.new(); x.multimesh=mm; add_child(x)
	for _q in 6: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT")); print(ks); get_tree().quit()
