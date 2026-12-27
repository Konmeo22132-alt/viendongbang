class_name Quay extends Trailer
# Quay hinh dong cho sach huong dan: moi doan 64 khung 416x234, ghep thanh mot tam .webp. Chay bang tools/sach.sh
const FW:=416; const FH:=234; const COL:=8; const NF:=64
var C:={p=Vector2(-99,-99),b=0,t=9.0,key="",kt=9.0,dn=false,mua=false}; var fr:=0; var sheet:Image; var rec:=false; var nm:=""
func _ready()->void:
	s=g.sim; rig=g.rig; fx=g.fx; seed(11); s.both_ai=true; s.ai_t=1e9; rig.free=false; g.hud.clip=C; get_window().content_scale_factor=1.45; g.war.cf={mode="quay"}; Cfg.v.fps=false; s.bleed=0
	for k in OS.get_environment("PLAN").split(","):
		clear(); g.sel=[]; g.mode=""; g.shown=true; g.page="main"; s.tickets=[250.0,250.0]; s.pts=[600.0,0.0]; Engine.time_scale=1; C.p=Vector2(620,380); C.key=""; C.dn=false; nm=k; C.mua=k in ["goi","kho"]
		for i in g.works.items.duplicate(): if i.k!="hq": g.works.destroy(i)
		for f in g.town.flags: f.own=-1; f.prog=0
		await call("c_"+k); await fin()
	get_tree().quit()
func _process(d:float)->void:
	C.t+=d/Engine.time_scale; C.kt+=d/Engine.time_scale; g.mouse=C.p; g.state="play"
	if rec: fr+=1; if fr%2==0 and fr/2<=NF: _grab(fr/2-1)
func _grab(i:int)->void:
	await RenderingServer.frame_post_draw; var m:=get_viewport().get_texture().get_image(); m.convert(Image.FORMAT_RGB8); m.resize(FW,FH,Image.INTERPOLATE_LANCZOS); sheet.blit_rect(m,Rect2i(0,0,FW,FH),Vector2i(i%COL*FW,i/COL*FH))
func go_()->void: sheet=Image.create(FW*COL,FH*(NF/COL),false,Image.FORMAT_RGB8); fr=0; rec=true
func fin()->void:
	while fr/2<=NF: await get_tree().process_frame
	rec=false; for i in 3: await get_tree().process_frame
	sheet.save_webp(OS.get_environment("SHOTD")+"/sach_"+nm+".webp",true,.92); print("quay ",nm)
func z(t:float)->void: # giay cua hinh quay, khong phu thuoc toc do tran
	for i in int(t*20): await get_tree().process_frame
func at(p:Vector3)->Vector2: return g.hud.scr(p)
func mv(q:Vector2,t:=.6)->void:
	var a:Vector2=C.p; var n:=int(t*20)
	for i in n: C.p=a.lerp(q,smoothstep(0,1,(i+1.0)/n)); await get_tree().process_frame
func clk(b:int)->void: C.b=b; C.t=0.0; await z(.15)
func ky(k:String)->void: C.key=k; C.kt=0.0
func q2(q)->Vector2: return at((q.center() if q is Squad else q.pos)+Vector3(0,4.0,0))
func bt(id:String)->Vector2: return g._btn(id)
func foe_seen()->void: for u in s.units: u.seen=3.0
func c_nhin()->void:
	g.shown=false; sq(0,"rifle",20,60); veh(0,"tank",27,54,PI); cam(Vector3(22,0,58),44); await z(.6); go_(); ky("D"); rig.free=false
	for i in 26: rig.tf+=rig.right()*.75; await get_tree().process_frame
	ky("W"); for i in 26: rig.tf+=rig.upg()*.9; await get_tree().process_frame
	C.b=4; C.t=0; for i in 6: rig.tsize*=.86; C.t=0; await z(.12)
	await z(.3); for i in 6: rig.tsize*=1.17; C.t=0; await z(.12)
	ky("E"); rig.tyaw+=PI/2; await z(1.2)
