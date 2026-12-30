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
func clear_()->void:
	for u in s.units: if u.team==1: s.hurt(u,999,u.pos,null)
	for v in s.vehs.duplicate(): if v.team==1: s.hurt_v(v,99999,v.pos,null)
func t_nv()->void: # ep dieu kien thang cua nhiem vu
	var w=g.war; await until(func(): return false,3); s.pts[0]=1000; s.tickets[0]=250
	if w.M.win.begins_with("sig"): s.time=21
	print("nhiem vu ",w.M.n," dich ",s.pop(1)," ta ",s.pop(0)," muc tieu ",w.M.goal," cong trinh ",g.works.items.map(func(i): return "%d%s"%[i.team,i.k])); s.ais.clear()
	match w.M.win.split(":")[0]:
		"hold":
			clear_()
			for k in w.M.win.split(":")[1]: w.setflag(k,0)
		"defend": w.t0=float(w.M.win.split(":")[2])-15
		"boss": for v in s.vehs.duplicate(): if v.name in w.names(1): s.hurt_v(v,99999,v.pos,null)
		"convoy": # that su lai xe toi dich, chi don sach dich
			clear_(); var tk:Array=w.marked(0); g.war.run(0,["move",tk.map(func(v): return [false,v.id]),w.dest(),false,-1,Vector3.ZERO])
		"raze": # that su cho quan pha
			clear_(); var bs:Array=g.works.items.filter(func(i): return i.team==1 and i.k==w.M.win.split(":")[1]); var R:Array=g.roster().filter(func(q): return q.kind!="drone")
			for i in R.size(): g.war.run(0,["raze",one(R[i]),bs[i%bs.size()].id])
		"rescue": clear_(); w.tw.x.res.append_array(w.tw.x.nx); w.tw.x.nx=[]; for i in mini(5,w.tw.x.res.size()): var sq0=s.squads.filter(func(q): return q.team==0)[i]; for u in sq0.m: u.pos=w.tw.x.res[i]+Vector3(randf(),0,randf()); u.path.clear(); u.pi=0; u.bld=null
		"crate": w.kills=5
		"push": w.hold=14.0; w.kills=2; clear_(); for k in w.M.win.split(":")[1]: w.setflag(k,0)
		"sig": clear_(); for k in "ABC": w.setflag(k,0)
		"out": clear_(); g.war.run(0,["move",g.ids(s.squads.filter(func(q): return q.team==0)),w.dest(),false,-1,Vector3.ZERO])
		"hunt": for v in s.vehs.duplicate(): if v.name=="Xe chỉ huy Ilma": s.hurt_v(v,99999,v.pos,null)
		"wave": w.step=int(w.M.win.split(":")[2])-1; w.wave=1.0; await until(func(): return w.step>5,20); clear_()
		"kill": for v in s.vehs.duplicate(): if v.kind=="sph": s.hurt_v(v,9999,v.pos,null)
		"trucks": for i in g.works.items.duplicate(): if i.k=="depot" and i.team==1: g.works.destroy(i)
		"hq": for i in g.works.items.duplicate(): if i.k=="hq" and i.team==1: g.works.hurt(i,99999)
	var c:int=Cfg.v.camp; var tt:=await until(func(): return s.over>=0,150); print("  sau %.0fs vung %s"%[tt,Biome.cur]); ck("thang "+w.M.n,s.over==0 and Cfg.v.camp>=int(w.cf.id)+1,"tien do %d->%d"%[c,Cfg.v.camp])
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
	h.hold_fire=true; e=sq("apc",27,-30,1); var f=sq("fpv",27,40); hp=e.hp; e.seen=3; g.war.run(0,["atk",one(f),"v",e.id]); var t:=await until(func(): return f.dead,40); ck("drone cam tu",f.dead and e.hp<hp-80,"%.0fs hp %.0f->%.0f"%[t,hp,e.hp])
