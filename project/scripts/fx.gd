class_name FX extends Node3D
class Puff:
	var p:Vector3
	var v:Vector3
	var s0:float
	var s1:float
	var t:=0.0
	var life:float
	var c:Color
	var r:float
	var f0:=0.0
	var f1:=63.0
	var b:=1.0
	var fire:=false
	var dep:=0.0
	var fade:=true
	var alb:=1.0
class Tr:
	var p:Vector3
	var d:Vector3
	var left:float
	var sp:float
	var len:float
	var c:Color
	var w:float
	var hit:=0
	var n:=Vector3.UP
	var trail:=0.0
	var tl:=0.0
	var arc:=0.0
var puffs:Array[Puff]=[]; var trs:Array[Tr]=[]; var glows:=[]; var mf:MultiMesh; var ms:MultiMesh; var mg:MultiMesh; var md:MultiMesh; var di:=0; var dm:ShaderMaterial; var sm:ShaderMaterial
var lights:=[]; var li:=0; var now:=0.0; var town; var rig; var snd:={}; var pool:Array[AudioStreamPlayer]=[]; var pi:=0; var sq:=[]; var shake:=0.0; var fires:=[]; var last:={}; var sparks:=[]; var chunks:=[]; var grade:ColorRect; var q:=1.0; var flakes:MultiMesh; var upool:AudioStreamPlayer
func mm(me:Mesh,n:int,mat:Material,pr:=0)->MultiMesh:
	var m:=MultiMesh.new(); m.transform_format=1; m.use_colors=true; m.use_custom_data=true; m.mesh=me; m.instance_count=n; m.custom_aabb=AABB(Vector3(-400,-50,-400),Vector3(800,300,800)); m.visible_instance_count=0
	var x:=MultiMeshInstance3D.new(); x.multimesh=m; x.material_override=mat; x.cast_shadow=0; mat.render_priority=pr; add_child(x); return m
func _ready()->void:
	var q:=QuadMesh.new()
	for k in ["fire","smoke"]:
		var i:=MB.img(k+".png"); i.generate_mipmaps(); var m:=ShaderMaterial.new(); m.shader=load("res://shaders/puff.gdshader"); m.set_shader_parameter("atlas",ImageTexture.create_from_image(i)); m.set_shader_parameter("noise",MB.noise); m.set_shader_parameter("fire",1.0 if k=="fire" else 0.0)
		if k=="fire": mf=mm(q,150,m,2)
		else: ms=mm(q,440,m,1)
	var gm:=ShaderMaterial.new(); gm.shader=load("res://shaders/glow.gdshader"); mg=mm(q,700,gm,3)
	dm=ShaderMaterial.new(); dm.shader=load("res://shaders/debris.gdshader"); md=mm(BoxMesh.new(),2200,dm); md.visible_instance_count=2200
	for i in 2200: md.set_instance_transform(i,Transform3D(Basis(),Vector3(0,-90,0))); md.set_instance_custom_data(i,Color(0,0,0,1e6))
	sm=ShaderMaterial.new(); sm.shader=load("res://shaders/snow.gdshader"); var fl:=mm(q,420,sm,4); fl.visible_instance_count=420; flakes=fl
	for i in 420: fl.set_instance_transform(i,Transform3D(Basis(),Vector3(randf(),randf(),randf())))
	for i in 3: var l:=OmniLight3D.new(); l.omni_range=22; l.light_color=Color(1,.62,.28); l.light_energy=0; add_child(l); lights.append([l,0.0,0.0])
	for i in 28: var a:=AudioStreamPlayer.new(); a.bus="SFX"; add_child(a); pool.append(a)
	for n in ["rifle0","rifle1","rifle2","mg0","mg1","cannon","boom0","boom1","grenade","rpg","hit0","hit1","hit2","crack","collapse","click","radio","loop_wind","loop_engine"]: snd[n]=AudioStreamWAV.load_from_file(ProjectSettings.globalize_path("res://assets/%s.wav"%n))
	var w:AudioStreamWAV=snd["loop_wind"]; w.loop_mode=1; w.loop_end=int(w.get_length()*w.mix_rate); var a2:=AudioStreamPlayer.new(); a2.stream=w; a2.volume_db=-17; a2.bus="GIO"; upool=AudioStreamPlayer.new(); upool.bus="UI"; add_child(upool); add_child(a2); a2.play()
