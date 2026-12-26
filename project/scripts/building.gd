class_name Building
# Nha lap ghep: moi o tuong co mau rieng, thung duoc, mat do thi sap
const BAY:=3.0; const T:=.3
var town; var x0:float; var z0:float; var nx:int; var nz:int; var fl:int; var H:=2.8
var lay:=0; var tint:=Color.WHITE; var gable:=false; var rooftint:=Color.WHITE
var pan:={}; var nodes:Array[MeshInstance3D]=[]; var body:RID; var smap:Array=[]; var shapes:Array[RID]=[]
var collapsed:=false; var uofs:Vector2; var stairs:Vector3; var maxhp:=100.0; var reveal:=99; var id:=0; var dirty:={}
func key(f:int,s:int,i:int)->int: return f*1000+s*100+i
func cnt(s:int)->int: return nz if s<2 else nx
func rect()->Rect2: return Rect2(x0,z0,nx*BAY,nz*BAY)
func center()->Vector3: return Vector3(x0+nx*BAY*.5,0,z0+nz*BAY*.5)
func height()->float: return fl*H
func pt(s:int,u:float,y:float,d:float)->Vector3: # u doc tuong, d sau vao trong
	match s:
		0: return Vector3(x0+nx*BAY-d,y,z0+u)
		1: return Vector3(x0+d,y,z0+u)
		2: return Vector3(x0+u,y,z0+nz*BAY-d)
		_: return Vector3(x0+u,y,z0+d)
func out(s:int)->Vector3: return [Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD][s]
func setup(t,ax:float,az:float,bx:int,bz:int,floors:int,r:RandomNumberGenerator)->void:
	town=t; x0=ax; z0=az; nx=bx; nz=bz; fl=floors; uofs=Vector2(r.randi()%2*.5,r.randi()%2*.5); maxhp=60.0 if gable else 100.0
	for f in fl:
		for s in 4:
			for i in cnt(s):
				var ty:=1
				if gable: ty=2 if f==0 and ((s==2 and i==nx/2) or (s==3 and i==0)) else (1 if r.randf()<.75 else 0)
				elif s<2: ty=1 if i==cnt(s)/2 and nz>2 else 0
				elif f==0 and i%4==2: ty=2
				elif f>0 and i%4==(1 if s==2 else 3): ty=3
				pan[key(f,s,i)]=[ty,maxhp,r.randi()%100]
	stairs=pt(2,2.5*BAY if not gable else (nx/2+.5)*BAY,0,1.6)
	body=PhysicsServer3D.body_create(); PhysicsServer3D.body_set_mode(body,PhysicsServer3D.BODY_MODE_STATIC); PhysicsServer3D.body_set_space(body,town.get_world_3d().space); PhysicsServer3D.body_set_collision_layer(body,1)
	town.bodies[body]=self
	for f in fl+1: var m:=MeshInstance3D.new(); nodes.append(m); town.add_child(m); build(f)
	phys(); nav()
func parts(ty:int)->Array:
	match ty:
		0: return [[0.,3.,0.,H]]
		1,3: return [[0.,3.,0.,.9],[0.,3.,2.2,H],[0.,.75,.9,2.2],[2.25,3.,.9,2.2]]
		2: return [[0.,1.2,0.,H],[2.4,3.,0.,H],[1.2,2.4,2.15,H]]
	return [[0.,.45,0.,H],[2.6,3.,0.,H],[.45,1.05,2.15,H],[1.05,1.9,2.5,H],[1.9,2.6,2.0,H],[.45,.6,0.,1.3],[2.4,2.6,0.,.8]]
