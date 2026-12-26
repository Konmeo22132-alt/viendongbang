class_name Rig extends Node3D
var focus:=Vector3(27,0,30); var size:=42.0; var tsize:=42.0; var yaw:=PI/4; var tyaw:=PI/4; var cam:Camera3D; var tf:=Vector3(27,0,30); var sun:DirectionalLight3D; var fx:FX; var free:=true; var env:Environment
func _ready()->void:
	cam=Camera3D.new(); add_child(cam); cam.projection=Camera3D.PROJECTION_ORTHOGONAL; cam.keep_aspect=Camera3D.KEEP_HEIGHT; cam.current=true
	sun=DirectionalLight3D.new(); add_child(sun); sun.look_at_from_position(Vector3(.66,.47,-.62)*10,Vector3.ZERO); sun.light_color=Color(1,.90,.76); sun.light_energy=.91; sun.shadow_enabled=true; sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL; sun.shadow_bias=.04; sun.shadow_normal_bias=.9; sun.shadow_blur=.8; sun.shadow_opacity=.96
	var e:=Environment.new(); env=e; e.background_mode=Environment.BG_COLOR; e.background_color=Color(.8,.82,.86); e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color=Color(.66,.72,.88); e.ambient_light_energy=.56; e.tonemap_mode=Environment.TONE_MAPPER_FILMIC; e.tonemap_white=1.25; e.glow_enabled=true; e.glow_hdr_threshold=1.0; e.glow_intensity=.55; e.glow_bloom=.03; e.adjustment_enabled=true; e.adjustment_contrast=1.07; e.adjustment_saturation=1.06
	var w:=WorldEnvironment.new(); w.environment=e; add_child(w); apply()
func fwd()->Vector3: return -cam.global_basis.z
func right()->Vector3: return Vector3(cos(yaw),0,-sin(yaw))
func upg()->Vector3: return Vector3(-sin(yaw),0,-cos(yaw))
func apply()->void:
	var D:=size*.95+34; var dir:=Vector3(sin(yaw)*.8165,.57735,cos(yaw)*.8165); cam.size=size; cam.far=D+size*1.0+44; cam.near=1; sun.directional_shadow_max_distance=cam.far
	var j:Vector3=Vector3.ZERO if fx==null else (right()*sin(fx.now*47)+Vector3.UP*sin(fx.now*61))*fx.shake*.35
	cam.position=focus+dir*D+j; cam.look_at(focus+j,Vector3.UP)
func _process(d:float)->void:
	if free:
		var m:=Vector2(int(Input.is_physical_key_pressed(KEY_D)or Input.is_physical_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_A)or Input.is_physical_key_pressed(KEY_LEFT)),int(Input.is_physical_key_pressed(KEY_W)or Input.is_physical_key_pressed(KEY_UP))-int(Input.is_physical_key_pressed(KEY_S)or Input.is_physical_key_pressed(KEY_DOWN)))
		if Cfg.v.edge and DisplayServer.window_is_focused():
			var mp:=get_viewport().get_mouse_position(); var sz:=get_viewport().get_visible_rect().size; m+=Vector2(int(mp.x>sz.x-4)-int(mp.x<4),int(mp.y<4)-int(mp.y>sz.y-4)); m=m.clamp(Vector2(-1,-1),Vector2.ONE)
		tf+=(right()*m.x+upg()*m.y*1.5)*d*size*.75*Cfg.v.cam; tf.x=clampf(tf.x,-92,92); tf.z=clampf(tf.z,-92,92)
	focus=focus.lerp(tf,1-exp(-d*11)); size=lerpf(size,tsize,1-exp(-d*9)); yaw=lerp_angle(yaw,tyaw,1-exp(-d*8)); apply()
func ground_at(s:Vector2)->Vector3: var o:=cam.project_ray_origin(s); var n:=cam.project_ray_normal(s); return o-n*(o.y/n.y)
