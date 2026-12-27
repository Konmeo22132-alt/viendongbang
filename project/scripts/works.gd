class_name Works extends Node3D
# Cong su va can cu. Hao la truong khoang cach tren luoi 0.3 m: mat na khoet mat dat + luoi tam giac thanh hao
const G:=.3; const M:=640; const TC:=40; const DEEP:=1.2; const HW:=.78
# n ten, c gia, w cong (nguoi-giay), hp, l dai mot doan, s chan de, g nhom (cs cong su, cc can cu), d mo ta
const K:={
	trench={n="Chiến hào",c=4,w=9.0,hp=300.0,l=2.4,s=Vector2(1.6,2.4),g="cs",d="Kéo để vẽ. Lính trong hào rất khó trúng"},
	bags={n="Bao cát",c=8,w=10.0,hp=160.0,l=3.6,s=Vector2(3.6,.6),g="cs",d="Kéo để vẽ. Che thấp, chặn đạn"},
	wire={n="Dây thép gai",c=5,w=7.0,hp=60.0,l=3.6,s=Vector2(3.6,1.2),g="cs",d="Kéo để vẽ. Bộ binh qua rất chậm"},
	teeth={n="Răng rồng",c=10,w=14.0,hp=900.0,l=3.6,s=Vector2(3.6,1.2),g="cs",d="Kéo để vẽ. Chặn xe"},
	mine={n="Mìn chống tăng",c=9,w=8.0,hp=20.0,l=3.6,s=Vector2(3.6,1.0),g="cs",d="Kéo để vẽ. Địch không thấy"},
	nest={n="Ụ súng máy",c=60,w=50.0,hp=9999.0,l=0.0,s=Vector2(4.4,4.4),g="cs",d="Cần lính đứng gần để bắn"},
	bunker={n="Lô cốt",c=120,w=120.0,hp=9999.0,l=0.0,s=Vector2(4.8,4.6),g="cs",d="Súng máy trong bê tông, rất bền"},
	rally={n="Hầm tiền phương",c=110,w=80.0,hp=700.0,l=0.0,s=Vector2(6.4,6.4),g="cc",d="Bộ binh tới tại đây, bổ sung quân"},
	depot={n="Kho tiếp tế",c=130,w=90.0,hp=520.0,l=0.0,s=Vector2(7.4,5.8),g="cc",d="Thêm đoàn xe chở điểm, cấp đạn"},
	medic={n="Trạm quân y",c=90,w=65.0,hp=360.0,l=0.0,s=Vector2(6.8,7.0),g="cc",d="Chữa thương quanh trạm"},
	repair={n="Xưởng sửa xe",c=130,w=90.0,hp=520.0,l=0.0,s=Vector2(6.8,8.0),g="cc",d="Sửa và nạp đạn cho xe"},
	wall={n="Tường thành",c=0,w=1.0,hp=520.0,l=3.0,s=Vector2(3.0,1.1),g="",d=""},
	hq={n="Sở chỉ huy",c=0,w=1.0,hp=3000.0,l=0.0,s=Vector2(9.6,8.0),g="",d=""}}
var sim; var town:Town; var fx:FX; var ground:Ground; var items:Array[Dictionary]=[]; var fd:={}; var tm:={}; var segs:=[]; var mask:Image; var mtex:ImageTexture; var md:=false; var rt:={}; var tk:=0.0; var ghost:StandardMaterial3D; var nid:=1; var bad:StandardMaterial3D
func _ready()->void:
	mask=Image.create(M,M,false,Image.FORMAT_L8); mask.fill(Color.BLACK); mtex=ImageTexture.create_from_image(mask); ground.mat.set_shader_parameter("tr",mtex)
	ghost=StandardMaterial3D.new(); ghost.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; ghost.albedo_color=Color(.30,.55,1,.34); ghost.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; bad=ghost.duplicate(); bad.albedo_color=Color(1,.35,.25,.34)
