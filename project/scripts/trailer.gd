class_name Trailer extends CanvasLayer
# Dao dien trailer: moi canh (SC) dung rieng, in "SEG khung_dau so_khung" de cat bang ffmpeg
var g; var s:Sim; var rig:Rig; var fx:FX; var o:Control; var txt:=""; var sub:=""; var ta:=0.0; var bars:=true; var black:=0.0; var logo:=0.0; var bf:FontVariation
class Ov extends Control:
	var t
	func _draw()->void:
		var S:=get_viewport_rect().size; var W:=S.x; var H:=S.y
		if t.logo>0: draw_rect(Rect2(0,0,W,H),Color(.02,.03,.05,.55*t.logo))
		if t.bars: draw_rect(Rect2(0,0,W,H*.09),Color.BLACK); draw_rect(Rect2(0,H*.91,W,H*.09+1),Color.BLACK)
		if t.ta>0:
			var y:=H*.967; draw_string_outline(t.bf,Vector2(0,y),t.txt,1,W,27,6,Color(0,0,0,.45*t.ta)); draw_string(t.bf,Vector2(0,y),t.txt,1,W,27,Color(.97,.96,.93,t.ta))
		if t.logo>0:
			var k:float=t.logo; draw_string(t.bf,Vector2(0,H*.49),"TOI YEU NGOT BAND",1,W,82,Color(.97,.96,.93,k)); draw_rect(Rect2(W/2-150*k,H*.535,300*k,2),Color(.95,.72,.30,k)); draw_string(t.bf,Vector2(0,H*.60),"DAY LA TRAILER",1,W,20,Color(.95,.72,.30,k))
		if t.black>0: draw_rect(Rect2(0,0,W,H),Color(0,0,0,t.black))
	func _process(_d:float)->void: size=get_viewport_rect().size; queue_redraw()
func _ready()->void:
	s=g.sim; rig=g.rig; fx=g.fx; layer=5; bf=FontVariation.new(); bf.base_font=ThemeDB.fallback_font; bf.variation_embolden=.8; bf.spacing_glyph=4; o=Ov.new(); o.t=self; add_child(o)
	seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 7)
	get_window().content_scale_factor=get_window().size.y/720.0; g.shown=false; s.both_ai=true; s.ai_t=1e9; rig.free=false; clear(); await go(int(OS.get_environment("SC"))); get_tree().quit()
func clear()->void:
	for v in s.vehs: v.hull.queue_free(); v.snd.queue_free(); g.town.bodies.erase(v.body); PhysicsServer3D.free_rid(v.body)
	s.vehs.clear(); s.units.clear(); s.squads.clear(); s.taken.clear(); s.msgs.clear()
func sq(t:int,k:String,x:float,z:float,hp:=100.0,face:=Vector3.ZERO,fl:=-1,hold:=true)->Squad:
	var q:Squad=s.spawn(t,k,Vector3(x,0,z)); q.hold_fire=hold
	if face==Vector3.ZERO: face=Vector3(0,0,-1 if t==0 else 1)
	for u in q.m: u.hp=hp; u.yaw=atan2(face.x,face.z); u.tyaw=u.yaw
	s.order_move([q],Vector3(x,0,z),false,fl,face)
	for u in q.m: # vao vi tri ngay
		if u.slot: u.pos=u.slot[0]; u.path.clear(); u.pi=0; s._where(u); u.tyaw=u.yaw
	return q
func veh(t:int,k:String,x:float,z:float,yaw:float,hp:=0.0,hold:=true)->Vehicle:
	var v:Vehicle=s.spawn(t,k,Vector3(x,0,z)); v.yaw=yaw; v.tyaw=yaw; v.hold_fire=hold; if hp>0: v.hp=hp
	return v
func free_all()->void:
	for q in s.squads: q.hold_fire=false
	for v in s.vehs: v.hold_fire=false
func cam(p:Vector3,z:float,y:=PI/4)->void: rig.tf=p; rig.focus=p; rig.size=z; rig.tsize=z; rig.yaw=y; rig.tyaw=y
func warm(sec:float)->void:
	black=1; for i in int(sec*30): await get_tree().process_frame
	black=0