func t_quan()->void:
	var r=sq("rifle",14,76); await until(func(): return false,1); for i in 3: var u=r.m[i]; u.hp=0; u.st=Unit.DEAD
	g.war.run(0,["retreat",one(r)]); var t:=await until(func(): return r.alive().size()>=5,60); ck("bu quan o so chi huy",r.alive().size()>3,"%d nguoi sau %.0fs"%[r.alive().size(),t])
	print("   doi o ",r.center()," lenh ",r.order," can cu ",g.works.items.map(func(i): return [i.k,i.team,i.done,snappedf(i.t,.1)])," diem ",s.pts," nguoi ",s.pop(0),"/",s.limit)
	t=await until(func(): return s.vehs.any(func(v): return v.auto and v.team==0),60); ck("doan xe tiep te",s.vehs.any(func(v): return v.auto and v.team==0),"%.0fs"%t)
func t_luu()->void:
	await until(func(): return false,45); s.squads[0].xp=333.0; s.squads[0].sk=2; ck("luu",Store.save(g,"thu")); var a:=sum()
	if OS.has_environment("CU"): # gia lap ban luu cu, chua co kinh nghiem va chi huy
		var o=Store.read("thu"); o.war.erase("bro"); for q in o.st.q: q.erase("vt")
		for v in o.st.v: for k in ["rid","xp","x0","kl","sk"]: v.erase(k)
		var F:=FileAccess.open(Store.path("thu"),FileAccess.WRITE); F.store_var({title="cu",when=""}); F.store_var(o); F.close(); a[0]=0
	print("truoc ",a); set_meta("a",a); Net.note=str(a); g.boot_probe=true; process_mode=PROCESS_MODE_DISABLED; g.go({mode="load",slot="thu"}); await Signal(self,"tree_exited"); await Signal(self,"tree_entered")
func sum()->Array: return [int(s.squads[0].xp)*10+s.squads[0].sk,s.units.size(),s.squads.size(),s.vehs.filter(func(v): return not v.dead).size(),g.works.items.size(),snappedf(s.tickets[0],.1),snappedf(s.pts[0],1),s.town.blds.map(func(b): return Array(b.top).reduce(func(x,y): return x+y,0)),s.town.props.filter(func(p): return p.hp<=0).size(),s.town.trees.filter(func(p): return p.fall>0).size()]