# ---------- dat cong trinh
func pieces(k:String,a:Vector3,b:Vector3)->Array: # [[p,yaw]]
	var d:Vector3=(b-a)*Vector3(1,0,1); var L:=d.length(); var c:Dictionary=K[k]; a.y=0
	if c.l<=0: return [[a,atan2(d.x,d.z) if L>1.5 else Biome.face(Biome.near(a))]]
	var n:=clampi(int(round(L/c.l)),1,24); var yw:float=(atan2(d.x,d.z) if L>.5 else PI/2); var u:=Vector3(sin(yw),0,cos(yw)); var o:=[]
	for i in n: o.append([a+u*c.l*(i+.5),yw if k=="trench" else yw-PI/2])
	return o
func ok(team:int,k:String,p:Vector3,yaw:float)->bool:
	var s:Vector2=K[k].s; var b:=Basis(Vector3.UP,yaw)
	if absf(p.x)>93 or absf(p.z)>93 or town.onice(p) and k in ["trench","nest","bunker","rally","depot","medic","repair"]: return false
	var x:=-s.x*.5
	while x<=s.x*.5+.01:
		var z:=-s.y*.5
		while z<=s.y*.5+.01:
			var q:=p+b*Vector3(x,0,z); var c:=town.cell(q)
			if town.gh(c.x,c.y)>0 or town.fl2[c.y*Town.N+c.x]&3 or town.bld_at(q): 
				if not (k=="trench" and town.gh(c.x,c.y)<=0 and town.bld_at(q)==null): return false
			z+=.6
		x+=.6
	for i in items: if i.p.distance_squared_to(p)<4 and i.k==k: return false
	if K[k].l<=0: for i in items: if K[i.k].l<=0 and i.p.distance_to(p)<maxf(s.x,s.y)*.5+maxf(K[i.k].s.x,K[i.k].s.y)*.5: return false
	var r:=9.0 if K[k].g=="cs" else 26.0
	for u in sim.units: if u.team!=team and u.st==Unit.ALIVE and u.pos.distance_squared_to(p)<r*r and (u.seen>0 or r<10): return false
	return true
func place(team:int,k:String,a:Vector3,b:Vector3)->Array:
	var o:=[]
	for q in pieces(k,a,b):
		if sim.pts[team]<K[k].c or not ok(team&1,k,q[0],q[1]): continue # team o day la ghe
		sim.pts[team]-=K[k].c; o.append(add(team,k,q[0],q[1]))
	return o
func add(seat:int,k:String,p:Vector3,yaw:float,done:=false,id:=-1)->Dictionary:
	var team:=seat&1; var i:={wk=true,k=k,p=p,yaw=yaw,team=team,seat=seat,prog=0.0,hp=K[k].hp,mhp=K[k].hp,done=false,node=null,body=RID(),id=id if id>0 else nid,v=null,t=8.0,gone=false}; nid=maxi(nid,i.id)+1; items.append(i)
	if done: i.prog=1.0; finish(i)
	else: var n:=MeshInstance3D.new(); n.mesh=preview(k); n.material_override=ghost; n.cast_shadow=0; n.position=p; n.rotation.y=yaw; add_child(n); i.node=n; n.visible=team==sim.me
	return i
func preview(k:String)->Mesh:
	if K[k].l<=0: return MB.msh("nest" if k=="nest" else k)
	var key:="pv_"+k
	if not MB.cache.has(key): var b:=MB.new(); var s:Vector2=K[k].s; b.box(Vector3(0,.12,0),Vector3(s.x,.2,s.y),Color.WHITE,7); MB.cache[key]=b.mesh()
	return MB.cache[key]
func work(i:Dictionary,a:float)->void:
	if i.done or i.gone: return
	i.prog+=a/K[i.k].w; if i.prog>=1: finish(i)
func by_id(id:int):
	for i in items:
		if i.id==id: return i
	return null