var rec:=false; var on:=false; var out=null
func sound(n:String,at:Vector3,vol:=0.0,pv:=.07)->void:
	if on and rec: out.append(["sd",n,at,vol])
	var k:String=n.rstrip("0123456789"); if now-last.get(k,-1.0)<.035: return
	last[k]=now; var d:=Vector2(at.x-rig.focus.x,at.z-rig.focus.z).length(); var db:float=vol-d*.17-maxf(0,rig.size-26)*.13
	if db>-38: sq.append([now+d/340.0,n,db,randf_range(1-pv,1+pv)])
func tone(c:Color)->void: grade.material.set_shader_parameter("tone",c)
func snow_on(b:bool)->void: flakes.visible_instance_count=420 if b else 0
func ui(n:String,db:=-8.0)->void: upool.stream=snd[n]; upool.volume_db=db; upool.play()
func _play(n:String,db:float,p:float)->void: var a:=pool[pi]; pi=(pi+1)%pool.size(); a.stream=snd[n]; a.volume_db=db; a.pitch_scale=p; a.play()
func puff(p:Vector3,s:float,c:Color,life:float,v:=Vector3.ZERO,s0:=.35)->Puff:
	var x:=Puff.new(); x.p=p; x.v=v; x.s1=s; x.s0=s*s0; x.c=c; x.life=life; x.r=randf_range(-.5,.5); x.f0=randf_range(3,9); x.f1=x.f0+randf_range(16,26); x.s1=s*1.35; x.s0=s*s0*1.35
	if puffs.size()<(430 if life>1.2 else 380)*q and (q>=1 or randf()<q+.25): puffs.append(x)
	return x
func debris(p:Vector3,v:Vector3,n:int,c:Color,sz:=.18,spread:=4.5)->void:
	for i in int(n*q):
		var d:=Vector3(randf_range(-1,1),randf_range(.2,1.5),randf_range(-1,1))*spread*randf_range(.4,1.2); var s:=sz*randf_range(.3,1.1); var cc:=c.darkened(randf_range(0,.5)); cc.a=1
		_deb(p,d+v,Basis(Vector3(randf(),randf(),.1).normalized(),randf()*6).scaled(Vector3(s,s*randf_range(.3,.8),s*randf_range(.5,1.4))),cc)
func _deb(p:Vector3,v:Vector3,b:Basis,c:Color)->void: md.set_instance_transform(di,Transform3D(b,p)); md.set_instance_custom_data(di,Color(v.x,v.y,v.z,now)); md.set_instance_color(di,c); di=(di+1)%2200
func spikes(p:Vector3,n:int,sp:float,sz:float,c:Color)->void:
	for i in n: var a:=randf()*TAU; var e:=randf_range(.7,1.5); var cc:=c.lightened(randf_range(0,.35)); cc.a=.5; _deb(p,Vector3(cos(a)*cos(e),sin(e),sin(a)*cos(e))*sp*randf_range(.45,1.1),Basis().scaled(Vector3.ONE*sz*randf_range(.5,1.2)),cc)
func flash(p:Vector3,s:float,c:Color,t:=.09,k:=1)->void: glows.append([p,s,c,t,t,k])
func flame(p:Vector3,s:float,life:float,v:=Vector3(0,1.2,0))->void: # luoi lua lay tu mo phong
	var x:=Puff.new(); x.p=p; x.s0=s*1.1; x.s1=s*1.9; x.life=life; x.v=v; x.c=Color.WHITE; x.fire=true; x.f0=randf_range(1,4); x.f1=x.f0+randf_range(9,14); x.r=randf_range(-.6,.6)
	if puffs.size()<470: puffs.append(x)
func muzzle(p:Vector3,d:Vector3,s:float,smoke:=true)->void:
	if on and rec: out.append(["mz",p,d,s,smoke])
	glows.append([p+d*s*.42,s*randf_range(.8,1.25),Color(2.4,1.15,.28),.055,.055,3,d,randf()]); flash(p,s*.55,Color(2.2,1.3,.5),.05); flash(Vector3(p.x,.06,p.z),s*2.6,Color(.55,.27,.07),.06,2)
	if smoke: puff(p+d*s*.5,s*.55,Color(.86,.86,.88,.42),.8,d*2.2+Vector3(0,.4,0),.3)