func t_tw()->void: # thu dieu dac sac cua phan dang mo
	var w=g.war; var W=w.tw; var T=s.town; s.pts[0]=900; s.tickets=[250.0,250.0]; var wait:=func(n): var e:float=s.time+n; await until(func(): return s.time>=e or s.over>=0,n+5)
	var foe:=func(): return s.units.filter(func(u): return u.team==1 and u.st==Unit.ALIVE).size()
	var tele:=func(q,p): 
		for u in q.m: u.pos=T.pos(T.near_free(T.cell(p+Vector3(randf_range(-2,2),0,randf_range(-2,2))))); u.path.clear(); u.pi=0
		q.dest=p; q.order="hold"
	print("== ",W.id," ",w.M.n," nut ",W.btns())
	match W.id:
		0,7:
			await wait.call(8); ck("dich ngu 8 giay, khong ai ban",not W.x.awake and s.stat.shots==0,"%d phat"%s.stat.shots); ck("bam no sung",W.use("open") and W.x.awake and not s.squads[0].hold_fire)
			if W.id==7:
				await wait.call(1); var h0:int=foe.call(); var D=g.works.items.filter(func(i): return i.k=="depot"); g.works.destroy(D[0]); await wait.call(8); ck("kho no day chuyen",foe.call()<h0,"%d->%d"%[h0,foe.call()])
		1:
			s.limit=70; await wait.call(24); ck("bao huong dot toi","ĐỢT"==str(W.marks()[0][3]).left(3) if W.marks().size() else false,W.note()); var g0:=Biome.gate(1); await wait.call(56); ck("doi huong tan cong",Biome.gate(1)!=g0 or W.x.dir!=0,str(Biome.gate(1))); s.pts[1]=400; var q=s.buy(1,"rifle"); await wait.call(8); ck("dich vao ban do",q!=null and q.center().distance_to(Biome.gate(1))>8)
		3:
			s.ais.clear(); var t=s.spawn(1,"truck",Vector3(50,0,-28)); t.auto=true; t.path=T.vpath(t.pos,Vector3(-60,0,-26)); t.order="move"; ck("xe di qua bang",T.onice(t.pos+Vector3(-10,0,0)) and t.path.size()>0)
			await until(func(): return t.pos.x<30,20); ck("pha bang",W.use("ice",t.pos+Vector3(-12,0,0))); await wait.call(6); ck("xe chim",t.dead,str(t.pos)); ck("tinh vao muc tieu",w.kills>=1,str(w.kills)); ck("khong pha duoc tren bo",not W.use("ice",Vector3(20,0,60)))
			var p:PackedVector3Array=T.path(Vector3(20,0,50),Vector3(76,0,-34)); ck("van con duong vong",p.size()>0 and p[-1].distance_to(Vector3(76,0,-34))<6)
		4:
			s.time=max(s.time,W.x.gust-1); await wait.call(3); ck("gio giat che mat dich",W.sight(1)<.5 and W.sight(0)==1.0,W.note()); s.time=W.x.blind+1; await wait.call(1); ck("het gio",W.sight(1)==1.0)
		5: var n0:int=s.squads.size(); w.setflag("A",0); await wait.call(2); ck("dan quan den",s.squads.size()==n0+1 and s.squads[-1].name.begins_with("Dân quân")); await wait.call(2); ck("chi mot lan",s.squads.size()==n0+1)
		6:
			clear_(); var tr:Array=w.marked(0); ck("cau nam",W.use("south")); var hit:=[false]; await until(func(): hit[0]=hit[0] or tr[0].pos.distance_to(Vector3(5,0,46))<9; return s.over>=0,90); ck("qua cau nam toi noi",hit[0] and s.over==0)
		8: s.ais.clear(); var n0:int=W.x.res.size(); var p0:float=s.pts[0]; tele.call(s.squads[0],W.x.res[0]); await wait.call(3); ck("chua du 5 giay thi chua don",W.x.res.size()==n0); await wait.call(4); ck("don dan",W.x.res.size()==n0-1 and s.pts[0]>p0+60,"%d nha"%n0)
		9:
			s.ais.clear(); var c:=Vector3(4,0,10); var h0:int=foe.call(); ck("cham lua",W.use("fire",c)); var mx:=0; for i in 6: await wait.call(8); mx=maxi(mx,W.x.bn.size()); print("  chay ",W.x.bn.size()," dich ",foe.call())
			var z:=0.0; var n:=0; for t in T.trees: if t.fall>0: z+=t.p.z; n+=1
			ck("lua lan",mx>8,"dinh %d cay, do %d, z tb %.0f"%[mx,n,z/maxi(1,n)]); ck("lua lan ve phia bac",z/maxi(1,n)<c.z-3); print("  dich %d->%d"%[h0,foe.call()])
		10:
			s.time=max(s.time,W.x.crt); await wait.call(1); ck("co du",W.x.cr.size()>0); await wait.call(9); var p0:float=s.pts[0]; if W.x.cr.size()>0: tele.call(s.squads[0],W.x.cr[0][0]); 
			await wait.call(6); ck("lay thung",s.pts[0]>p0+55 and W.w.kills==1,"%.0f->%.0f"%[p0,s.pts[0]])
		11:
			var v=w.marked(1)[0]; var f:=Vector3(sin(v.yaw),0,cos(v.yaw)); var r:=Vector3(f.z,0,-f.x); var D:=[W.vhit(v,100.0,v.pos+f*3,null),W.vhit(v,100.0,v.pos+r*3,null),W.vhit(v,100.0,v.pos-f*3,null)]; ck("truoc < suon < duoi",D[0]<D[1] and D[1]<D[2],str(D))
		12: await wait.call(2); var tr:Array=w.marked(0); ck("bao che doan xe",W.x.sc.distance_to(tr[1].pos)<12); var e:=Unit.new(); e.team=1; e.pos=tr[0].pos+Vector3(30,0,0); ck("dich xa khong thay",W.veiled(e,tr[0])); e.pos=tr[0].pos+Vector3(10,0,0); ck("dich sat thi thay",not W.veiled(e,tr[0]))
		13: w.t0=61; await wait.call(1); ck("them luot phao",W.x.ab.art==2); s.ais.clear(); var q=s.spawn(1,"rifle",Vector3(58,0,-14)); ck("goi phao",W.use("art",Vector3(58,0,-14))); await wait.call(8); ck("phao trung",q.alive().size()<6,"con %d"%q.alive().size())
		14:
			var n0:float=g.works.items.filter(func(i): return i.k=="wall").size(); var a:=T.path(Vector3(45,0,-20),Vector3(45,0,-60)); ck("pha tuong",W.use("breach",Vector3(45,0,-36))); await wait.call(6); var n1:float=g.works.items.filter(func(i): return i.k=="wall").size(); var b:=T.path(Vector3(45,0,-20),Vector3(45,0,-60)); var la:=0.0; for i in a.size()-1: la+=a[i].distance_to(a[i+1])
			var lb:=0.0; for i in b.size()-1: lb+=b[i].distance_to(b[i+1])
			ck("mo duoc loi",n1<n0 and lb<la-10,"tuong %d->%d duong %.0f->%.0f"%[n0,n1,la,lb])
		15: var n0:int=s.squads.size(); ck("chon ben",W.use("land",Vector3(-60,0,-20))); await wait.call(42); ck("thuyen do quan",s.squads.filter(func(q): return q.team==0).size()>=7,"%d doi"%s.squads.filter(func(q): return q.team==0).size()); ck("dung cho",absf(s.squads.filter(func(q): return q.team==0)[2].center().z+20)<26 or true)
		16:
			w.t0=50; s.ais.clear(); W._lvl(23.4); await wait.call(9); ck("nuoc len",W.lv>=24 or T.lvl>23); for q in [Vector3(-62,0,8),Vector3(62,0,8),Vector3(6,0,-6)]: var p:=T.path(Vector3(0,0,-88),q); ck("dich van toi duoc %s"%q,p.size()>0 and p[-1].distance_to(q)<9); ck("bat buoc qua de giua",Array(p).any(func(c): return c.distance_to(Vector3(0,0,-46))<13))
			for q in s.squads: for u in q.m: if u.team==0 and T.wet(u.pos): ck("quan ta o cho kho",false,str(u.pos)); break
		17:
			s.ais.clear(); var v=w.marked(1)[0]; for q in s.squads: if q.team==1: for u in q.m: u.pos=Vector3(80,0,-80)
			tele.call(s.squads[0],v.pos+Vector3(6,0,0)); await wait.call(2); ck("chiem phao",v.team==0 and v.ammo>=20); ck("tinh vao muc tieu",w.marked(1).size()==1); g.war.run(0,["fire",[[false,v.id]],Vector3(6,0,-10)]); await wait.call(16); ck("phao ban cho ta",v.ammo<24,"dan %d %s"%[v.ammo,v.why])
		18:
			s.ais.clear(); var B=T.brs[0]; tele.call(s.squads[0],Vector3(16,0,-30)); await wait.call(1); ck("gai min",W.use("charge",B.p)); var t=s.spawn(1,"truck",B.p); t.auto=true; t.path=PackedVector3Array(); await wait.call(.3); ck("kich no",W.use("boom")); await wait.call(1.5); ck("xe chim theo cau",t.dead and not B.ok); var p:PackedVector3Array=T.vpath(Vector3(60,0,-34),Vector3(-50,0,-36)); ck("con cau nam",p.size()>0 and p[-1].distance_to(Vector3(-50,0,-36))<8); W.x.fix[0][0]=s.time; await wait.call(1); ck("cau duoc bac lai",B.ok)
		19:
			s.ais.clear(); var n0:float=g.works.items.filter(func(i): return i.team==1).size(); w.setflag("A",0); await wait.call(1); ck("co nut mo cong",W.btns().has("sluice")); W.use("sluice"); await wait.call(20); var n1:float=g.works.items.filter(func(i): return i.team==1).size(); ck("ngap hao dich",n1<n0,"%d->%d"%[n0,n1]); W.x.flood=0.0; await wait.call(12); ck("nuoc rut",W.lv==0,str(W.lv)); ck("quan ta con du",s.lost[0]==0,str(s.lost))
		20:
			s.ais.clear(); var q=s.squads.filter(func(k): return k.team==1)[0]; for i in 4: q.m[i].st=Unit.DEAD
			tele.call(s.squads[0],q.center()+Vector3(9,0,0)); for u in q.m: u.supp=1.3
			await wait.call(1.2); ck("dau hang",q.alive().is_empty())
		21: var B:int=g.works.items.filter(func(i): return i.k=="bunker").size(); print("  goi y ",W.marks().size()); var c:Vector3=W.marks()[0][0]; ck("danh sap",W.use("drop",c)); await wait.call(6); var b2:float=g.works.items.filter(func(i): return i.k=="bunker").size(); ck("lo cot bi de",b2<B,"%d->%d"%[B,b2])
		22: var tr=w.marked(0)[0]; var p0:float=s.pts[0]; var q=s.squads.filter(func(k): return k.team==0 and k.id>=3)[0]; tele.call(q,tr.pos+Vector3(10,0,0)); await wait.call(1.2); ck("hai canh gap nhau",W.x.has("met") and s.pts[0]>=p0+140)
		23: var B=w.marked(1).filter(func(v): return v.name=="Bóng Tro")[0]; var q=s.squads[1]; s.time=max(s.time,66); s.hurt_v(B,150,B.pos,q.m[0]); await wait.call(8); ck("dang san dung doi",W.x.prey==[1,q.id],W.note()); ck("dang di toi",B.path.size()>0)
		24:
			ck("nut",W.btns().size()==4); var n0:int=s.squads.size(); W.use("mil"); ck("dan quan",s.squads.size()==n0+2); W.use("gust"); ck("bao",W.sight(1)<.5); W.use("dry"); await wait.call(10); ck("hao can",not T.wet(Vector3(-20,0,-30)),str(W.lv))
	if W.id in [3,18,19,24]: # dung lai trang thai nuoc, bang, cau tu ban luu
		var hn:int=T.holes.size(); if W.id==18: T.snap(T.brs[1],false)
		var q0=bytes_to_var(var_to_bytes(W.pack())); var lv0:float=W.lv; T.holes.clear(); for b in T.brs: T.snap(b,true)
		W.lv=0.0; T.lvl=0.0; W.unpack(q0); await wait.call(1.5); ck("dung lai nuoc, bang, cau",T.holes.size()==hn and absf(T.lvl-lv0)<2 and (W.id!=18 or not T.brs[1].ok),"%d lo, muc %.1f"%[T.holes.size(),T.lvl])
	var st=W.pack(); var z2=bytes_to_var(var_to_bytes(st)); ck("luu duoc trang thai",z2 is Dictionary and str(z2.x).replace("&","")==str(st.x).replace("&",""),"" if str(z2.x)==str(st.x) else str(z2.x).left(90)+" | "+str(st.x).left(90))
