class_name Phim extends Trailer
# Trailer dien anh: may quay phoi canh dat trong tran that. SC=ten canh; THU=1 thi chup vai khung thay vi quay. Chay bang tools/phim.sh
var c:Camera3D; var F:=60; var thu:=false; var L:ColorRect; var M:ShaderMaterial; var sh:=0.0; var fol=null; var nm:=""; var dr:=[]; var wk:=[]; var hk=null; var tw=null; var tt:=0.0; var chay:=true
func _ready()->void:
	s=g.sim; rig=g.rig; fx=g.fx; layer=60; F=int(OS.get_environment("FPS")) if OS.has_environment("FPS") else 60; thu=OS.has_environment("THU"); seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 7)
	g.shown=false; s.both_ai=true; s.ai_t=1e9; s.bleed=0; rig.free=false; rig.set_process(false); Cfg.v.fps=false; g.hud.visible=false; fx.grade.visible=false; get_viewport().msaa_3d=Viewport.MSAA_4X if not thu else Viewport.MSAA_2X
	c=rig.cam; c.projection=Camera3D.PROJECTION_PERSPECTIVE; c.keep_aspect=Camera3D.KEEP_HEIGHT; c.near=.15; c.far=420
	L=ColorRect.new(); L.set_anchors_preset(Control.PRESET_FULL_RECT); L.mouse_filter=Control.MOUSE_FILTER_IGNORE; M=ShaderMaterial.new(); M.shader=load("res://shaders/phim.gdshader"); L.material=M; add_child(L)
	g.war.set_process(false); s.tickets=[1e9,1e9]; tw=s.tw; clear(); khu_suong(); nm=OS.get_environment("SC"); den(); await call("k_"+nm); await get_tree().process_frame; get_tree().quit()
func khu_suong()->void: # suong phu len ca o vuong cua hat phat sang: tat suong rieng cho cac hat do
	for k in ["glow","snow"]: var z:Shader=MB.sh(k); z.code=z.code.replace("render_mode unshaded,","render_mode unshaded, fog_disabled,")
func p(k:String,v)->void: M.set_shader_parameter(k,v)
# ---- anh sang: do cao mat troi, huong, mau, nang luong, mau bong, muc bong, suong, day suong
func den(el:=24.0,az:=130.0,col:=Color(1,.86,.68),en:=1.2,ac:=Color(.50,.60,.85),ae:=.45,fog:=Color(.62,.68,.78),fd:=.012,sd:=110.0)->void:
	var d:=Vector3(cos(deg_to_rad(el))*sin(deg_to_rad(az)),sin(deg_to_rad(el)),cos(deg_to_rad(el))*cos(deg_to_rad(az))); rig.sun.look_at_from_position(d*10,Vector3.ZERO); rig.sun.light_color=col; rig.sun.light_energy=en; rig.sun.directional_shadow_max_distance=sd; rig.sun.shadow_blur=1.0
	var e:Environment=rig.env; e.ambient_light_color=ac; e.ambient_light_energy=ae; e.background_color=fog; e.fog_enabled=true; e.fog_light_color=fog; e.fog_density=fd; e.fog_light_energy=1.0; e.fog_sky_affect=1.0; e.fog_sun_scatter=.16; e.glow_intensity=.55; e.glow_bloom=.03; e.glow_hdr_threshold=.95
func at(pos_:Vector3,look:Vector3,fov:float)->void:
	sh=fx.shake; var n:=fx.now; var j:=Vector3(sin(n*47),sin(n*61),sin(n*53))*sh*.10+Vector3(sin(n*.9),sin(n*1.3+1),sin(n*.7+2))*.012
	c.fov=fov; c.position=pos_+j; c.look_at(look+j*1.6,Vector3.UP); var d:=pos_.distance_to(look); rig.focus=look*Vector3(1,0,1); rig.tf=rig.focus; rig.size=clampf(2*d*tan(deg_to_rad(fov*.5)),9,46); rig.tsize=rig.size; var f:=(look-pos_)*Vector3(1,0,1); rig.yaw=atan2(-f.x,-f.z); rig.tyaw=rig.yaw
	fx.sm.set_shader_parameter("px",d/900.0)