func finish(i:Dictionary)->void:
	i.done=true; i.prog=1.0; if i.node: i.node.queue_free(); i.node=null
	sim.net_ev(["wd",i.id]); var s:Vector2=K[i.k].s; var b:=Basis(Vector3.UP,i.yaw); var cc:=Vector3(0,0,0)
	if i.k=="trench": segs.append(i); _seg(i); for q in 2: ground.scorch(i.p+Vector3(randf()-.5,0,randf()-.5)*1.4,1.9); return
	if K[i.k].l<=0: clear(i.p,maxf(s.x,s.y)*.5)
	var n:=MeshInstance3D.new(); n.position=i.p; n.rotation.y=i.yaw; i.node=n; var m:Mesh; var h:=1.0
	match i.k:
		"bags": m=_bags(); h=.85; i.body=town.solid(i.p+Vector3(0,.42,0),Vector3(3.6,.85,.45),i.yaw,i); town.block(i.p,3.2,.0,i.yaw,.85)
		"wire":
			m=_wire(); n.cast_shadow=0; for x in range(-3,4): for z in [-.4,.2]: _flag(i.p+b*Vector3(x*.55,0,z),2,true)
		"teeth":
			m=_teeth(); i.body=town.solid(i.p+Vector3(0,.5,0),Vector3(3.3,1,.8),i.yaw,i); for x in [-1.2,0.0,1.2]: town.block(i.p+b*Vector3(x,0,0),.5,.5,i.yaw,1.2)
		"wall": m=_wall(i.id%3); h=3.0; i.body=town.solid(i.p+Vector3(0,1.6,0),Vector3(3.02,3.2,.9),i.yaw,i); town.block(i.p,3.0,.4,i.yaw,3.0)
		"mine": m=_mine(); n.visible=i.team==sim.me
		"nest","bunker":
			m=MB.msh(i.k); if i.k=="bunker": i.body=town.solid(i.p+Vector3(0,1,0),Vector3(4.6,2,4.2),i.yaw,i); town.block(i.p,4.4,4.0,i.yaw,3.0)
			else:
				for a in range(-150,151,20): town.set_h(i.p+b*Vector3(sin(deg_to_rad(a)),0,cos(deg_to_rad(a)))*2.05,.9)
			if not sim.puppet: i.v=sim.spawn(i.seat,"hmg",i.p+Vector3(0,.55 if i.k=="bunker" else 0.0,0)); i.v.yaw=i.yaw; i.v.tyaw=i.yaw; i.v.nest=i; i.v.mhp=950.0 if i.k=="bunker" else 240.0; i.v.hp=i.v.mhp
		_: m=MB.msh(i.k); i.body=town.solid(i.p+Vector3(0,1.4,0),Vector3(s.x-.8,2.8,s.y-1.0) if i.k!="repair" else Vector3(.3,.3,.3),i.yaw,i); if i.k!="repair": town.block(i.p,s.x-1.0,s.y-1.2,i.yaw,3.0)
	n.mesh=m; if K[i.k].l<=0: n.material_override=MB.variant({team_col=Sim.CS[i.seat],snow_amt=.55}); if sim.time>.5: sim.say("%s đã xong"%K[i.k].n,i.p,Color(.7,.9,.7),10+i.seat)
	add_child(n); town.nav_dirty=true
func clear(p:Vector3,r:float)->void:
	for q in town.props: if q.hp>0 and q.k!="car" and q.p.distance_to(p)<r+1.0: q.hp=0; q.n.queue_free(); PhysicsServer3D.free_rid(q.b); town.bodies.erase(q.b); town.block(q.p,2.7 if q.k=="fence" else 2.4,0.0 if q.k=="fence" else 2.0,q.yaw,0.0)
	for i in town.trees.size(): var t=town.trees[i]; if t.fall==0 and t.p.distance_to(p)<r+1.4: town.fell(i,(t.p-p)*Vector3(1,0,1))
# ---------- hu hai
func hurt(i:Dictionary,d:float)->void:
	if i.gone or not i.done or sim.puppet: return
	if i.v: return
	i.hp-=d; if i.hp<=0: destroy(i)