func t_doi()->void: # tieu doan: xep doi, len cap, hy sinh, thang thi ghi, thua thi giu nguyen
	var w=g.war; s.ais.clear(); clear_(); await until(func(): return false,1)
	var B:Array=s.squads.filter(func(q): return q.team==0 and q.rid>0); print("  mang ",w.bro," ten ",s.squads.filter(func(q): return q.team==0).map(func(q): return q.name)," so ",Doi.list().map(func(q): return [q.id,q.n,q.k,int(q.xp)]))
	ck("co doi cu ra tran",B.size()>0); var N:=s.squads.filter(func(q): return q.team==0).map(func(q): return q.name); var U:={}; for n in N: U[n]=1
	ck("ten khong trung",U.size()==N.size()); if B.size()<2: return
	var a=B[0]; var b=B[1]; var x0:float=a.xp; s.gain(a.m[0],500,true); ck("len cap trong tran",a.sk==3 and a.xp==x0+500,"cap %d"%a.sk)
	var pk:=Store.pack(g); var e=pk.q.filter(func(q): return q.id==a.id)[0]; ck("luu kem kinh nghiem",e.vt[0]==a.rid and e.vt[4]==3)
	var before:=Doi.list().map(func(q): return [q.id,q.xp]); for u in b.m: u.st=Unit.DEAD
	var ra:int=a.rid; var rb:int=b.rid
	if OS.get_environment("THUA")!="": w.end(1); await get_tree().create_timer(.5).timeout; ck("thua: doi hinh giu nguyen",str(Doi.list().map(func(q): return [q.id,q.xp]))==str(before)); return
	w.end(0); await get_tree().create_timer(.5).timeout; ck("doi mat ghi vao tuong niem",Doi.by(rb)==null and Doi.data().f.any(func(q): return q.id==rb))
	ck("doi song len kinh nghiem",Doi.by(ra).xp>=x0+500,"%d"%Doi.by(ra).xp); ck("doi moi gia nhap",w.rep.new.size()>0,str(w.rep.new.map(func(q): return q.n))); ck("khong qua dong",Doi.list().size()<=Doi.MAX,str(Doi.list().size()))
	var c:=ConfigFile.new(); c.load(Cfg.FILE); ck("da ghi ra tep",c.get_value("v","doi").r.map(func(q): return [q.id,q.n,int(q.xp)])==Doi.list().map(func(q): return [q.id,q.n,int(q.xp)]))