func hien()->void:
	for u in s.units: u.seen=9.0
	for v in s.vehs: v.seen=9.0
	for q in dr: if not q[0].dead: q[0].path=PackedVector3Array([q[0].pos+q[1]*20]); q[0].pi=0; q[0].order="move"
	for q in wk: if q[0].st==Unit.ALIVE: q[0].path=PackedVector3Array([q[0].pos+q[1]*6]); q[0].pi=0; q[0].supp=0; q[0].run=chay
	if hk: hk.call()
	if tw and tt>=0: tw.tick(get_process_delta_time())
func cho(sec:float)->void: # chay truoc cho moi thu vao guong
	p("black",1.0); for i in int(sec*F): hien(); await get_tree().process_frame
	p("black",0.0)
# quay: A,B = [vi tri, diem nhin, goc]; ev=[[giay man hinh,ham]]
func quay(dur:float,A:Array,B:Array,ev:=[],o:={})->void:
	var n:=int(round(dur*F)); print("SEG ",Engine.get_process_frames()," ",n," ",nm); var ks:=OS.get_environment("KS").split(",") if thu else PackedStringArray(); var marks:=[]; for k in ks: marks.append(int(float(k)*n))
	for i in n:
		var t:=float(i)/F; var u:=float(i)/n; u=lerpf(u,smoothstep(0,1,u),float(o.get("em",.5))); var q:Vector3=Vector3.ZERO
		if o.has("fol"): q=o.fol.call()
		at((A[0] as Vector3).lerp(B[0],u)+q,(A[1] as Vector3).lerp(B[1],u)+q,lerpf(A[2],B[2],u)); hien()
		var fi:float=o.get("fi",0.0); var fo:float=o.get("fo",0.0); p("black",maxf(clampf(1-t/fi,0,1) if fi>0 else 0.0,clampf(1-(dur-t)/fo,0,1) if fo>0 else 0.0)); p("t",fmod(t*7.0,10.0))
		while ev.size()>0 and ev[0][0]<=t: ev[0][1].call(); ev.pop_front()
		await get_tree().process_frame
		if i in marks: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(OS.get_environment("SHOTD")+"/ph_%s_%d.jpg"%[nm,marks.find(i)],.9)
func an(u:Unit,k:String)->void: u.play(k,true)
func di(q:Squad,d:Vector3)->void: for u in q.m: wk.append([u,d.normalized()]); u.yaw=atan2(d.x,d.z); u.tyaw=u.yaw
func lai(v:Vehicle,d:Vector3)->void: dr.append([v,d.normalized()]); v.yaw=atan2(d.x,d.z); v.tyaw=v.yaw; v.sp=Sim.VK[v.kind][1]
func cham(k:float)->Callable: return func(): Engine.time_scale=k
func nha(x:float,z:float): # nha gan nhat
	var b=null; for q in g.town.blds: if b==null or q.center().distance_to(V(x,z))<b.center().distance_to(V(x,z)): b=q
	return b
# ================ I. IM LANG
func k_a1()->void: # thi tran trong, binh minh
	den(6,268,Color(1,.70,.46),1.35,Color(.40,.52,.88),.48,Color(.55,.58,.74),.009); p("blur",7.0); p("fy",.62); p("gain",Vector3(.95,.97,1.05)); p("con",1.12)
	await cho(1); await quay(4.8,[Vector3(66,.7,-1.2),Vector3(20,3.4,-3),34],[Vector3(61,1.0,-1.4),Vector3(16,3.9,-3),34],[],{fi=2.2,em=.2})
func k_a2()->void: # tieu doan di vao nang
	den(9,205,Color(1,.72,.48),1.15,Color(.42,.52,.85),.42,Color(.52,.54,.68),.009); p("blur",6.0); p("fy",.6); p("con",1.12)
	chay=false; for q in [[27,24],[24,29],[29,33],[25,38]]: di(sq(0,"rifle",q[0],q[1]),V(0,-1))
	await cho(1); await quay(4.8,[Vector3(30.2,1.1,46),Vector3(26,2.4,12),36],[Vector3(29.6,1.9,42),Vector3(26,2.6,4),36],[],{em=.2})