func spark(p:Vector3,n:int,sp:float,dir:=Vector3.ZERO)->void:
	for i in n:
		if sparks.size()>170*q: return
		var v:=(Vector3(randf_range(-1,1),randf_range(-.1,1.3),randf_range(-1,1)).normalized()+dir)*sp*randf_range(.35,1.15); var L:=randf_range(.25,.75); sparks.append([p,v,L,L])
func chunk(p:Vector3,v:Vector3,s:float,hot:bool)->void: if chunks.size()<26: chunks.append([p,v,s,hot,0.0])
func burn(p:Vector3,s:float,secs:float)->void: fires.append([p,0.0,.42,s,now+secs]); if fires.size()>16: fires.pop_front()
func brass(p:Vector3,side:Vector3)->void: _deb(p,side*randf_range(1.6,2.8)+Vector3(0,randf_range(1,2.2),0),Basis(Vector3.UP,randf()*6).scaled(Vector3(.09,.035,.035)),Color(.80,.58,.20,1))
func light(p:Vector3,e:float,t:float)->void: var l=lights[li]; li=(li+1)%3; l[0].position=p; l[1]=e; l[2]=t; l.resize(4); l[3]=t
func tracer(a:Vector3,b:Vector3,c:Color,big:=false,hit:=0,sp:=230.0)->Tr:
	if on and rec: out.append(["tr",a,b,c,big,hit,sp])
	var t:=Tr.new(); t.p=a; t.d=(b-a).normalized(); t.left=a.distance_to(b); t.sp=sp; t.len=3.2 if big else 2.2; t.c=c; t.w=.11 if big else .06; t.hit=hit; trs.append(t); return t
func impact(p:Vector3,k:int)->void: # 1 tuyet/dat 2 tuong 3 thep
	if k==1: spikes(p,6,4.8,.05,Color(.93,.94,.97)); spikes(p,2,3.2,.05,Color(.35,.28,.22)); puff(p+Vector3(0,.35,0),.95,Color(.96,.96,1,.75),.75,Vector3(0,1.5,0),.25)
	else:
		debris(p,Vector3.ZERO,3,Color(.6,.57,.52),.08,2.4); puff(p,1.0,Color(.74,.69,.62,.8),.9,Vector3(0,.5,0),.3); spark(p,3 if k==2 else 7,5)
		if randf()<(.12 if k==2 else .35): tracer(p,p+Vector3(randf_range(-1,1),randf_range(.25,.9),randf_range(-1,1)).normalized()*randf_range(8,20),Color(2.2,1.3,.5),false,0,110); sound("crack",p,-15,.25)
	if randf()<.3: sound("hit%d"%(randi()%3),p,-13)
func ball(p:Vector3,s:float,life:float,delay:float,rot:float)->void:
	var f:=Puff.new(); f.p=p; f.s0=s*1.15; f.s1=s*1.75; f.life=life; f.c=Color.WHITE; f.fire=true; f.r=rot; f.fade=false; f.f0=0; f.f1=60; f.t=-delay; f.v=Vector3(-.25,.5,.15); puffs.append(f)