# quay dur giay; ev: [[giay,ham],...]; tin/tout: thoi gian hien chu
func shot(dur:float,p0:Vector3,z0:float,p1:Vector3,z1:float,ev:=[],text:="",yaw0:=PI/4,yaw1:=PI/4,fi:=0.0,fo:=0.0,follow:Variant=null)->void:
	var n:=int(round(dur*30)); print("SEG ",Engine.get_process_frames()," ",n); txt=text; var off:=Vector3.ZERO
	for i in n:
		var t:=i/30.0; var u:=float(i)/n; u=lerpf(u,smoothstep(0,1,u),.6); var c:=p0.lerp(p1,u)
		if follow: c+=follow.pos*Vector3(1,0,1)
		cam(c,exp(lerpf(log(z0),log(z1),u)),lerpf(yaw0,yaw1,u))
		ta=0.0 if text=="" else clampf(minf((t-.5)/.6,(dur-.25-t)/.5),0,1)
		black=maxf(clampf(1-t/fi,0,1) if fi>0 else 0.0,clampf(1-(dur-t)/fo,0,1) if fo>0 else 0.0)
		while ev.size()>0 and ev[0][0]<=t: ev[0][1].call(); ev.pop_front()
		await get_tree().process_frame
	ta=0
func boom(x:float,y:float,z:float,k:="shell")->Callable: return func(): s.explode(Vector3(x,y,z),k,null)
func V(x:float,z:float)->Vector3: return Vector3(x,0,z)
func go(n:int)->void:
	match n:
		1: # thi tran yen tinh
			await warm(1); await shot(7.2,V(-6,34),66,V(8,6),52,[],"",PI/4,PI/4,1.6,0)
		2: # doan quan tien vao
			var tk:=veh(0,"tank",27,64,PI); var ap:=veh(0,"apc",27,78,PI); tk.path=PackedVector3Array([V(27,-20)]); ap.path=PackedVector3Array([V(27,0)]); var a:=[]
			for q in [[19,58],[35,66],[20,72]]: var k:=sq(0,"rifle",q[0],q[1]); a.append([k,q])
			for k in a: s.order_move([k[0]],V(k[1][0],k[1][1]-62)); for u in k[0].alive(): u.supp=0
			await warm(1.5); await shot(7.2,V(-1,4),24,V(1,-1),33,[],"",PI/4,PI/4,0,0,tk)
		3: # dau sung o bao cat
			var b1:=sq(0,"rifle",11,-7,260); var b2:=sq(0,"mg",18,-7,260); var r1:=sq(1,"rifle",10,-36,240); var r2:=sq(1,"rifle",20,-34,240); var r3:=sq(1,"mg",2,-34,240)
			await warm(1.6); free_all(); await warm(1.4)
			await shot(3.6,V(12,-9),14,V(15,-10),16,[[1.5,boom(4,.1,-12,"gren")]]); await shot(3.6,V(11,-30),19,V(12,-24),27,[[.5,boom(17,.1,-30,"gren")],[2.0,boom(6,.1,-31,"rpg")]])
		4: # tang ha BTR
			var tk:=veh(0,"tank",27,14,PI); var e:=veh(1,"apc",27,-34,0.0,9000); e.path=PackedVector3Array([V(27,-10)]); sq(0,"rifle",35,16)
			await warm(1.0); e.hold_fire=true
			await shot(2.4,V(26,9),16,V(26,8),15,[[.7,func(): tk.gp=e.chest()+Vector3(0,0,1.2); tk.cd=0]])
			tk.gp=null; tk.hold_fire=true; print("btr ",e.hp," ",e.dead); e.hp=200
			Engine.time_scale=.55; await shot(3.0,V(26,-22),25,V(27,-24),30,[[.35,func(): s.hurt_v(e,9999,V(27,14),null)]],"",PI/4,PI/4,0,0); Engine.time_scale=1
		5: # RPG ban tang dich
			var e:=veh(1,"tank",6,-3,PI/2,330); e.path=PackedVector3Array([V(27,-3)]); var a:=sq(0,"at",33,8,300,Vector3(-1,0,-.5)); a.hold_fire=true; var ex:Array[RID]=[]; for k in g.town.bodies: if k!=e.body: ex.append(k)
			a.m[0].pos=V(28.6,8.5); a.m[1].pos=V(31,10.5); a.m[2].pos=V(34.5,8)
			await warm(1.0)
			await shot(4.8,V(28,4),19,V(23,-3),23,[[1.7,func(): var u=a.m[0]; s.fire_shell(u,u.eye(),e.chest()+Vector3(1,0,0),"rpg",46,ex,e); fx.sound("rpg",u.eye()); u.play("fire",true)]])
		6: # keo thuong binh
			var a:=sq(0,"rifle",9,-7,400); var m:=sq(0,"rifle",14,-7,400); sq(1,"mg",10,-40,300); var w:Unit=a.m[2]; w.pos=V(12,-2); w.path.clear(); w.st=Unit.DOWN; w.bleed=70; w.play("wounded"); s.ground.blood(w.pos,.8)
			var md:Unit=m.m[5]; md.pos=V(17.5,0.5); await warm(.8); free_all(); await warm(1.2)
			await shot(4.8,V(12.2,-1),11,V(10.8,2),9.5,[[.6,boom(20,.1,-14,"gren")],[2.6,boom(3,.1,-16,"rpg")]],"")
			print("cuu: ",md.why," ",w.why," ",w.st)
		7: # trong nha
			var b:Building=g.town.blds[2]; var a:=sq(0,"rifle",-14,17,500,Vector3(0,0,-1),2); var c:=sq(0,"mg",-6,17,500,Vector3(0,0,-1),2); g.sel=[a,c]
			sq(1,"rifle",-16,-10,300); sq(1,"mg",-4,-11,300); sq(1,"rifle",4,-12,300)
			await warm(1.5); free_all(); await warm(1.2)
			await shot(7.2,V(-15,9),12.5,V(-12,6),27,[[2.2,func(): b.hit(2,3,5,200); s.explode(V(-13.5,12)+Vector3(0,7,0),"rpg",null)],[4.6,boom(-8,.1,1,"rpg")]],"")
			print("trong nha ",a.m.filter(func(u): return u.bld==b).size()," tang ",a.m[0].fl)
		8: # choi that, co giao dien
			bars=false; g.shown=true; var a:=sq(0,"rifle",8,6,300); var c:=sq(0,"mg",17,5,300); var t1:=veh(0,"tank",27,22,PI); sq(0,"at",35,12,300); sq(1,"rifle",10,-22,130); sq(1,"mg",18,-22,130); sq(1,"rifle",34,-10,130); veh(1,"apc",27,-40,0.0,380); s.pts[0]=402
			await warm(1.2); free_all(); g.sel=[a,c]
			await shot(7.2,V(20,2),46,V(17,-6),38,[[.9,func(): s.order_move([a],V(11,-6),true)],[1.7,func(): g.sel=[t1]; s.order_move([t1],V(27,2),true)],[3.4,func(): g.sel=[a,c,t1]; s.order_move([c],V(17,-7),true)],[4.2,boom(9,.1,-24,"rpg")],[5.6,boom(17,.1,-26)]])
		9: # sap chung cu
			sq(0,"rifle",35,-6,300); sq(0,"rifle",57,-12,300); var ev:=[]; var i:=0
			for p in [[51.2,3,-24],[51.2,6,-32],[51.2,3,-40],[45,4,-17.6],[51.2,8,-27],[51.2,4,-48],[51.2,6,-55],[51.2,3,-36]]: ev.append([.4+i*.27,boom(p[0],p[1],p[2])]); i+=1
			ev.append([2.55,func(): Engine.time_scale=.62; g.town.collapse(g.town.blds[1])]); ev.append([6.0,func(): Engine.time_scale=1])
			await warm(1); await shot(9.6,V(49,-28),44,V(49,-33),62,ev,"")
		10: # dan canh nhanh
			var e:=veh(1,"apc",27,16,0.0,4000,false); var a:=sq(0,"rifle",20,47,400,Vector3(0,0,-1),-1,false); sq(0,"mg",33,50,400,Vector3(0,0,-1),-1,false); var tk:=veh(0,"tank",27,60,PI); sq(1,"rifle",20,14,150,Vector3(0,0,1),-1,false)
			e.gp=Vector3(20,1,34); await warm(1.7); await shot(1.2,V(26,16),16,V(26,17),15)
			await shot(1.2,V(20,46),12.5,V(20,45.5),11.5,[[.25,boom(15,.1,41,"gren")]])
			await shot(1.2,V(25,56),17,V(25,56),16,[[.2,func(): tk.gp=e.chest(); tk.cd=0]])
			tk.gp=null; e.hp=200
			await shot(1.2,V(25,14),26,V(25,14),23,[[.12,boom(20,.1,17)],[.35,func(): s.hurt_v(e,9999,V(0,0),null)],[.65,boom(33,.1,12)]])
		11: # bang ten
			for p in [[20,-6],[2,-12],[34,-16],[10,4],[-10,-2]]: s.explode(V(p[0],p[1]),"rpg",null); fx.burn(V(p[0],p[1])+Vector3(0,.4,0),4.5,99)
			for p in g.town.props: if p.k=="car" and p.p.distance_to(V(15,-5))<34: g.town.hurt_prop(p,99,V(0,0))
			await warm(5); var L:=func(): create_tween().tween_property(self,"logo",1.0,1.3)
			await shot(7.2,V(14,-4),40,V(14,-6),58,[[.7,L]],"",PI/4,PI/4,.5,1.6)