func k_a3()->void: # bong linh di ngang nang
	den(7,5,Color(1,.70,.44),1.5,Color(.38,.48,.85),.36,Color(.54,.54,.66),.013); p("blur",8.0); p("con",1.2); chay=false; var a:=sq(0,"rifle",2,-3,100); var b:=sq(0,"mg",-6,-3,100); di(a,V(1,0)); di(b,V(1,0)); var i:=0
	for u in a.m+b.m: u.pos=V(5-i*1.9,-3.4+(i%2)*1.5); i+=1
	await cho(.8); var u0:Unit=a.m[1]; var f:=func()->Vector3: return Vector3(u0.pos.x,0,-3)
	await quay(2.4,[Vector3(-1.5,.75,-7.6),Vector3(-1.2,1.25,0),40],[Vector3(-2.6,.75,-7.4),Vector3(-2.0,1.25,0),40],[],{em=.1,fol=f})
func k_a4()->void: # tang hien ra tu suong
	den(8,200,Color(1,.76,.55),1.1,Color(.45,.55,.85),.42,Color(.52,.56,.68),.026); p("blur",7.0); p("con",1.15); for i in 3: lai(veh(0,"tank",27,-52-i*13,0),V(0,1))
	await cho(1.6); await quay(2.4,[Vector3(23.9,.55,-25),Vector3(27,1.6,-42),30],[Vector3(23.9,.6,-24.4),Vector3(27.2,1.5,-36),32],[],{em=.1})
func k_a5()->void: # ba nong phao
	den(7,70,Color(1,.66,.42),1.4,Color(.36,.46,.82),.40,Color(.50,.52,.68),.010); p("blur",6.0); p("con",1.15); var L:=[]
	for i in 3: L.append(veh(0,"sph",66+i*9,72,PI+.5))
	for v in L: v.cd=99
	await cho(1.2); for v in L: v.gp=V(30,-30)
	await cho(1.5); await quay(2.4,[Vector3(61.5,.8,80),Vector3(73,2.6,70),36],[Vector3(61,.8,79),Vector3(73,2.9,70),36],[[1.75,func(): L[0].cd=0],[1.95,func(): L[1].cd=0],[2.12,func(): L[2].cd=0]],{em=.1})
# ================ II. NAM VUNG DAT
func k_b1()->void: # bang vo
	den(11,250,Color(1,.84,.68),1.25,Color(.42,.58,.92),.48,Color(.62,.72,.86),.008); p("blur",5.0); p("con",1.12); p("gain",Vector3(.95,1.0,1.06)); var L:=[]
	for i in 4: var v:=veh(1,"tank" if i%2==0 else "apc",20+i*12,-25,0); lai(v,V(-1,.02)); L.append(v)
	await cho(1.0); var no:=func(i): var q:Vector3=L[i].pos; g.town.crack(q,7.5); fx.plume(q,10,14,Color(.80,.92,1,.9)); fx.sound("boom0",q,2); fx.debris(q,Vector3(0,6,0),70,Color(.8,.92,1),.5,8); fx.ring(q,9,.8,Color(.9,.96,1,.7)); fx.shake=1.0; tw.sink(L[i])
	await quay(4.8,[Vector3(-7,.9,-17.5),Vector3(12,1.8,-25.5),40],[Vector3(-6,1.5,-15.5),Vector3(7,1.4,-25),42],[[1.2,cham(.55)],[1.25,no.bind(0)],[2.9,no.bind(1)]],{em=.3})