func inside(f:int)->Color: return [Color(.75,.82,.80),Color(.90,.84,.70),Color(.72,.78,.88),Color(.86,.76,.72),Color(.8,.86,.74)][(f+id)%5]*Color(1,1,1,0)
func build(f:int)->void:
	var b:=MB.new(); var wx:=nx*BAY; var wz:=nz*BAY; var c:=center()
	if f==fl: _roof(b); nodes[f].mesh=b.mesh(); return
	b.box(Vector3(c.x,f*H-.1,c.z),Vector3(wx-.1,.2,wz-.1),Color(1,1,1,0),4,(4 if f==0 else 12))
	for s in 4:
		var oi:int=[0,1,4,5][s]; var ii:int=[1,0,5,4][s]
		for i in cnt(s):
			var p:Array=pan[key(f,s,i)]; var ty:int=p[0]; var burnt:=ty==9; var tc:=tint if not burnt else tint.darkened(.45); tc=tc.darkened(clampf(1.0-p[1]/maxhp,0,1)*.35) if not burnt else tc; tc.a=0
			for q in parts(ty):
				var a:=pt(s,i*BAY+q[0],f*H+q[2],0); var e:=pt(s,i*BAY+q[1],f*H+q[3],T); var o:=(a+e)*.5; var h:=((e-a)*.5).abs()
				b.face(o,h,oi,tc,lay,Basis.IDENTITY,uofs); b.face(o,h,ii,inside(f),3)
				b.face(o,h,2,Color(.09,.08,.08,0) if q[3]>=H-.01 else Color(.75,.74,.72,1),7)
				if ty!=0:
					b.face(o,h,3,Color(.5,.5,.5,0),7)
					for k in ([4,5] if s<2 else [0,1]): b.face(o,h,k,Color(.62,.60,.57,0) if not burnt else Color(.3,.27,.25,0),7)
			if ty==1 or ty==3:
				var fr:=Color(.82,.82,.80,0) if (int(p[2])%4) else Color(.45,.36,.28,0); var u:=i*BAY; var hh:=Vector3(.05,1.3,.05)
				if p[1]>maxhp*.8:
					b.box(pt(s,u+1.5,f*H+1.55,.2),(Vector3(.02,1.3,1.5) if s<2 else Vector3(1.5,1.3,.02)),Color(.13,.17,.23,0) if int(p[2])%7 else Color(.75,.62,.36,0),7,1<<oi)
					for k in [.78,1.25 if int(p[2])%2 else 1.75,2.22]: b.box(pt(s,u+k,f*H+1.55,.14),hh+Vector3.ONE*.03,fr,7,51)
					for k in [.93,2.17]: b.box(pt(s,u+1.5,f*H+k,.14),(Vector3(.08,.07,1.5) if s<2 else Vector3(1.5,.07,.08)),fr,7)
				b.box(pt(s,u+1.5,f*H+.86,-.07),(Vector3(.2,.06,1.7) if s<2 else Vector3(1.7,.06,.2)),Color(.7,.7,.68,1),7)
				if gable:
					for k in [.5,2.5]: b.box(pt(s,u+k,f*H+1.55,-.03),(Vector3(.06,1.3,.42) if s<2 else Vector3(.42,1.3,.06)),rooftint*Color(1,1,1,0),1)
				if ty==3:
					var bw:=Vector3(1.0,.12,2.4) if s<2 else Vector3(2.4,.12,1.0); b.box(pt(s,u+1.5,f*H,-.5),bw,Color(.7,.7,.68,1),7)
					var bc:Color=[Color(.40,.24,.19,0),Color(.36,.42,.46,0),Color(.55,.50,.42,0)][int(p[2])%3]; b.box(pt(s,u+1.5,f*H+.5,-.98),(Vector3(.05,.85,2.4) if s<2 else Vector3(2.4,.85,.05)),bc,1)
					for k in [.32,2.68]: b.box(pt(s,u+k,f*H+.5,-.5),(Vector3(1.0,.85,.05) if s<2 else Vector3(.05,.85,1.0)),bc,1)
			if ty==2:
				b.box(pt(s,i*BAY+1.8,f*H+2.45,-.7),(Vector3(1.4,.12,2.2) if s<2 else Vector3(2.2,.12,1.4)),Color(.68,.68,.66,1),7); b.box(pt(s,i*BAY+1.8,.06,-.6),(Vector3(1.2,.12,1.8) if s<2 else Vector3(1.8,.12,1.2)),Color(.6,.6,.6,1),7)
	# vach ngan co cua
	for i in range(2,nx,2):
		for g in ([[.3,wz*.5-.9],[wz*.5+.3,wz-.3]] if not gable else [[.3,wz*.5]]): 
			b.box(Vector3(x0+i*BAY,f*H+H*.5,z0+(g[0]+g[1])*.5),Vector3(.14,H,g[1]-g[0]),inside(f),3,51); b.box(Vector3(x0+i*BAY,f*H+H-.005,z0+(g[0]+g[1])*.5),Vector3(.14,.01,g[1]-g[0]),Color(.09,.08,.08,0),7,4)
	var r:=RandomNumberGenerator.new(); r.seed=id*77+f
	for i in range(0,nx,2):
		if r.randf()<.8: b.box(Vector3(x0+i*BAY+1.3,f*H+.25,z0+wz*.5-1.3),Vector3(1.9,.5,.9),[Color(.35,.18,.16,0),Color(.2,.3,.42,0),Color(.3,.36,.22,0)][r.randi()%3],7)
		if r.randf()<.6: b.box(Vector3(x0+i*BAY+3.6,f*H+.8,z0+wz-.75),Vector3(1.0,1.6,.45),Color(.42,.28,.18,0),1)
	if fl>1:
		for k in 7: b.box(Vector3(stairs.x+1.5+k*.28,f*H+.2+k*.38,stairs.z),Vector3(.3,.12,1.1),Color(.6,.6,.58,0),7)
	nodes[f].mesh=b.mesh()