func c_chon()->void:
	var a:=sq(0,"rifle",12,60); var b:=sq(0,"mg",20,62); var c:=sq(0,"at",28,60); cam(Vector3(20,0,58),30); await z(.6); go_()
	await mv(q2(a)); await clk(1); g.sel=[a]; await z(.7); await mv(q2(c)); await clk(1); g.sel=[c]; await z(.6)
	var P:=at(Vector3(4,0,62))+Vector2(0,-60); await mv(P,.5); g.d0=P; g.drag=true; C.b=1; C.dn=true; await mv(at(Vector3(34,0,58))+Vector2(20,70),1.0); g.drag=false; C.dn=false; g.sel=[a,b,c]; await z(1.5)
func c_di()->void:
	var a:=sq(0,"rifle",22,64); g.sel=[a]; cam(Vector3(18,0,56),30); await z(.6); go_(); var D:=Vector3(12,0,54); await mv(at(D),.7); await clk(2); s.order_move([a],D); await z(2.2)
	var E:=Vector3(22,0,52); await mv(at(E),.5); g.r0=E; g.face_on=true; g.rdown=true; C.b=2; C.dn=true; await mv(at(E+Vector3(6,0,-6)),.7); g.face_on=false; g.rdown=false; C.dn=false; s.order_move([a],E,false,-1,Vector3(1,0,-1).normalized()); await z(3)
func c_nha()->void:
	var b:Building=g.town.bld_at(Vector3(14,0,40)); if b==null: b=g.town.blds[16]
	var a:=sq(0,"rifle",18,53); g.sel=[a]; cam(b.center()+Vector3(1,0,5),27); await z(.6); go_(); await mv(at(b.center()+Vector3(0,2,0)),.6); await clk(2); s.order_move([a],b.center()*Vector3(1,0,1),false,0); await z(6)
func c_danh()->void:
	var a:=sq(0,"rifle",24,40); var e:=sq(1,"rifle",30,22,55.0,Vector3(0,0,1)); for u in e.m: u.gren=0
	g.sel=[a]; cam(Vector3(27,0,31),32); foe_seen(); await z(.6); go_(); foe_seen(); await mv(q2(e)+Vector2(0,26),.7); await clk(2); a.hold_fire=false; g.war.run(0,["atk",g.ids([a]),"u",e.alive()[0].id]); await z(1); e.hold_fire=false; await z(5)
func c_co()->void:
	var F=g.town.flags[0]; var a:=sq(0,"rifle",F.p.x+9,F.p.z+16); g.sel=[a]; cam(F.p,34); await z(.6); go_(); await mv(at(F.p),.6); await clk(2); s.order_move([a],F.p); F.prog=.5; Engine.time_scale=3.6; await z(6)
func c_rut()->void:
	var a:=sq(0,"rifle",18,46,45.0); for i in 3: a.m[i].st=Unit.DEAD; a.m[i].play("die1" if SoldierMesh.clips.has("die1") else "idle")
	var e:=sq(1,"mg",22,22,100.0,Vector3(0,0,1)); g.sel=[a]; cam(Vector3(19,0,52),36); await z(.6); go_(); foe_seen(); e.hold_fire=false; await z(.9); await mv(bt("ord:retreat"),.6); ky("B"); await clk(1); g.war.run(0,["retreat",g.ids([a])]); e.hold_fire=true; Engine.time_scale=1.6; await z(1); rig.tf=Vector3(20,0,66); await z(4)
func c_suon()->void:
	var m:=sq(0,"mg",22,44); var a:=sq(0,"rifle",35,40); var e:=sq(1,"rifle",22,24,70.0,Vector3(0,0,1)); cam(Vector3(26,0,33),34); await z(.6); go_(); foe_seen(); e.hold_fire=false; m.hold_fire=false; g.sel=[m]; await z(1.3); await mv(q2(a),.5); await clk(1); g.sel=[a]; await z(.2); var D:=Vector3(36,0,25); await mv(at(D),.5); await clk(2); s.order_move([a],D); a.hold_fire=false; Engine.time_scale=1.5; await z(5)