func k_b2()->void: # rung chay
	den(9,150,Color(1,.60,.34),1.3,Color(.52,.48,.62),.5,Color(.50,.32,.24),.009); p("blur",6.0); p("con",1.18); p("sat",1.08); fx.snow_on(false)
	for i in g.town.trees.size(): var t=g.town.trees[i]; if t.p.z>4 and t.p.z<30 and absf(t.p.x-2)<26 and (i%2==0 or t.p.z<14): tw.light(i)
	for i in tw.x.bn: tw.x.bn[i]=s.time+30
	for i in 15: fx.burn(Vector3(-22+i*3.4,.6,24+sin(i*2.1)*3),4.2,60)
	di(sq(0,"rifle",1,20),V(.05,1)); di(sq(0,"rifle",10,17),V(-.1,1)); di(sq(0,"mg",-8,17),V(.12,1))
	await cho(1.2); await quay(4.8,[Vector3(5,.9,45),Vector3(1,4.6,18),42],[Vector3(7,1.3,48),Vector3(1,4.2,20),42],[[2.6,func(): fx.explosion(V(-9,24),8); fx.sound("boom1",V(-9,24))]],{em=.2})
func k_b3()->void: # bao cat
	den(16,215,Color(1,.68,.38),.85,Color(.80,.60,.45),.42,Color(.74,.50,.29),.022); p("blur",5.0); p("con",1.15); var D:=V(-.8,-.62)
	for q in [[77,70,"tank"],[86,65,"tank"],[74,81,"tank"],[91,79,"apc"]]: lai(veh(0,q[2],q[0],q[1],0),D)
	hk=func(): if randf()<.5*Engine.time_scale: var z=fx.puff(Vector3(randf_range(30,90),randf_range(.4,5),randf_range(30,80)),randf_range(7,13),Color(.93,.72,.46,.34),randf_range(2,3.4),Vector3(-13,.4,5),.45); z.dr=.02
	await cho(1.6); await quay(2.4,[Vector3(44,.8,45),Vector3(66,2.6,61.5),32],[Vector3(44.4,.9,45.4),Vector3(63,2.6,59.5),32],[],{em=.1})
func k_b4()->void: # pha tuong thanh
	den(18,10,Color(1,.78,.50),1.05,Color(.70,.62,.60),.42,Color(.80,.66,.46),.010); p("blur",5.0); p("con",1.15); var v:=veh(0,"tank",.5,-26,PI); lai(v,V(0,-1)); v.sp=0; dr.clear()
	var B:=func():
		for i in g.works.items.duplicate(): if i.k=="wall" and i.p.distance_to(V(0,-36))<5.5: g.works.destroy(i)
		for q in [[0,1,-36],[-3,2,-36],[3,1,-36.5]]: fx.explosion(Vector3(q[0],q[1],q[2]),8); fx.debris(Vector3(q[0],1.5,q[2]),Vector3(0,4,-9),60,Color(.74,.58,.38),.55,7)
		fx.shake=1.3; fx.sound("boom0",V(0,-36),4); Engine.time_scale=.6
	await cho(1.2); lai(v,V(0,-1)); v.sp=0; await quay(2.4,[Vector3(4.6,.8,-51),Vector3(0,2.6,-36),44],[Vector3(5.2,.9,-52),Vector3(0,2.0,-36),44],[[.35,B]],{em=.1})
func k_b5()->void: # thuyen do bo
	den(12,265,Color(1,.86,.66),1.15,Color(.50,.66,.70),.46,Color(.56,.66,.64),.010); p("blur",5.0); p("con",1.12); tt=-1; var L:=[]
	for i in 4:
		var n:Node3D=tw._boat(); s.add_child(n); n.rotation.y=PI/2; var q:=sq(0,["rifle","mg","rifle","at"][i],-40,40+i*4); L.append([n,q,-98.0-[0,7,3,12][i],24.0+[0,8,-9,-17][i]])
	hk=func(): for i in L.size():
		var b=L[i]; b[2]+=get_process_delta_time()*7.5; b[0].position=Vector3(b[2],.12+sin(s.time*2.4+i)*.09,b[3]); b[0].rotation.x=sin(s.time*2+i)*.03
		for k in b[1].m.size(): var u:Unit=b[1].m[k]; u.path.clear(); u.pos=b[0].position+Vector3(-1.6+(k/2)*1.7,.32,(k%2)*1.1-.55); u.yaw=PI/2; u.tyaw=PI/2; u.supp=0; u.play("crouch_aim" if k<2 else "crouch")
		if randf()<.7: fx.puff(b[0].position+Vector3(3.4,-.1,randf_range(-1,1)),1.7,Color(.86,.92,.95,.55),1.0,Vector3(2,.7,0))
	await cho(1.2); await quay(2.4,[Vector3(-63,.9,37),Vector3(-84,1.0,24),34],[Vector3(-63,1.0,35),Vector3(-80,1.0,24),34],[[.5,func(): fx.plume(V(-76,33),8,10,Color(.80,.90,.92,.9)); fx.sound("boom1",V(-76,33))],[1.5,func(): fx.plume(V(-88,12),9,10,Color(.80,.90,.92,.9)); fx.sound("boom0",V(-88,12))]],{em=.1})
