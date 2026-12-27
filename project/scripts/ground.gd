class_name Ground extends Node3D
# Mat dat: mot luoi + texture vet tich ve don (ho dan, mau, vet xich, dau chan)
const PX:=2048.0/192.0
var vp:SubViewport; var mix:Node2D; var add:Node2D; var sub:Node2D; var q:=[[],[],[]]; var tc:Texture2D; var ts:Texture2D; var mask:Image; var mat:ShaderMaterial; var clear:=2
class Lay extends Node2D:
	var g; var i:=0
	func _draw()->void:
		if i==0 and g.clear>0: draw_rect(Rect2(0,0,2048,2048),Color(.5,0,0,1))
		for s in g.q[i]:
			draw_set_transform(s[0],s[1],s[2]); 
			if s[3]: draw_texture_rect_region(s[3],Rect2(-.5,-.5,1,1),s[4],s[5])
			else: draw_rect(Rect2(-.5,-.5,1,1),s[5])
func _ready()->void:
	tc=ImageTexture.create_from_image(MB.img("crater.png")); ts=ImageTexture.create_from_image(MB.img("splat.png"))
	vp=SubViewport.new(); vp.size=Vector2i(2048,2048); vp.disable_3d=true; vp.transparent_bg=false; vp.render_target_clear_mode=SubViewport.CLEAR_MODE_NEVER; vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS; add_child(vp)
	var bl:=[CanvasItemMaterial.BLEND_MODE_MIX,CanvasItemMaterial.BLEND_MODE_ADD,CanvasItemMaterial.BLEND_MODE_SUB]; var ns:=[]
	for i in 3: var l:=Lay.new(); l.g=self; l.i=i; var m:=CanvasItemMaterial.new(); m.blend_mode=bl[i]; l.material=m; vp.add_child(l); ns.append(l)
	mix=ns[0]; add=ns[1]; sub=ns[2]
	mat=ShaderMaterial.new(); mat.shader=load("res://shaders/ground.gdshader"); mat.set_shader_parameter("noise",MB.noise); mat.set_shader_parameter("scar",vp.get_texture())
	var bg:Dictionary=Biome.d().g; for k in bg: mat.set_shader_parameter("farc" if k=="far" else k,Vector3(bg[k].r,bg[k].g,bg[k].b) if bg[k] is Color else bg[k])
	RenderingServer.global_shader_parameter_set("biome_cover",Vector3(Biome.d().cover.r,Biome.d().cover.g,Biome.d().cover.b)); RenderingServer.global_shader_parameter_set("biome_cov",Biome.d().cov)
	var g:=MeshInstance3D.new(); var p:=PlaneMesh.new(); p.size=Vector2(700,700); g.mesh=p; g.material_override=mat; g.cast_shadow=0; add_child(g)
	mask=Image.create(1024,1024,false,Image.FORMAT_RGBA8)
func P(p:Vector3)->Vector2: return Vector2(p.x+96,p.z+96)*PX
func paint(r:Rect2,c:Color,ch:int)->void: # to mat na: ch 0 duong 1 ruong 3 ran
	var k:=1024/192.0; var i:=Rect2i(int((r.position.x+96)*k),int((r.position.y+96)*k),maxi(1,int(r.size.x*k)),maxi(1,int(r.size.y*k)))
	mask.fill_rect(i,c)
func trail(c:PackedVector2Array,w:float)->void: # duong cong: nen duong roi toi vet banh
	var k:=1024/192.0
	for i in c.size()-1:
		var L:=c[i].distance_to(c[i+1]); var u:=0.0
		while u<=L:
			var p:=(c[i].lerp(c[i+1],u/L)+Vector2(96,96))*k; var R:=w*.5*k
			for y in range(-int(R),int(R)+1): var x:=sqrt(maxf(0,R*R-y*y)); mask.fill_rect(Rect2i(int(p.x-x),int(p.y)+y,int(x*2),1),Color(1,0,0,0))
			u+=w*.22
	for i in c.size()-1:
		var L:=c[i].distance_to(c[i+1]); var d:=(c[i+1]-c[i])/maxf(L,.01); var n:=Vector2(-d.y,d.x)*w; var u:=0.0
		while u<=L:
			for o:float in [-.32,-.14,.12,.30]: var p:=(c[i]+d*u+n*o+Vector2(96,96))*k; mask.fill_rect(Rect2i(int(p.x)-1,int(p.y)-1,3,3),Color(1,0,0,.9))
			u+=.35
func done()->void: var b:Image=mask.duplicate(); b.resize(512,512,Image.INTERPOLATE_LANCZOS); b.resize(1024,1024,Image.INTERPOLATE_CUBIC); mat.set_shader_parameter("mask",ImageTexture.create_from_image(b))
func crater(p:Vector3,r:float,a:=1.0)->void: q[0].append([P(p),randf()*TAU,Vector2.ONE*r*2*PX/.62,tc,Rect2(randi()%4*256,0,256,256),Color(1,1,1,a)])
func blood(p:Vector3,r:float)->void: q[1].append([P(p),randf()*TAU,Vector2(1,randf_range(.6,1))*r*2*PX,ts,Rect2(randi()%4*128,0,128,128),Color(0,0,.75,1)])
func scorch(p:Vector3,r:float)->void: q[1].append([P(p),randf()*TAU,Vector2.ONE*r*2*PX,ts,Rect2(randi()%4*128,0,128,128),Color(0,.45,0,1)])
func track(p:Vector3,yaw:float,w:float,l:float,d:float,dirt:=.05)->void:
	q[2].append([P(p),-yaw,Vector2(w,l)*PX,null,null,Color(d,0,0,1)])
	if dirt>0: q[1].append([P(p),-yaw,Vector2(w,l)*PX,null,null,Color(0,dirt,0,1)])
func _process(_d:float)->void:
	if clear>0 or q[0].size()+q[1].size()+q[2].size()>0:
		for l in [mix,add,sub]: l.queue_redraw()
		vp.render_target_update_mode=SubViewport.UPDATE_ONCE; clear_later()
func clear_later()->void: await RenderingServer.frame_post_draw; clear-=1; q=[[],[],[]]
