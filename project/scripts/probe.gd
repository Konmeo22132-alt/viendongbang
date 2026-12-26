class_name Probe extends Node
# Thu tung tinh nang bang lenh that, in DAT / HONG
var g; var s:Sim; var bad:=0
func ck(n:String,ok:bool,x="")->void: print(("DAT  " if ok else "HONG "),n,"  ",x); bad+=int(not ok)
func until(f:Callable,mx:float)->float: # cho dieu kien, tra ve so giay tran da troi
	var t:=s.time
	while s.time-t<mx and not f.call() and s.over<0: await get_tree().process_frame
	return s.time-t
func sq(k:String,x:float,z:float,t:=0): var q=s.spawn(t,k,Vector3(x,0,z)); return q
func one(q)->Array: return [[q is Squad,q.id]]
func run(w)->void:
	g=w; s=g.sim; Engine.time_scale=float(OS.get_environment("SPD")) if OS.has_environment("SPD") else 4.0
	for i in 5: await get_tree().process_frame
	s.pts=[3000.0,0.0]; s.inc=[1.0,0.0]; s.limit=200
	for k in OS.get_environment("PLAN").split(","): print("== ",k); await call("t_"+k)
	print("XONG hong=",bad); get_tree().quit()
func t_xay()->void:
	var e=sq("eng",20,66); var r=sq("rifle",30,66); await until(func(): return false,2)
	var L:=[["trench",Vector3(10,0,56),Vector3(20,0,56),1],["bags",Vector3(10,0,52),Vector3(18,0,52),1],["wire",Vector3(10,0,48),Vector3(20,0,48),1],["nest",Vector3(8,0,60),Vector3(8,0,50),0],["bunker",Vector3(36,0,56),Vector3(36,0,50),0],["rally",Vector3(14,0,70),Vector3(14,0,60),0],["depot",Vector3(38,0,70),Vector3(38,0,60),0],["medic",Vector3(44,0,78),Vector3(44,0,70),0],["repair",Vector3(14,0,80),Vector3(14,0,70),0]]
	for q in L:
		var n:int=g.works.items.size(); var ok:bool=g.war.run(0,["build",q[0],q[1],q[2],one(e)])
		if not ok:
			for i in 40: var o:=Vector3(randf_range(-14,14),0,randf_range(-10,10)); if g.war.run(0,["build",q[0],q[1]+o,q[2]+o,one(e)]): ok=true; break
		var its:Array=g.works.items.slice(n); var t:=await until(func(): return its.all(func(i): return i.done),70); ck("xay "+q[0],ok and its.size()>0 and its.all(func(i): return i.done),"%d doan %.0fs prog %s viec %s"%[its.size(),t,its.map(func(i): return snappedf(i.prog,.01)).slice(0,3),e.alive().map(func(u): return u.why)])
	var ns=null; for i in g.works.items: if i.k=="nest" and i.done: ns=i
	if ns:
		g.war.run(0,["move",one(r),ns.p+Vector3(0,0,2),false,-1,Vector3.ZERO]); await until(func(): return ns.v and ns.v.crewed,30); ck("linh giu u sung",ns.v!=null and ns.v.crewed)
	var a:int=s.squads.size(); var b=s.buy(0,"rifle"); ck("quan moi toi ham tien phuong",b!=null and b.center().z<86,str(b.center()) if b else "")
func t_x()->void:
	var e=sq("eng",20,66); await until(func(): return false,2); g.war.run(0,["build","depot",Vector3(20,0,56),Vector3(20,0,50),one(e)])
	for i in 8:
		await until(func(): return false,1); for u in e.m.slice(0,2): print(snappedf(s.time,.1)," st ",u.st," act ",u.act," ",u.acta," next ",u.next," why ",u.why," path ",u.pi,"/",u.path.size()," job ",u.job!=null," sup ",u.supp," pos ",u.pos," carr ",u.carried," help ",u.help!=null)
	var a=sq("truck",40,40); var r=sq("rifle",44,40); await until(func(): return false,1); for u in r.m: u.mags=1
	for i in 5: await until(func(): return false,2); print(a.sp," ",a.why," ",a.pos," ",r.m.map(func(u): return [u.mags,snappedf(u.pos.distance_to(a.pos),.1)]))
func t_hao()->void: # linh trong hao phai kho trung hon
	var its:Array=[]; var P:=Vector3(27,0,30)
	for i in 60:
		var c:=Vector3(randf_range(-60,60),0,randf_range(-60,70)); its=g.works.place(0,"trench",c-Vector3(6,0,0),c+Vector3(6,0,0)); if its.size()>3: P=c; break
		for z in its: g.works.destroy(z)
	for i in its: g.works.finish(i)
	var r=sq("rifle",P.x,P.z+8); g.war.run(0,["move",one(r),P,false,-1,Vector3(0,0,-1)]); await until(func(): return r.order=="hold",30); await until(func(): return false,3)
	var n:=0; for u in r.alive(): n+=int(u.dip>.3 or s.town.trench(u.pos))
	ck("linh xuong hao",n>=3,"%d/%d dip %s"%[n,r.alive().size(),r.alive().map(func(u): return snappedf(u.dip,.1))])