func destroy(i:Dictionary)->void:
	if i.gone: return
	i.gone=true; items.erase(i); sim.net_ev(["wx",i.id]); var s:Vector2=K[i.k].s
	if i.node: i.node.queue_free()
	if i.body.is_valid(): PhysicsServer3D.free_rid(i.body); town.bodies.erase(i.body)
	if not i.done: return
	match i.k:
		"trench": segs.erase(i); _unseg(i); ground.crater(i.p,2.0); fx.debris(i.p,Vector3(0,3,0),30,Color(.35,.27,.2),.3); return
		"wire": var b:=Basis(Vector3.UP,i.yaw); for x in range(-3,4): for z in [-.4,.2]: _flag(i.p+b*Vector3(x*.55,0,z),2,false)
		"bags": town.block(i.p,3.2,.0,i.yaw,0.0); fx.debris(i.p+Vector3(0,.4,0),Vector3.ZERO,24,Color(.5,.45,.34),.3)
		"teeth": town.block(i.p,3.2,.6,i.yaw,0.0); fx.debris(i.p+Vector3(0,.4,0),Vector3.ZERO,24,Color(.6,.6,.58),.4)
		"mine": pass
		"wall": town.block(i.p,3.0,.4,i.yaw,0.0); fx.debris(i.p+Vector3(0,1.4,0),Vector3.ZERO,46,Color(.72,.56,.38),.5,6); fx.plume(i.p,6,5,Color(.80,.66,.46,.85)); fx.sound("collapse",i.p,-2)
		_:
			town.block(i.p,s.x,s.y,i.yaw,0.0); fx.explosion(i.p+Vector3(0,.8,0),12 if i.k in ["hq","depot"] else 7); fx.sound("boom0",i.p,2); fx.debris(i.p+Vector3(0,1,0),Vector3.ZERO,70,Color(.36,.34,.28),.5,7); ground.scorch(i.p,5); ground.crater(i.p,2.6); fx.burn(i.p+Vector3(0,.6,0),3.4,40)
			sim.say("Mất %s!"%K[i.k].n,i.p,Color(1,.4,.3),i.team); sim.say("Đã phá %s của địch"%K[i.k].n,i.p,Color(.6,.9,.6),1-i.team); if not sim.puppet: sim.lose(i.team,40.0 if i.k=="hq" else 6.0)
	town.nav_dirty=true
func blast(at:Vector3,r:float,dmg:float)->void:
	for i in items.duplicate():
		var d:float=i.p.distance_to(at)-maxf(0,maxf(K[i.k].s.x,K[i.k].s.y)*.5-1.2)
		if i.done and d<r+.6 and (i.k!="trench" or (dmg>120 and d<2.0)): hurt(i,dmg*clampf(1.2-maxf(0,d)/(r+.6),.15,1)*(1.0 if i.k!="mine" else 9.0))
func crush(p:Vector3,team:int)->void: # xe can qua day thep gai / min
	for i in items.duplicate():
		if not i.done or i.gone or i.p.distance_squared_to(p)>9: continue
		if i.k=="wire": destroy(i)
		elif i.k=="mine" and i.team!=team:
			var l:Vector3=Basis(Vector3.UP,-i.yaw)*(p-i.p); if absf(l.x)<2.2 and absf(l.z)<1.5: destroy(i); sim.explode(i.p+Vector3(0,.2,0),"mine",null); return
# ---------- tac dung cua can cu, goi 2 lan moi giay
func tick(d:float)->void:
	for i in items.duplicate():
		if not i.done or i.gone: continue
		var hq:bool=i.k=="hq"
		if hq or i.k=="medic": for u in sim.units:
			if u.team==i.team and u.st<=Unit.DOWN and u.pos.distance_squared_to(i.p)<(260 if not hq else 170):
				if u.st==Unit.ALIVE and u.hp<100: u.hp=minf(100,u.hp+d*(7 if not hq else 4))
				elif u.st==Unit.DOWN: u.bleed+=d; if u.help==null and randf()<d*.12: sim.revive(u)
		if hq or i.k=="depot" or i.k=="rally": sim.resupply(i.p,i.team,15.0 if hq else 13.0,d,hq or i.k=="depot")
		if hq or i.k=="repair": sim.repair(i.p,i.team,17.0 if hq else 12.0,d*(9 if hq else 20))
		if hq or i.k=="rally": sim.replenish(i.p,i.team,d)
		if hq or i.k=="depot": i.t-=d; if i.t<=0: i.t=38.0; sim.convoy(i)