func c_goi()->void:
	g.tab=0; cam(Vector3(24,0,66),40); await z(.6); go_(); await mv(bt("buy:rifle"),.8); await clk(1); var n:=s.squads.size(); g.war.run(0,["buy","rifle"]); await z(.8); await mv(bt("buy:at"),.5); await clk(1); g.war.run(0,["buy","at"]); Engine.time_scale=1.6; await z(1); if s.squads.size()>n: rig.tf=s.squads[n].center()
	await z(4)
func c_xe()->void:
	var v:=veh(0,"apc",24,56,PI); var a:=sq(0,"rifle",15,58); g.sel=[a]; cam(Vector3(21,0,54),34); await z(.6); go_(); await mv(at(v.pos+Vector3(0,1,0)),.6); await clk(2); g.war.run(0,["board",g.ids([a]),v.id]); Engine.time_scale=2.2; await z(1.9); g.sel=[v]; var D:=Vector3(27,0,32); await mv(at(D),.4); await clk(2); s.order_move([v],D); rig.tf=Vector3(24,0,42); await z(1.9); await mv(bt("ord:unload"),.3); ky("U"); await clk(1); g.war.run(0,["unload",g.ids([v])]); await z(3)
func c_tang()->void:
	var b:Building=g.town.blds[2]; var v:=veh(0,"tank",20,30,PI*1.2); g.sel=[v]; cam(b.center()+Vector3(8,0,6),46); await z(.6); go_(); var P:=b.center()+Vector3(6,3,5); await mv(at(P),.6); ky("F"); await clk(1); v.hold_fire=false; g.war.run(0,["fire",g.ids([v]),Vector3(b.x0+b.nx*3-.2,2.4,b.center().z)]); Engine.time_scale=1.8; await z(6)
func c_phao()->void:
	var v:=veh(0,"sph",26,72,PI); var d:=veh(0,"drone",22,24,PI); var e:=sq(1,"rifle",24,14,60.0,Vector3(0,0,1)); sq(1,"mg",30,12,60.0,Vector3(0,0,1)); g.sel=[v]; cam(Vector3(25,0,14),36); foe_seen(); await z(.6); go_(); foe_seen(); await mv(at(e.center()),.6); ky("F"); await clk(1); v.hold_fire=false; g.war.run(0,["fire",g.ids([v]),e.center()]); C.p=Vector2(-99,-99); cam(Vector3(26,0,69),26); await z(1.7); cam(Vector3(25,0,14),36); Engine.time_scale=1.5; await z(5)
func c_hao()->void:
	var a:=sq(0,"eng",14,62); g.sel=[a]; cam(Vector3(16,0,57),26); await z(.6); go_(); var A:=Vector3(10,0,56); var B:=Vector3(21,0,54); await mv(at(A),.5); ky("G"); g.mode="b:trench"; g.ba=A; g.bpress=true; C.b=1; C.dn=true; await mv(at(B),.9); C.dn=false; g.bpress=false; g.war.run(0,["build","trench",A,B,g.ids([a])]); g.mode=""; Engine.time_scale=9; await z(3.2); Engine.time_scale=2; await z(3)
func c_kho()->void:
	var a:=sq(0,"eng",12,60); var r:=sq(0,"rifle",27,58); for u in r.m: u.mags=0; u.hp=60
	g.sel=[a]; g.tab=3; s.pts[0]=900; cam(Vector3(20,0,57),32); await z(.6); go_(); await mv(bt("b:depot"),.5); await clk(1); g.mode="b:depot"; var P:=Vector3(18,0,58); g.ba=P; await mv(at(P),.6); await clk(1); g.mode=""; g.war.run(0,["build","depot",P,P+Vector3(0,0,-3),g.ids([a])]); print("kho: ",g.works.items.map(func(i): return i.k)); Engine.time_scale=10; await z(1.4); g.works.items[-1].prog=.93; await z(.9); Engine.time_scale=2; g.sel=[r]; s.order_move([r],P+Vector3(4,0,4)); await z(4)