func k_b6()->void: # sap cau duoi doan xe
	den(14,120,Color(1,.80,.55),1.3,Color(.46,.60,.66),.44,Color(.56,.64,.62),.009); p("blur",5.0); p("con",1.12); var L:=[]
	for i in 4: var v:=veh(1,"truck" if i!=1 else "tank",16+i*9.5,-34,0); lai(v,V(-1,0)); L.append(v)
	var B:=func(): tw.x.chg=[0]; tw.x.ab.boom=1; tw.use("boom"); fx.shake=1.4; Engine.time_scale=.45
	await cho(1.0); await quay(4.8,[Vector3(3,.9,-19),Vector3(-2,2.6,-34),46],[Vector3(1,1.7,-17),Vector3(-2,3.0,-34),46],[[1.2,B],[3.6,cham(.7)]],{em=.2})
# ================ III. NGUOI CHI HUY: bay tu mat dat len goc nhin tran that
func k_c1()->void:
	get_window().content_scale_factor=get_window().size.y/720.0; den(30,140,Color(1,.86,.70),1.15,Color(.60,.68,.90),.52,Color(.66,.70,.80),.010,260); p("blur",7.0); s.both_ai=false; g.shown=true; var a:=sq(0,"rifle",9,2,500); var b:=sq(0,"mg",17,3,500); var t1:=veh(0,"tank",27,16,PI); var t2:=sq(0,"rifle",20,8,500); sq(0,"at",34,6,500)
	for q in [["rifle",8,-30],["mg",16,-32],["rifle",22,-34],["rifle",34,-26]]: sq(1,q[0],q[1],q[2],160,V(0,1))
	var e:=veh(1,"apc",27,-42,0,380); s.pts[0]=402; s.tickets=[231.0,204.0]; g.war.set_process(true); await cho(2.4); g.hud.modulate.a=0; g.hud.visible=true
	var n:=int(7.2*F); print("SEG ",Engine.get_process_frames()," ",n," ",nm); var ks:=OS.get_environment("KS").split(",") if thu else PackedStringArray(); var P0:=Vector3(18.5,1.3,13); var L0:=Vector3(16,1.4,-20); var ev:=[[3.4,func(): g.sel=[a,b]],[3.9,func(): s.order_move([a],V(9,-10),true); s.order_move([b],V(17,-9),true)],[4.5,func(): g.sel=[t1]; s.order_move([t1],V(27,-4),true)],[4.6,func(): free_all()],[5.5,boom(12,.1,-31,"arty")],[5.9,boom(20,.1,-33,"arty")],[6.3,boom(34,.1,-27,"arty")],[6.6,func(): g.sel=[a,b,t2,t1]]]
	for i in n:
		var t:=float(i)/F; var u:=smoothstep(0.0,1.0,clampf((t-.5)/3.6,0,1)); u=lerpf(u,smoothstep(0,1,u),.5); var fv:=exp(lerpf(log(42.0),log(11.0),u)); var el:=lerpf(deg_to_rad(1.5),deg_to_rad(35.264),u); var yw:=lerpf(.08,PI/4,u); var sz:=lerpf(12.0,42.0,u); var D:=sz*.5/tan(deg_to_rad(fv*.5)); var lk:=V(18.0,-4).lerp(V(19,-12),u)+Vector3(0,lerpf(1.6,0,u),0)
		var q:=lk+Vector3(sin(yw)*cos(el),sin(el),cos(yw)*cos(el))*D; at(q,lk,fv); rig.env.fog_density=lerpf(.010,.0002,smoothstep(0,.6,u)); p("blur",7.0*(1-u)); p("bars",1.0-smoothstep(.75,1.0,u)); p("vig",lerpf(.55,.25,u)); g.hud.modulate.a=smoothstep(.86,1.0,u); p("grain",lerpf(.035,.0,u))
		for z in s.units: if z.team==1: z.seen=9
		for z in s.vehs: z.seen=9
		while ev.size()>0 and ev[0][0]<=t: ev[0][1].call(); ev.pop_front()
		await get_tree().process_frame
		for k in ks.size(): if int(float(ks[k])*n)==i: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(OS.get_environment("SHOTD")+"/ph_c1_%d.jpg"%k,.9)