func spawn_at(seat:int)->Vector3: # bo binh toi ham tien phuong gan diem nong nhat
	var b=null; var bs:=1e9
	for i in items: if i.k=="rally" and i.done and i.seat==seat:
		var hot:=false; for u in sim.units: if u.team!=seat&1 and u.st==Unit.ALIVE and u.pos.distance_squared_to(i.p)<400: hot=true; break
		if not hot and i.p.length()<bs: bs=i.p.length(); b=i
	return b.p+Vector3(0,0,4.5).rotated(Vector3.UP,b.yaw) if b else Vector3.INF
func _process(_d:float)->void:
	if md: md=false; mtex.update(mask)
	for t in rt: _mesh(t)
	rt.clear()
func adv(d:float)->void: tk+=d; if tk>.5: tick(tk); tk=0 # goi tu sim.step de cung dong ho
# ---------- hao
func _flag(p:Vector3,b:int,on:bool)->void:
	var c:=town.cell(p); var k:=c.y*Town.N+c.x; town.fl2[k]=(town.fl2[k]|b) if on else (town.fl2[k]&~b); town.astar.set_point_weight_scale(c,7.0 if town.fl2[k]&2 else (.8 if town.fl2[k]&1 else 1.0))
func _ends(i:Dictionary)->Array: var u:=Vector2(sin(i.yaw),cos(i.yaw))*1.25; var c:=Vector2(i.p.x,i.p.z); return [c-u,c+u]
func _dist(p:Vector2,e:Array)->float:
	var ab:Vector2=e[1]-e[0]; var t:=clampf((p-e[0]).dot(ab)/ab.length_squared(),0,1); return p.distance_to(e[0]+ab*t)-HW+sin(p.x*2.3+p.y*1.1)*.05+sin(p.y*3.1-p.x*.7)*.05
func _seg(i:Dictionary)->void:
	var e:=_ends(i); var lo:Vector2=e[0].min(e[1])-Vector2(1.5,1.5); var hi:Vector2=e[0].max(e[1])+Vector2(1.5,1.5); var x0:=maxi(1,int((lo.x+96)/G)); var y0:=maxi(1,int((lo.y+96)/G)); var x1:=mini(M-2,int((hi.x+96)/G)); var y1:=mini(M-2,int((hi.y+96)/G))
	for y in range(y0,y1+1): for x in range(x0,x1+1):
		var f:=_dist(Vector2(x*G-96,y*G-96),e); var k:=y*M+x
		if f<fd.get(k,1.2):
			fd[k]=f; mask.set_pixel(x,y,Color(clampf(.5-f*1.2,0,1),0,0)); rt[Vector2i(x/TC,y/TC)]=1
			if x%TC==0: rt[Vector2i(x/TC-1,y/TC)]=1
			if y%TC==0: rt[Vector2i(x/TC,y/TC-1)]=1
	md=true; _flags(lo,hi)
func _flags(lo:Vector2,hi:Vector2)->void:
	var a:=town.cell(Vector3(lo.x,0,lo.y)); var b:=town.cell(Vector3(hi.x,0,hi.y))
	for y in range(a.y,b.y+1): for x in range(a.x,b.x+1): var p:=town.pos(Vector2i(x,y)); _flag(p,1,at(Vector2(p.x,p.z))<-.22)
func at(p:Vector2)->float: return fd.get(int(round((p.y+96)/G))*M+int(round((p.x+96)/G)),1.2)
func _unseg(i:Dictionary)->void:
	var e:=_ends(i); var lo:Vector2=e[0].min(e[1])-Vector2(1.5,1.5); var hi:Vector2=e[0].max(e[1])+Vector2(1.5,1.5)
	for y in range(int((lo.y+96)/G),int((hi.y+96)/G)+1): for x in range(int((lo.x+96)/G),int((hi.x+96)/G)+1): fd.erase(y*M+x); mask.set_pixel(clampi(x,0,M-1),clampi(y,0,M-1),Color.BLACK); rt[Vector2i(x/TC,y/TC)]=1
	_flags(lo,hi); for s in segs: if s.p.distance_to(i.p)<6: _seg(s)
	md=true