func explosion(p:Vector3,s:float,snow:=true)->void: # s ~ be rong tinh bang met
	ball(p+Vector3(0,.36*s,0),s,2.6+s*.24,0,randf_range(-.25,.25))
	if s>4.5: # cau lua phu, no lech nhip
		for i in (2 if s<9 else 4): var a:=randf()*TAU; ball(p+Vector3(cos(a)*s*.20,s*randf_range(.16,.42),sin(a)*s*.20),s*randf_range(.42,.68),2.0+s*.2,.03+i*.045,randf_range(-1.3,1.3))
	flash(p+Vector3(0,s*.14,0),s*1.5,Color(3.0,2.5,1.6),.10); flash(p+Vector3(0,s*.12,0),s*2.8,Color(1.5,.62,.16,.55),.20); flash(Vector3(p.x,.08,p.z),s*4.2,Color(1.1,.45,.10),.5,2); light(p+Vector3(0,s*.25,0),7+s*.5,.55)
	spikes(p+Vector3(0,.1,0),int(20+s*4),7+s*1.05,.035+s*.013,Color(.24,.18,.14)); spark(p+Vector3(0,.4,0),int(8+s*2.6),6+s*1.1)
	if snow: spikes(p+Vector3(0,.1,0),int(12+s*2),5+s*.8,.03+s*.010,Color(.92,.92,.96))
	debris(p+Vector3(0,.2,0),Vector3(0,s*.35,0),int(12+s*3),Color(.27,.21,.17),.10+s*.013,2.5+s*.42)
	for i in int(s*.55): var a:=randf()*TAU; var e:=randf_range(.45,1.2); chunk(p+Vector3(0,.4,0),Vector3(cos(a)*cos(e),sin(e),sin(a)*cos(e))*(5+s*.72)*randf_range(.7,1.15),.32+s*.05,i%2==0)
	var nr:=int(7+s*.8) # vanh tuyet bi song no hat ra
	for i in nr:
		var a:=TAU*i/nr+randf()*.3; var d:=Vector3(cos(a),0,sin(a)); var q:=puff(p+d*s*.22+Vector3(0,.35,0),s*.30,Color(.95,.95,.98,.72) if (i%3 and p.y<2) else Color(.58,.52,.47,.7),1.5+randf()*.9+s*.05,d*s*randf_range(.75,1.1)+Vector3(0,.35,0),.4); q.f0=6
	for i in int(2+s*.4): puff(p+Vector3(randf_range(-.12,.12)*s,s*(.12+i*.075),randf_range(-.12,.12)*s),s*(.36+i*.045),Color(.235,.21,.195,.88),3.5+i*.9+s*.2,Vector3(-.5,1.25+i*.14,.35),.55)
	shake=minf(1.5,shake+s*.04*clampf(1.4-Vector2(p.x-rig.focus.x,p.z-rig.focus.z).length()/60,0,1))