# ================ IV. DAN DAP
func k_d1()->void: # tang khai hoa
	den(10,240,Color(1,.72,.48),1.3,Color(.40,.52,.88),.44,Color(.54,.58,.72),.011); p("blur",7.0); p("con",1.15); var v:=veh(0,"tank",27,-36,0); v.cd=99
	await cho(1); v.gp=Vector3(27,1.5,40); await cho(.5); await quay(1.8,[Vector3(23.6,.8,-25.5),Vector3(27,1.7,-36),36],[Vector3(23.5,.8,-25),Vector3(27,1.7,-36),36],[[.3,func(): v.cd=0; Engine.time_scale=.6]],{em=0})
func k_d2()->void: # sung may
	den(9,20,Color(1,.72,.48),1.4,Color(.38,.50,.88),.40,Color(.50,.54,.70),.012); p("blur",8.0); p("con",1.15); sq(0,"mg",11,-7,900); sq(0,"rifle",18,-7,900); for q in [[4,-34],[12,-36],[20,-34]]: sq(1,"rifle",q[0],q[1],900,V(0,1))
	await cho(3); free_all(); await cho(1.5); await quay(1.8,[Vector3(7.4,1.0,-11.6),Vector3(12,1.1,-6.5),36],[Vector3(7.8,1.0,-11.8),Vector3(12.6,1.1,-6.5),36],[[.7,boom(4.5,.1,-6,"gren")]],{em=0})
func k_d3()->void: # may bay cam tu, nhin tu mui
	den(20,140,Color(1,.84,.66),1.2,Color(.48,.58,.88),.46,Color(.62,.68,.78),.008); p("blur",0.0); p("sat",.55); p("con",1.25); p("vig",.9); p("grain",.13); p("ca",.006); var v:=veh(1,"tank",27,-34,0); lai(v,V(0,1)); sq(1,"rifle",21,-30,100,V(0,1))
	await cho(.8); var n:=int(2.4*F); var e:Vector3=v.pos
	print("SEG ",Engine.get_process_frames()," ",n," ",nm); var ks:=OS.get_environment("KS").split(",") if thu else PackedStringArray(); var A:=Vector3(4,19,44)
	for i in n:
		var u:=float(i)/n; var w:=pow(u,1.35); hien(); e=v.pos+Vector3(0,1.7,0); var q:=A.lerp(e,w); q.y=lerpf(19.0,e.y+1.0,smoothstep(0,1,w)); q.x+=sin(u*9)*1.6*(1-w); at(q.lerp(e,.0),e+Vector3(sin(u*13)*.8,cos(u*11)*.5,0)*(1-w),62); c.rotate_object_local(Vector3.BACK,sin(u*8)*.16*(1-w)+randf_range(-.004,.004)); p("t",fmod(u*50,10)); p("white",smoothstep(.985,1.0,u))
		await get_tree().process_frame
		for k in ks.size(): if int(float(ks[k])*n)==i: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(OS.get_environment("SHOTD")+"/ph_d3_%d.jpg"%k,.9)