func _roof(b:MB)->void:
	var wx:=nx*BAY; var wz:=nz*BAY; var c:=center(); var y:=fl*H
	if not gable:
		b.box(Vector3(c.x,y+.1,c.z),Vector3(wx,.25,wz),Color(.42,.42,.42,1),7,55)
		for s in 4: var L:=cnt(s)*BAY; b.box(pt(s,L*.5,y+.5,.12),(Vector3(.24,.65,L) if s<2 else Vector3(L,.65,.24)),tint*Color(.85,.85,.85,1),7)
		for i in range(2,nx,4): b.box(Vector3(x0+(i+.5)*BAY,y+1.2,c.z+1.2),Vector3(3.2,2.2,3.0),tint*Color(.92,.92,.92,1),7); b.box(Vector3(x0+(i+.5)*BAY-.6,y+1.0,c.z+2.72),Vector3(.9,1.7,.05),Color(.25,.2,.17,0),7)
		for i in range(0,nx,2): b.box(Vector3(x0+(i+.7)*BAY,y+.55,c.z-2.2),Vector3(.7,.8,.7),Color(.72,.70,.66,1),7); b.box(Vector3(x0+(i+.7)*BAY,y+1.0,c.z-2.2),Vector3(.95,.08,.95),Color(.6,.6,.6,1),7)
		return
	var ov:=.45; var hz:=wz*.5+ov; var rh:=hz*.66; var x1:=x0-ov; var x2:=x0+wx+ov; var rc:=Color(rooftint.r,rooftint.g,rooftint.b,1); var a:=Vector3(x1,y-.1,c.z-hz); var e:=Vector3(x2,y-.1,c.z-hz); var p:=Vector3(x1,y+rh,c.z); var q:=Vector3(x2,y+rh,c.z); var g:=Vector3(x1,y-.1,c.z+hz); var h:=Vector3(x2,y-.1,c.z+hz); var th:=Vector3(0,-.16,0)
	b.quad(a,e,q,p,Vector3(0,hz,-rh).normalized(),rc,2); b.quad(g,h,q,p,Vector3(0,hz,rh).normalized(),rc,2)
	b.quad(a+th,e+th,q+th,p+th,Vector3(0,-hz,rh).normalized(),Color(.3,.22,.16,0),1); b.quad(g+th,h+th,q+th,p+th,Vector3(0,-hz,-rh).normalized(),Color(.3,.22,.16,0),1)
	b.quad(g,h,h+th,g+th,Vector3.BACK,Color(.8,.8,.78,0),7); b.quad(a,e,e+th,a+th,Vector3.FORWARD,Color(.8,.8,.78,0),7)
	for s in [-1,1]:
		var xx:=x0 if s<0 else x0+wx; var A:=Vector3(xx,y,z0); var B:=Vector3(xx,y,z0+wz); var C:=Vector3(xx,y+rh-.5,c.z); b.quad(A,B,C,C,Vector3(s,0,0),rooftint.lerp(Color.WHITE,.25)*Color(1,1,1,0),1); b.quad(p if s<0 else q,g if s<0 else h,(g if s<0 else h)+th,(p if s<0 else q)+th,Vector3(s,0,0),Color(.85,.85,.82,0),7); b.quad(p if s<0 else q,a if s<0 else e,(a if s<0 else e)+th,(p if s<0 else q)+th,Vector3(s,0,0),Color(.85,.85,.82,0),7)
	b.box(Vector3(x0+wx*.3,y+rh*.9,c.z-.7),Vector3(.7,1.7,.7),Color(1,1,1,1),5)