func _process(d:float)->void:
	now+=d; dm.set_shader_parameter("now",now); shake=move_toward(shake,0,d*2.2); sm.set_shader_parameter("now",now); sm.set_shader_parameter("focus",rig.focus); sm.set_shader_parameter("span",maxf(24,rig.size*1.9)); sm.set_shader_parameter("px",rig.size/720*3.0)
	var k:=0
	while k<sq.size():
		if sq[k][0]<=now: _play(sq[k][1],sq[k][2],sq[k][3]); sq[k]=sq[-1]; sq.pop_back()
		else: k+=1
	fires=fires.filter(func(f): return f.size()<5 or f[4]>now)
	for f in fires:
		if randf()<d*9: flame(f[0]+Vector3(randf_range(-.6,.6),randf_range(0,.5),randf_range(-.6,.6)),f[3]*randf_range(.35,.75),randf_range(.45,.9))
		if randf()<d*3: spark(f[0]+Vector3(0,.6,0),1,2.2,Vector3(0,1.1,0))
		if now>f[1]: f[1]=now+f[2]*randf_range(.7,1.3); puff(f[0]+Vector3(randf_range(-.6,.6),.3,randf_range(-.6,.6)),f[3],Color(.13,.12,.118,.85),6,Vector3(-.8,2.3,.4),.25); 
		if randf()<d*12: flash(Vector3(f[0].x,maxf(.08,f[0].y-1.2),f[0].z),f[3]*randf_range(2.2,3),Color(.15,.065,.015),.16,2)
	var fw:Vector3=rig.fwd(); var nf:=0; var ns:=0; k=0
	while k<puffs.size():
		var x:=puffs[k]; x.t+=d
		if x.t>=x.life: puffs[k]=puffs[-1]; puffs.pop_back(); continue
		x.p+=x.v*d; x.v*=1-d*.9; x.dep=x.p.dot(fw); k+=1
	if Engine.get_frames_drawn()%3==0: puffs.sort_custom(func(a,b): return a.dep>b.dep)
	for x in puffs:
		if x.t<0: continue
		var u:=x.t/x.life; var s:=lerpf(x.s0,x.s1,1-pow(1-u,2.2)); var al:=(minf(1,u*9)*(1-u*u)) if x.fade else 1.0; var cu:=Color(lerpf(x.f0,x.f1,u) if not x.fire else (pow(u,.92)*60 if not x.fade else lerpf(x.f0,x.f1,u)),al,x.b,x.r)
		if x.fire:
			if nf<150: mf.set_instance_transform(nf,Transform3D(Basis().scaled(Vector3.ONE*s),x.p)); mf.set_instance_color(nf,x.c); mf.set_instance_custom_data(nf,cu); nf+=1
		elif ns<440: ms.set_instance_transform(ns,Transform3D(Basis().scaled(Vector3.ONE*s),x.p)); ms.set_instance_color(ns,x.c); ms.set_instance_custom_data(ns,cu); ns+=1
	mf.visible_instance_count=nf; ms.visible_instance_count=ns
	var g:=0; k=0
	while k<trs.size():
		var t:=trs[k]; var st:=t.sp*d
		if st>=t.left:
			if t.hit>0: impact(t.p+t.d*t.left,t.hit)
			trs[k]=trs[-1]; trs.pop_back(); continue
		t.p+=t.d*st; t.left-=st
		if t.trail>0:
			t.tl+=st; var tn:=0
			while t.tl>t.trail and tn<14: t.tl-=t.trail; tn+=1; puff(t.p-t.d*t.tl,randf_range(.55,.95),Color(.88,.88,.9,.62),randf_range(1.0,1.9),Vector3(randf_range(-.3,.3),.35,randf_range(-.3,.3)),.3)
			glows.append([t.p,1.1,Color(2.4,1.2,.35),.02,.02,1])
		if g<700: mg.set_instance_transform(g,Transform3D(Basis(t.d*t.len,Vector3(0,maxf(t.w,rig.size*.0022),0),Vector3(0,0,1)),t.p)); mg.set_instance_color(g,t.c); mg.set_instance_custom_data(g,Color(0,0,0,0)); g+=1
		k+=1
	k=0
	while k<glows.size():
		var q=glows[k]; q[3]-=d
		if q[3]<=0: glows[k]=glows[-1]; glows.pop_back(); continue
		if g<700:
			var w:float=q[3]/q[4]; var cc:Color=q[2]; cc.a*=w; var bs:=Basis().scaled(Vector3.ONE*q[1])
			if q[5]==3: bs=Basis(q[6]*q[1],Vector3(0,q[1]*.62,0),Vector3(0,0,1)); cc.a=1
			mg.set_instance_transform(g,Transform3D(bs,q[0])); mg.set_instance_color(g,cc); mg.set_instance_custom_data(g,Color(q[5],q[7] if q.size()>7 else 0.0,0,0)); g+=1
		k+=1
	k=0
	while k<sparks.size():
		var q=sparks[k]; q[2]-=d
		if q[2]<=0: sparks[k]=sparks[-1]; sparks.pop_back(); continue
		q[1].y-=9.8*d; q[0]+=q[1]*d
		if q[0].y<.04: q[0].y=.04; q[1]=Vector3(q[1].x*.5,absf(q[1].y)*.35,q[1].z*.5)
		if g<700: var w:float=q[2]/q[3]; mg.set_instance_transform(g,Transform3D(Basis(q[1]*.045+Vector3(.01,.01,0),Vector3(0,maxf(.05,rig.size*.0018),0),Vector3(0,0,1)),q[0])); mg.set_instance_color(g,Color(2.8,.6+1.5*w,.12+.6*w*w,w)); mg.set_instance_custom_data(g,Color(0,0,0,0)); g+=1
		k+=1
	k=0
	while k<chunks.size(): # manh vang keo duoi khoi
		var q=chunks[k]; q[1].y-=9.8*d; var st2:Vector3=q[1]*d; q[0]+=st2; q[4]+=st2.length()
		if q[0].y<.1: puff(q[0]+Vector3(0,.3,0),q[2]*3,Color(.94,.94,.97,.7),1,Vector3(0,.6,0)); chunks[k]=chunks[-1]; chunks.pop_back(); continue
		if q[4]>q[2]*.8:
			q[4]=0.0; puff(q[0],q[2]*randf_range(1.5,2.2),Color(.25,.22,.20,.75),randf_range(.8,1.5),q[1]*.08,.45)
			if q[3]: flash(q[0],q[2]*2.0,Color(2.4,.9,.2),.09)
		k+=1
	mg.visible_instance_count=g
	for l in lights: if l[2]>0: l[2]-=d; l[0].light_energy=maxf(0,l[1]*l[2]/l[3])