func k_d4()->void: # xe no tung thap phao
	den(9,215,Color(1,.70,.44),1.2,Color(.40,.50,.86),.42,Color(.50,.54,.68),.012); p("blur",6.0); p("con",1.15); var v:=veh(1,"tank",27,-46,0,9000); lai(v,V(0,1)); di(sq(0,"rifle",25,-26,900),V(-.4,1))
	await cho(1); await quay(2.4,[Vector3(23.8,.8,-22),Vector3(27,2.4,-38),40],[Vector3(23.6,1.0,-21),Vector3(27,3.0,-38),40],[[.3,func(): Engine.time_scale=.55; s.hurt_v(v,99999,V(27,14),null); fx.explosion(v.pos+Vector3(0,1,0),12); fx.shake=1.3]],{em=0})
func k_d5()->void: # phao kich chien hao
	den(8,190,Color(1,.60,.36),1.1,Color(.42,.42,.56),.38,Color(.34,.28,.30),.013); p("blur",6.0); p("con",1.18); di(sq(0,"rifle",-6,18),V(.1,-1)); di(sq(0,"rifle",3,22),V(-.05,-1)); di(sq(0,"mg",8,17),V(-.1,-1)); var ev:=[]; var i:=0
	for q in [[-9,-6],[7,-14],[-2,-22],[12,-4],[-12,-18]]: ev.append([.15+i*.32,boom(q[0],.1,q[1],"arty")]); i+=1
	await cho(1); await quay(1.8,[Vector3(1,1.0,30),Vector3(0,3.0,0),40],[Vector3(1,1.1,27.5),Vector3(0,3.0,-3),40],ev,{em=0})
func k_d6()->void: # keo thuong binh
	den(9,20,Color(1,.70,.46),1.35,Color(.38,.50,.88),.42,Color(.50,.54,.70),.013); p("blur",9.0); p("con",1.15); var a:=sq(0,"rifle",9,-7,400); var m:=sq(0,"rifle",14,-7,400); var w:Unit=a.m[2]; w.pos=V(12,-2); w.path.clear(); w.st=Unit.DOWN; w.bleed=70; w.play("wounded"); s.ground.blood(w.pos,.8); m.m[5].pos=V(15,0)
	await cho(3.4); var f:=func()->Vector3: return w.pos
	await quay(2.4,[Vector3(-3.6,.8,-4.6),Vector3(.3,.6,.4),32],[Vector3(-3.3,.8,-4.6),Vector3(.3,.6,.4),32],[[.6,boom(18,.1,3,"rpg")]],{em=0,fol=f})
func k_d7()->void: # RPG
	den(10,250,Color(1,.72,.46),1.3,Color(.40,.52,.88),.42,Color(.52,.56,.70),.011); p("blur",7.0); p("con",1.15); var e:=veh(1,"tank",27,-26,0,200); lai(e,V(0,1)); var a:=sq(0,"at",27,12,300,V(0,-1)); a.m[0].pos=V(28.3,9.4)
	var ex:Array[RID]=[]; for k in g.town.bodies: if k!=e.body: ex.append(k)
	await cho(.8); await quay(1.8,[Vector3(30.0,1.4,13.6),Vector3(27.4,1.7,-14),36],[Vector3(29.9,1.4,13.0),Vector3(27.4,1.7,-14),36],[[.25,func(): var u=a.m[0]; s.fire_shell(u,u.eye(),e.chest(),"rpg",46,ex,e); fx.sound("rpg",u.eye()); u.play("fire",true)]],{em=0})
func k_d8()->void: # phao tu hanh dem
	den(14,120,Color(.55,.68,1),.55,Color(.30,.40,.70),.34,Color(.10,.13,.22),.012); p("blur",5.0); p("con",1.2); var L:=[]
	for i in 4: var v:=veh(0,"sph",60+i*9,70+i*1.5,PI+.35); v.cd=99; L.append(v)
	await cho(1); for v in L: v.gp=V(30,-30)
	await cho(1.4); var ev:=[]; for i in 4: ev.append([.12+i*.36,func(): L[i].cd=0; fx.light(L[i].pos+Vector3(-1,4,-4),6,.25)])
	await quay(1.8,[Vector3(56,1.2,82),Vector3(74,3.4,68),40],[Vector3(56.8,1.2,81),Vector3(74,3.4,68),40],ev,{em=0})