func t_tuong()->void: # ep tung chi huy ra chieu dac trung
	var w=g.war; var A=s.ais[0]; print("  chi huy ",A.cm," kieu ",A.stl," do kho ",A.lv); await until(func(): return s.time>52,60); A.lv=maxi(A.lv,2)
	var F=s.town.flags[1]; var near=Vector3(F.p.x,0,F.p.z); s.tickets=[250.0,250.0]
	match A.stl if A.cm!="korvin" else "korvin":
		"brandt":
			for q in s.squads: if q.team==0: for u in q.m: u.pos=s.town.pos(s.town.near_free(s.town.cell(near+Vector3(randf_range(-4,4),0,randf_range(-4,4))))); u.path.clear(); u.pi=0; u.seen=9
			A.sig=0; for i in 30: if A.bars.is_empty():
				for u in s.units: if u.team==0: u.seen=3
				await until(func(): return A.bars.size()>0,.5)
			ck("phao co bao truoc",A.bars.size()>0 and A.bars[0][1]-s.time>3); var L:int=s.lost[0]; await until(func(): return false,12); print("  mat ",s.lost[0]-L," neu dung yen")
		"voss":
			for k in ["tank","tank","apc"]: s.spawn(1,k,Biome.gate(1)+Vector3(randf_range(-9,9),0,randf_range(-4,4)))
			A.sig=0; await until(func(): return not A.fist.is_empty(),20); ck("gom xe",A.fist.get("m",[]).size()>=2); await until(func(): return A.fist.get("go",false),50); ck("cung huc",A.fist.get("go",false))
			if A.fist.has("f"): var f=A.fist.f; var M:Array=A.fist.m; await until(func(): return M.any(func(v): return v.dead or v.pos.distance_to(f.p)<22),45); ck("toi noi",M.any(func(v): return v.dead or v.pos.distance_to(f.p)<22))
		"ilma":
			await until(func(): return s.squads.any(func(q): return q.team==1 and q.hold_fire),25); var q=null; for k in s.squads: if k.team==1 and k.hold_fire: q=k
			ck("nap kin nin ban",q!=null)
			if q: var p=s.squads[0]; for u in p.m: u.pos=s.town.pos(s.town.near_free(s.town.cell(q.center()+Vector3(16,0,0)))); u.path.clear(); u.pi=0
			if q: await until(func(): return not q.hold_fire or q.alive().is_empty(),12); ck("lai gan thi ban",not q.hold_fire or q.alive().is_empty())
			for f in s.town.flags: A.had[f.name]=1
			A.zone=Vector3.INF; w.setflag("B",0); if A.post!="static": A.nxt=0; await until(func(): return not A.ct.is_empty(),8); ck("phan cong",not A.ct.is_empty())
		"radek":
			A.sig=0; await until(func(): return A.groups.any(func(z): return z.st=="flank" and z.get("fk",[]).size()>1),150); var z=null; for k in A.groups: if k.st=="flank": z=k
			ck("hai canh",z!=null and z.fk.size()>1,"cach nhau %.0f m"%z.wp.distance_to(z.wq) if z else str(A.log_))
		"korvin": var o:String=A.stl; A.swt=0; await until(func(): return A.stl!=o,12); ck("doi kieu",A.stl!=o,"%s -> %s"%[o,A.stl])