func _grad(x:int,y:int)->Vector2: return Vector2(fd.get(y*M+x+1,1.2)-fd.get(y*M+x-1,1.2),fd.get((y+1)*M+x,1.2)-fd.get((y-1)*M+x,1.2))
func _mesh(t:Vector2i)->void:
	var b:=MB.new(); var dirt:=Color(.40,.31,.24,0); var dark:=Color(.19,.145,.11,0); var P:=[[0,0],[1,0],[1,1],[0,1]]
	for cy in TC: for cx in TC:
		var x:=t.x*TC+cx; var y:=t.y*TC+cy; var f:=[]; var mn:=9.0; var mx:=-9.0
		for q in P: var v:float=fd.get((y+q[1])*M+x+q[0],1.2); f.append(v); mn=minf(mn,v); mx=maxf(mx,v)
		if mn>=0: continue
		var o:=Vector3(x*G-96,0,y*G-96)
		_q(b,o+Vector3(0,-DEEP,0),o+Vector3(G,-DEEP,0),o+Vector3(G,-DEEP,G),o+Vector3(0,-DEEP,G),Vector3.UP,Color(.34,.26,.19,0),Color(.34,.26,.19,0),4)
		if mx<0: continue
		var c:=[]
		for k in 4:
			var j:=(k+1)%4
			if (f[k]<0)!=(f[j]<0):
				var u:float=f[k]/(f[k]-f[j]); var a:=Vector2(P[k][0],P[k][1]).lerp(Vector2(P[j][0],P[j][1]),u); var n:=_grad(x+P[k][0],y+P[k][1]).lerp(_grad(x+P[j][0],y+P[j][1]),u).normalized(); c.append([o+Vector3(a.x*G,0,a.y*G),Vector3(n.x,0,n.y)])
		for z in range(0,c.size()-1,2):
			var A:Vector3=c[z][0]; var B:Vector3=c[z+1][0]; var na:Vector3=c[z][1]; var nb:Vector3=c[z+1][1]; var pl:=int(x+y)%9<6
			_q(b,A+Vector3(0,.26,0),B+Vector3(0,.26,0),B-nb*.12+Vector3(0,-DEEP,0),A-na*.12+Vector3(0,-DEEP,0),-(na+nb).normalized(),Color(.46,.33,.22,0) if pl else dirt,Color(.20,.14,.10,0) if pl else dark,1 if pl else 7)
			var pr:=[[0.0,.26],[.22,.36],[.55,.30],[1.25,-.02]]
			for r in 3:
				var h0:=Vector3(0,pr[r][1],0); var h1:=Vector3(0,pr[r+1][1],0); var cl:=Color(.37,.29,.225,.35 if r else 0.0); _q(b,A+na*pr[r][0]+h0,B+nb*pr[r][0]+h0,B+nb*pr[r+1][0]+h1,A+na*pr[r+1][0]+h1,(Vector3.UP*(1.4 if r else 2.0)+(na+nb)*(.35 if r else -.2)).normalized(),cl,cl if r<2 else Color(.55,.50,.46,.6),7)
	if not tm.has(t): var n:=MeshInstance3D.new(); add_child(n); tm[t]=n
	tm[t].mesh=b.mesh()
func _q(b:MB,a:Vector3,c:Vector3,d:Vector3,e:Vector3,n:Vector3,c0:Color,c1:Color,l:int)->void: # a,c mau c0; d,e mau c1
	var v:=[a,c,d,e]; var cc:=[c0,c0,c1,c1]; var ix:=[0,1,2,0,2,3] if (c-a).cross(e-a).dot(n)<0 else [0,2,1,0,3,2]; var s:float=MB.SCL[l]
	for k in ix: var p:Vector3=v[k]; b.v.append(p); b.n.append(n); b.c.append(cc[k]); b.uv2.append(Vector2(l,0)); b.uv.append(Vector2(p.x*s,p.z*s) if absf(n.y)>.5 else Vector2((p.x+p.z)*s,-p.y*s))