func t_xe()->void:
	var a=sq("apc",27,60); var r=sq("rifle",22,58); await until(func(): return false,1)
	ck("lenh len xe",g.war.run(0,["board",one(r),a.id])); var t:=await until(func(): return r.living().size()>0 and r.alive().is_empty(),40); ck("linh len xe",r.alive().is_empty() and a.aboard()>0,"%.0fs %d nguoi"%[t,a.aboard()])
	g.war.run(0,["move",one(a),Vector3(27,0,20),false,-1,Vector3.ZERO]); t=await until(func(): return a.order=="hold",60); ck("xe cho linh chay",a.pos.distance_to(Vector3(27,0,20))<12,"%.0fs %s"%[t,a.pos])
	g.war.run(0,["unload",one(a)]); await until(func(): return a.aboard()==0,20); ck("xuong xe",a.aboard()==0 and r.alive().size()==6,str(r.center()))
	a.hp=a.mhp*.4; var tr=sq("truck",a.pos.x+7,a.pos.z); var h0:float=a.hp; for u in r.alive(): u.mags=1
	await until(func(): return false,20); ck("xe tai sua xe",a.hp>h0+10,"%.0f -> %.0f"%[h0,a.hp]); ck("cap dan",r.alive().any(func(u): return u.mags>1),str(r.alive().map(func(u): return u.mags)))
func t_phao()->void:
	var h=sq("sph",27,52); var e=sq("tank",27,-40,1); e.ai.x=1; await until(func(): return false,1); var hp:float=e.hp
	g.war.run(0,["fire",one(h),e.pos]); var am:int=h.ammo; await until(func(): return h.ammo<=am-3,60); await until(func(): return false,6); ck("phao ban cau vong",h.ammo<am,"dan %d->%d, tang dich %.0f->%.0f, gan nhat ?"%[am,h.ammo,hp,e.hp])
	var d=sq("drone",27,60); g.war.run(0,["move",one(d),Vector3(27,0,-40),false,-1,Vector3.ZERO]); await until(func(): return e.seen>0,40); ck("drone soi thay dich",e.seen>0,"cao %.0f"%d.pos.y); h.gp=null
	e=sq("rifle",27,-40,1).m[0] if e.dead else e; hp=e.hp; h.ammo=20; await until(func(): return h.ammo<=17,50); ck("phao tu ban theo drone",h.ammo<20,"dan %d hp %.0f->%.0f"%[h.ammo,hp,e.hp])
	e=sq("apc",27,-30,1); var f=sq("fpv",27,40); hp=e.hp; e.seen=3; g.war.run(0,["atk",one(f),"v",e.id]); var t:=await until(func(): return f.dead,40); ck("drone cam tu",f.dead and e.hp<hp-80,"%.0fs hp %.0f->%.0f"%[t,hp,e.hp])
func t_quan()->void:
	var r=sq("rifle",14,76); await until(func(): return false,1); for i in 3: var u=r.m[i]; u.hp=0; u.st=Unit.DEAD
	g.war.run(0,["retreat",one(r)]); var t:=await until(func(): return r.alive().size()>=5,60); ck("bu quan o so chi huy",r.alive().size()>3,"%d nguoi sau %.0fs"%[r.alive().size(),t])
	t=await until(func(): return s.vehs.any(func(v): return v.auto and v.team==0),60); ck("doan xe tiep te",s.vehs.any(func(v): return v.auto and v.team==0),"%.0fs"%t)
func t_luu()->void:
	await until(func(): return false,45); ck("luu",Store.save(g,"thu")); var a:=sum(); print("truoc ",a); set_meta("a",a); Net.note=str(a); g.boot_probe=true; process_mode=PROCESS_MODE_DISABLED; g.go({mode="load",slot="thu"}); await Signal(self,"tree_exited"); await Signal(self,"tree_entered")
func sum()->Array: return [s.units.size(),s.squads.size(),s.vehs.filter(func(v): return not v.dead).size(),g.works.items.size(),snappedf(s.tickets[0],.1),snappedf(s.pts[0],1),s.town.blds.map(func(b): return Array(b.top).reduce(func(x,y): return x+y,0)),s.town.props.filter(func(p): return p.hp<=0).size(),s.town.trees.filter(func(p): return p.fall>0).size()]