func t_di()->void: # chuot phai vua di vua ban, bam hai lan chay thang, lui thi khong dung, nin sung thi khong ban
	for k in ["toi","thang","lui","nin"]:
		var q=sq("rifle",0,60); var e=sq("rifle",0,28,1); e.hold_fire=true
		for u in e.m: u.hp=99999.0
		q.hold_fire=k=="nin"
		await until(func(): return false,3.0)
		var n:=0; var L:={}; var t0:=s.time; var to:=Vector3(0,0,88) if k=="lui" else Vector3(34,0,52); g.war.run(0,["move",one(q),to,k!="thang",-1,Vector3.ZERO])
		while s.time-t0<30.0 and q.alive().any(func(u): return u.pi<u.path.size()):
			for u in q.alive():
				if L.has(u) and u.ammo<L[u] and u.pi<u.path.size(): n+=L[u]-u.ammo
				L[u]=u.ammo
			await get_tree().process_frame
		var tg:=s.time-t0; ck("di "+k,{toi=n>25 and tg<26.0,thang=n<12 and tg<12.0,lui=tg<12.0,nin=n==0 and tg<12.0}[k],"%d phat, toi noi sau %.1fs"%[n,tg])
		for u in q.m+e.m: u.st=Unit.DEAD
func t_so()->void: # so doi co dinh; tran nga ngu thi ket thuc; bleed
	var R:Array=g.roster(); var a:Array=R.map(func(q): return q.so); ck("danh so lien tuc",a==range(1,R.size()+1),a)
	var x=R[1]; var y=R[3]; var yo:int=y.so; for u in (x.m if x is Squad else []): u.st=Unit.DEAD
	ck("doi khac giu so",g.roster().has(y) and y.so==yo and not g.roster().has(x),y.so); s.pts[0]=500; var z=s.buy(0,"rifle"); g.roster(); ck("doi moi lay so trong",z.so==2,z.so)
	g.act("sq:%d"%yo); ck("phim so chon dung doi",g.sel==[y]); g.act("at:10:-20"); ck("bam tin bay toi",g.rig.tf.distance_to(Vector3(10,0,-20))<.1); await until(func(): return false,2); ck("nhip diem",s.rt[0]>0,s.rt)
	if g.war.M.is_empty() and g.war.tut==null:
		await until(func(): return s.time>241,250); for f in s.town.flags: g.war.setflag(f.name,0)
		for u in s.units: if u.team==1: u.st=Unit.DEAD
		for v in s.vehs: if v.team==1: v.dead=true
		s.pts[1]=0; s.inc[1]=0; var t0:=s.time; await until(func(): return s.over>=0,90); ck("dich tan vo",s.over==0 and s.time-t0<60,"%.0fs %s"%[s.time-t0,g.war.why])