# ---------- luoi nho
func _bags()->Mesh:
	if not MB.cache.has("w_bags"):
		var m:=MB.new(); var g:=RandomNumberGenerator.new(); g.seed=3
		for r in 3: for i in 6-r%2: m.box(Vector3((i-(5-r%2)*.5)*.62,.15+r*.26,g.randf_range(-.05,.05)),Vector3(.6,.25,.38),Color(.56,.50,.38,.8 if r==2 else 0.0).darkened(g.randf()*.2),7,63,Basis(Vector3.UP,g.randf_range(-.12,.12)))
		MB.cache["w_bags"]=m.mesh()
	return MB.cache["w_bags"]
func _wire()->Mesh:
	if not MB.cache.has("w_wire"):
		var m:=MB.new(); var c:=Color(.17,.15,.14,0)
		for z in [-.35,.3]:
			var o:=Vector3.INF
			for i in 109:
				var a:=i*TAU/12; var p:=Vector3(-1.8+i*3.6/108,.42+sin(a)*.40,z+cos(a)*.34)
				if o!=Vector3.INF: var d:=p-o; m.box((p+o)*.5,Vector3(.028,.028,d.length()),c,7,51,Basis.looking_at(d.normalized(),Vector3.RIGHT))
				o=p
		for x in [-1.75,0.0,1.75]: m.box(Vector3(x,.55,0),Vector3(.09,1.1,.09),Color(.36,.26,.18,0),1); m.box(Vector3(x,.95,0),Vector3(.05,.05,.7),Color(.36,.26,.18,0),1)
		MB.cache["w_wire"]=m.mesh()
	return MB.cache["w_wire"]
func _wall(v:int)->Mesh: # tuong dat nung co lo chau mai
	var k:="w_wall%d"%v
	if not MB.cache.has(k):
		var m:=MB.new(); var c:=Color(.86,.70,.50,.35).darkened(v*.05); m.box(Vector3(0,1.45,0),Vector3(3.02,2.9,.8),c,3); m.box(Vector3(0,.35,0),Vector3(3.02,.7,1.15),c.darkened(.12),3)
		for x in [-1.0,0.0,1.0]: m.box(Vector3(x,3.15,0),Vector3(.62,.55,.8),c.lightened(.06),3)
		if v==0: m.box(Vector3(1.2,1.7,0),Vector3(.7,3.6,1.3),c.darkened(.08),3)
		MB.cache[k]=m.mesh()
	return MB.cache[k]
func _teeth()->Mesh:
	if not MB.cache.has("w_teeth"):
		var m:=MB.new(); var c:=Color(.60,.59,.56,0)
		for x in [-1.2,0.0,1.2]:
			var h:=.55; var t:=.16; var y:=1.0; var o:=Vector3(x,0,0); m.box(o+Vector3(0,.06,0),Vector3(1.15,.12,1.15),c.darkened(.15),7)
			for r in 4: var b:=Basis(Vector3.UP,r*PI/2); m.quad(o+b*Vector3(-h,.1,h),o+b*Vector3(h,.1,h),o+b*Vector3(t,y,t),o+b*Vector3(-t,y,t),b*Vector3(0,.4,.9).normalized(),c,7)
			m.box(o+Vector3(0,y,0),Vector3(t*2,.02,t*2),Color(.6,.6,.58,1),7)
		MB.cache["w_teeth"]=m.mesh()
	return MB.cache["w_teeth"]
func _mine()->Mesh:
	if not MB.cache.has("w_mine"):
		var m:=MB.new(); for q in [Vector3(-1.2,.05,.2),Vector3(0,.05,-.25),Vector3(1.2,.05,.15)]: for r in 3: m.box(q,Vector3(.42,.09,.42),Color(.22,.25,.17,.3),7,63,Basis(Vector3.UP,r*PI/6)); m.box(q+Vector3(0,.06,0),Vector3(.14,.05,.14),Color(.1,.1,.1,0),7)
		MB.cache["w_mine"]=m.mesh()
	return MB.cache["w_mine"]