# ================ V. SAP DO, TAN TRO, TEN
func k_e1()->void: # nha sau tang do
	den(16,60,Color(1,.62,.38),1.25,Color(.46,.46,.60),.42,Color(.42,.33,.32),.007); p("blur",4.0); p("con",1.15); var b=nha(14,14); print(b.rect()," tang ",b.fl," doan ",b.ns); di(sq(0,"rifle",30,18,900),V(.05,1)); di(sq(0,"rifle",28,10,900),V(.05,1)); di(sq(0,"at",33,13,900),V(0,1)); wk=wk.filter(func(q): return true)
	var r:Rect2=b.rect(); var ev:=[]; for i in 6: ev.append([.2+i*.2,boom(r.end.x+.4,2+i%3*2.5,r.position.y+r.size.y*(.1+.16*i),"shell")])
	ev.append([1.5,func(): g.town.collapse(b); Engine.time_scale=.5; fx.shake=1.5]); ev.append([4.6,cham(.35)])
	var tb:=[1e9]; ev.insert(ev.size()-1,[1.6,func(): tb[0]=s.time]); hk=func(): # bui cuon tran ra duong
		var k:float=s.time-tb[0]-.15; if k>0 and k<2.6 and randf()<70*get_process_delta_time(): var a:=randf_range(-.5,1.6); var z=fx.puff(Vector3(r.get_center().x+randf_range(-6,8),randf_range(.8,3),r.end.y-randf()*8),randf_range(9,15),Color(.50,.44,.40,.9),randf_range(3,5),Vector3(sin(a)*15,.5,cos(a)*19),.35); z.dr=.3
	await cho(.6); await quay(6.0,[Vector3(30.5,.8,37),Vector3(19.5,8.6,14),58],[Vector3(31,1.1,43),Vector3(21,6.2,14),58],ev,{em=.2})
func k_e2()->void: # mot nguoi giua tan tro
	den(5,180,Color(1,.44,.20),1.5,Color(.44,.38,.50),.34,Color(.46,.22,.15),.014); p("blur",6.0); p("con",1.2); p("fy",.6)
	for q in [[-9,2],[8,-6],[-5,-16],[12,8],[4,-26],[-14,-10]]: s.explode(V(q[0],q[1]),"arty",null); fx.burn(V(q[0],q[1])+Vector3(0,.4,0),3.6,99)
	for q in [[-7,-4,.6],[7,2,-.5],[-3,-24,1.3]]: var v:=veh(1,"tank",q[0],q[1],q[2]); s.hurt_v(v,99999,V(0,20),null)
	await cho(4.5); var a:=sq(0,"rifle",0,8,900,V(0,-1)); for i in a.m.size(): var u:Unit=a.m[i]; u.pos=V([0,40,42,44,46,48][i],[8,60,60,60,60,60][i]); u.path.clear(); u.yaw=PI; u.tyaw=PI
	var u0:Unit=a.m[0]; hk=func(): u0.pos=V(0,8); u0.path.clear(); u0.yaw=PI; u0.tyaw=PI; u0.supp=0; u0.play("idle"); if randf()<.6: fx.ember(Vector3(randf_range(-12,12),randf_range(0,2),randf_range(-14,12)),1)
	await cho(.6); await quay(6.0,[Vector3(.9,1.4,12.4),Vector3(0,1.3,0),36],[Vector3(1.6,2.3,19),Vector3(0,1.7,0),40],[],{em=.6,fo=.8})
func k_e3()->void: # nen dem tuyet cho ten game
	den(10,200,Color(.60,.74,1),.55,Color(.26,.36,.66),.36,Color(.10,.14,.24),.014); p("blur",9.0); p("fr",.05); p("con",1.15); g.war.cf={}; for i in 3: fx.burn(V([20,34,28][i],[-20,-34,-46][i]),3.0,99)
	await cho(2); await quay(7.2,[Vector3(27,2.4,34),Vector3(27,5.0,0),40],[Vector3(27,3.0,28),Vector3(27,5.4,-6),40],[],{em=0,fi=1.0,fo=1.4})