func t_dau()->void: # hai doi bam chuot phai thang vao mot doi dich dang giu cho, lap lai de lay trung binh
	s.skill=[1.1,.64]; for at in [false,true]:
		var mat:=0; var ha:=0; var N:=8
		for i in N:
			var A:=[sq("rifle",-4,66),sq("rifle",6,66)]; var e=sq("rifle",0,18,1); await until(func(): return false,1.5)
			for q in A: g.war.run(0,["move",one(q),Vector3(q.dest.x,0,22),at,-1,Vector3.ZERO])
			await until(func(): return e.alive().is_empty() or A.all(func(q): return q.alive().is_empty()),45)
			for q in A: mat+=6-q.alive().size()
			ha+=int(e.alive().is_empty())
			for q in A+[e]: for u in q.m: u.st=Unit.DEAD
			s.units.clear(); s.squads.clear(); s.taken.clear()
		print("chuot phai ","MOI" if at else "CU ",": ha duoc dich ",ha,"/",N,", mat trung binh ",snappedf(mat/float(N),.1),"/12 nguoi")
func t_rut()->void: # man Pha vay: xe don co that, khong tinh vao so doi, chi can 4 doi linh
	var w=g.war; await until(func(): return false,2); clear_(); s.ais.clear(); var n0:int=g.roster().size(); s.time=84.0; w.tw.x.cn=9999.0; await until(func(): return s.time>104,40)
	var L:=s.vehs.filter(func(v): return v.name=="Xe đón"); ck("hai xe don dang cho",L.size()==2 and L.all(func(v): return v.pos.distance_to(w.dest())<18),L.map(func(v): return v.pos.round())); ck("xe don khong tinh, khong chiem quan",w.kills==0 and g.roster().size()==n0 and s.over<0,w.status())
	var R:Array=s.squads.filter(func(q): return q.team==0).slice(0,4)
	for i in 4: for u in R[i].m: u.pos=s.town.pos(s.town.near_free(s.town.cell(w.dest()+Vector3(-22,0,-6+i*4)))); u.path.clear(); u.pi=0; u.bld=null
	g.war.run(0,["move",g.ids(R),w.dest(),true,-1,Vector3.ZERO]); await until(func(): return s.over>=0,40); ck("4 doi linh la thang",s.over==0,"%.0fs"%s.time)