func _shape(sz:Vector3,at:Vector3,info)->void:
	var sh:RID=town.box_shape(sz); PhysicsServer3D.body_add_shape(body,sh,Transform3D(Basis.IDENTITY,at)); smap.append(info)
func phys()->void:
	PhysicsServer3D.body_clear_shapes(body); smap.clear()
	if collapsed: return
	for f in fl:
		for s in 4:
			for i in cnt(s):
				for q in parts(pan[key(f,s,i)][0]):
					var a:=pt(s,i*BAY+q[0],f*H+q[2],0); var e:=pt(s,i*BAY+q[1],f*H+q[3],T); _shape((e-a).abs(),(a+e)*.5,[f,s,i])
		if f>0: _shape(Vector3(nx*BAY,.2,nz*BAY),center()+Vector3(0,f*H-.1,0),null)
	_shape(Vector3(nx*BAY,.3,nz*BAY),center()+Vector3(0,fl*H+(.1 if not gable else 1.0),0),[-1,0,0])
func nav()->void:
	for s in 4:
		for i in cnt(s):
			var ty:int=pan[key(0,s,i)][0]
			for k in 5:
				var p:=pt(s,i*BAY+k*.6+.3,0,.3); var open:=(ty==2 and (k==2 or k==3)) or (ty==9 and k>0 and k<4)
				town.set_h(p,0.0 if open else (.9 if (ty==1 or ty==3) and k>0 and k<4 else 3.0))
	for i in range(2,nx,2):
		var wz:=nz*BAY; var z:=.3
		while z<wz:
			if z<wz*.5-(.9 if not gable else 0.0) or (not gable and z>wz*.5+.3): town.set_h(Vector3(x0+i*BAY-.3,0,z0+z),3.0)
			z+=.6
func hit(f:int,s:int,i:int,dmg:float)->void:
	if collapsed or f<0: return
	var p:Array=pan[key(f,s,i)]
	if p[0]==9: return
	var was:float=p[1]; p[1]-=dmg
	if p[1]<=0:
		p[0]=9; var w:=pt(s,(i+.5)*BAY,f*H+1.4,.1); town.fx.debris(w,out(s)*3.5,22,Color(.62,.58,.52)*tint,.28); town.fx.puff(w+out(s),3.4,Color(.62,.57,.52,.85),2.6,out(s)*1.2)
		if dmg>30 and randf()<.30: town.fx.burn(w-out(s)*1.2+Vector3(0,-.9,0),2.6,randf_range(16,34))
		if f==0: town.ground.crater(w+out(s)*1.4,1.7,.55); nav(); town.nav_dirty=true
		dirty[f]=true; dirty[-1]=true
		var bad:=0; var tot:=0
		for ss in 4:
			for j in cnt(ss): tot+=1; bad+=int(pan[key(f,ss,j)][0]==9)
		if float(bad)/tot>(.36 if gable else .30): town.collapse(self)
	elif was>maxhp*.8 and p[1]<=maxhp*.8 or dmg>30: dirty[f]=true
func blast(at:Vector3,r:float,dmg:float)->void:
	if collapsed or not rect().grow(r).has_point(Vector2(at.x,at.z)): return
	for f in range(maxi(0,int((at.y-r)/H)),mini(fl-1,int((at.y+r)/H))+1):
		for s in 4:
			for i in cnt(s):
				if collapsed: return
				var d:=pt(s,(i+.5)*BAY,(f+.5)*H,0).distance_to(at)
				if d<r+1.2: hit(f,s,i,dmg*clampf(1.25-d/(r+1.2),0.1,1))
func flush()->void:
	if dirty.is_empty() or collapsed: return
	for k in dirty:
		if k==-1: phys()
		else: build(k)
	dirty.clear()
func show_floor(k:int)->void: # an cac tang tren k (giu bong)
	if k==reveal or collapsed: return
	reveal=k
	for f in fl+1: nodes[f].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if f<=k else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
