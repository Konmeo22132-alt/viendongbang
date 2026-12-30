class_name Tutor
# Huan luyen: moi luc chi mot viec. now() cho biet cau noi, hinh thao tac va cho can chi, doi theo dung thu nguoi choi dang lam
# act: wasd wheel lmb rmb drag key ok wait | at: diem 3D, r: ban kinh vong, q: doi hoac xe can chi, b: nut can chi, to: diem cuoi khi keo
const N:=["Nhìn quanh","Phóng to, thu nhỏ","Chọn đội","Ra lệnh đi","Vào nhà nấp","Tấn công","Chiếm cờ","Cách thắng","Rút lui","Gọi thêm quân","Đào hào","Lên xe","Xuống xe"]
var w; var g; var i:=0; var t:=0.0; var c0:Vector3; var z0:=0.0; var n0:=0; var foe=null; var ok:=0.0; var fresh:=true; var know:=false; var T0:=Vector3(9,0,57); var T1:=Vector3(18,0,56); var praise:=-9.0; var last:=""
func K(a:String)->String: return Cfg.key(a)
func mine(k:String)->Array: return g.sim.squads.filter(func(q): return q.team==0 and q.kind==k and not q.living().is_empty())
func man(k:String): # doi dung de day; chet het thi goi doi khac
	var L:=mine(k); for q in L: if g.sel.has(q): return q
	return L[0] if L.size()>0 else g.sim.spawn(0,k,Vector3(20,0,72))
func car():
	for v in g.sim.vehs: if v.team==0 and v.kind=="apc" and not v.dead: return v
	return g.sim.spawn(0,"apc",Vector3(27,0,66))
func house()->Building:
	var b=null; for q in g.sim.town.blds: if not q.collapsed and (b==null or q.center().distance_to(Vector3(14,0,40))<b.center().distance_to(Vector3(14,0,40))): b=q
	return b
func pick(q,s:String)->Dictionary: return {say=s,act="lmb",q=q}
func hide(k:String)->bool: return {ve=i<6,ord=i<8,mua=i<9}[k] # giau phan chua day toi cho do roi mat
func now()->Dictionary: # ban cam ung: doi cach noi va hinh thao tac
	var D:=what(); if not g.touch: return D
	var s:String=D.say; if i==10 and D.act=="key": s="Chạm nút Đào hào."
	if i==8 and D.act=="key": s="Đội sắp gục thì cho rút. Về căn cứ họ được bù người. Chạm Rút lui."
	if i==12 and D.act=="key": s="Tới nơi thì chạm Xuống xe để lính xuống."
	for q in [["Giữ W A S D để","Kéo một ngón tay để"],["Lăn con lăn chuột để","Chụm hoặc mở hai ngón tay để"],["Giữ chuột trái và kéo","Kéo ngón tay"],["rồi thả ra","rồi thả tay"],["Bấm chuột phải vào xe","Giữ ngón tay vào xe"],["Bấm chuột trái","Chạm"],["bấm chuột trái","chạm"],["Bấm chuột phải","Chạm"],["Bấm ","Chạm "]]: s=s.replace(q[0],q[1])
	D.say=s; if D.act=="key" and i==10: D.b="tc:trench"; D.erase("q")
	if i==9 and D.has("b") and not g.th.open and not D.get("ok",false): D.b="tc:buy"; D.say="Chạm nút Gọi quân ở bên phải."
	D.act={wasd="pan",wheel="pinch",lmb="tap",rmb="hold" if i==11 else "tap",drag="swipe",key="tap"}.get(D.act,D.act); return D
func what()->Dictionary:
	var F=g.sim.town.flags[0]
	match i:
		0: return {say="Đây là chiến trường. Giữ W A S D để nhìn quanh.",act="wasd",ok=g.rig.tf.distance_to(c0)>10}
		1: return {say="Lăn con lăn chuột để nhìn gần hơn hoặc xa hơn.",act="wheel",ok=absf(g.rig.tsize-z0)>5}
		2: var r=man("rifle"); return {say="Bấm chuột trái vào đội có mũi tên để chọn họ.",act="lmb",q=r,ok=g.sel.has(r)}
		3:
			var r=man("rifle"); var p:=Vector3(9,0,57); var fin:bool=r.center().distance_to(p)<11
			if not g.sel.has(r) and not fin: return pick(r,"Chọn lại đội của bạn: bấm chuột trái vào họ.")
			if r.order!="hold" and r.dest.distance_to(p)<9: return {say="Đúng rồi. Họ đang chạy tới đó.",act="wait",at=p,r=4.0,ok=fin}
			return {say="Bấm chuột phải vào vòng sáng. Cả đội sẽ tới đó, gặp địch thì bắn.",act="rmb",at=p,r=4.0,ok=fin}
		4:
			var r=man("rifle"); var b:=house(); var c:=b.center(); var fin:bool=r.m.any(func(u): return u.bld!=null)
			if not g.sel.has(r) and not fin: return pick(r,"Chọn lại đội của bạn: bấm chuột trái vào họ.")
			if g.sim.town.bld_at(r.dest)==b: return {say="Họ đang vào nhà. Lính tự chọn cửa sổ để canh.",act="wait",at=c,r=8.0,ok=fin}
			return {say="Bấm chuột phải vào căn nhà. Trong nhà, lính khó bị bắn trúng hơn.",act="rmb",at=c,up=3.0,r=8.0,ok=fin}
		5:
			var r=man("rifle"); var fin:bool=foe!=null and foe.living().is_empty()
			if fin or foe==null: return {say="Sạch bóng địch.",act="wait",ok=fin}
			if not g.sel.has(r): return pick(r,"Địch tới! Chọn đội của bạn trước.")
			if r.order=="attack": return {say="Đội đang đánh. Họ tự bắn, tự nấp và tự cứu nhau.",act="wait",q=foe,bad=true}
			return {say="Địch tới! Bấm chuột phải vào chúng để tấn công.",act="rmb",q=foe,bad=true}
		6:
			var r=man("rifle"); var fin:bool=F.own==0; var In:bool=r.alive().any(func(u): return u.pos.distance_squared_to(F.p)<144)
			if In and r.dest.distance_to(F.p)<13 or fin: return {say="Đứng trong vòng tròn vài giây để đổi cờ sang màu xanh.",act="wait",at=F.p,r=12.0,ok=fin}
			if not g.sel.has(r): return pick(r,"Chọn lại đội của bạn: bấm chuột trái vào họ.")
			if r.order!="hold" and r.dest.distance_to(F.p)<13: return {say="Đội đang tới cờ A.",act="wait",at=F.p,r=12.0}
			return {say="Bấm chuột phải vào chân cờ A để đưa đội tới chiếm.",act="rmb",at=F.p,r=12.0}
		7: return {say="Giữ nhiều cờ hơn địch thì số quân lực của họ tụt dần. Về 0 là bạn thắng.",act="ok",b="ve",ok=know}
		8:
			var r=man("rifle"); if not g.sel.has(r): return pick(r,"Chọn đội của bạn để tập rút lui.")
			return {say="Đội sắp gục thì cho rút. Về căn cứ họ được bù người. Bấm %s."%K("retreat"),act="key",key="retreat",b="ord:retreat",ok=r.order=="retreat"}
		9:
			var fin:bool=g.sim.squads.filter(func(q): return q.team==0).size()>n0
			if g.tab!=0 and not fin: return {say="Mở thẻ Quân ở bảng bên phải.",act="lmb",b="tab:0"}
			return {say="Bấm Bộ binh để gọi thêm một đội. Mỗi đội tốn điểm, điểm tự tăng dần.",act="lmb",b="buy:rifle",ok=fin}
		10:
			var e=man("eng"); var W:Array=g.works.items.filter(func(q): return q.k=="trench" and q.team==0)
			if W.size()>0: return {say="Công binh đang đào. Lính đứng trong hào rất khó bị hạ.",act="wait",at=(T0+T1)*.5,r=5.0,ok=W.any(func(q): return q.done)}
			if not g.sel.has(e): return pick(e,"Bấm chuột trái vào đội Công binh.")
			if g.mode!="b:trench": return {say="Bấm phím %s để bắt đầu đào hào."%K("trench"),act="key",key="trench",q=e}
			return {say="Giữ chuột trái và kéo dọc theo đường sáng, rồi thả ra.",act="drag",at=T0,r=1.6,to=T1}
		11:
			var v=car(); var r=man("rifle"); var fin:bool=v.cargo.size()>0
			if fin or r.ride==v: return {say="Đội đang lên xe.",act="wait",q=v,ok=fin}
			if not g.sel.has(r): return pick(r,"Chọn một đội Bộ binh.")
			return {say="Bấm chuột phải vào xe thiết giáp để cả đội lên xe.",act="rmb",q=v,up=1.0}
		12:
			var v=car(); var fin:bool=v.cargo.is_empty()
			if not g.sel.has(v) and not fin: return pick(v,"Chọn chiếc xe. Xe chở lính đi nhanh và an toàn hơn chạy bộ.")
			return {say="Tới nơi thì bấm %s để lính xuống xe."%K("unload"),act="key",key="unload",b="ord:unload",ok=fin}
	return {say="",act="wait"}
func skip()->void: ok=0; know=false; _next()
func _next()->void:
	i+=1; fresh=true; praise=g.hud.st.now; g.mode=""; g.fx.ui("radio",-6)
	if i>=N.size(): Cfg.v.tut=true; Cfg.save(); w.end(0)
func tick(d:float)->void:
	if i>=N.size(): return
	if fresh:
		fresh=false; t=0; c0=g.rig.tf; z0=g.rig.tsize; n0=g.sim.squads.filter(func(q): return q.team==0).size()
		if i==5: foe=g.sim.spawn(1,"rifle",Vector3(12,0,2)); for u in foe.m: u.gren=0; u.hp=60
		if i==6 and g.sim.town.flags[0].own==0: g.sim.town.flags[0].own=-1; g.sim.town.flags[0].prog=0
		if i==9: g.sim.pts[0]=maxf(g.sim.pts[0],200)
		if i==12 and car().cargo.is_empty(): _next(); return
		if i>1: # dua may quay toi cho sap noi toi
			var D:=now(); var p=D.q.center() if D.get("q") is Squad else (D.q.pos if D.get("q") else D.get("at")); if i==5: p=Vector3(13,0,18); g.rig.tsize=maxf(g.rig.tsize,50)
			if p!=null: g.rig.tf=p*Vector3(1,0,1)
			g.rig.tsize=clampf(g.rig.tsize,30,56)
	if i==5 and foe: for u in foe.m: u.seen=4
	if i==10: g.sim.pts[0]=maxf(g.sim.pts[0],90)
	var X:=now(); var ky:String=X.say+str(i) # doi viec: cho can bam ma khuat thi lia may quay toi
	if ky!=last:
		last=ky; var P=X.at if X.has("at") else ((X.q.center() if X.q is Squad else X.q.pos) if X.get("q") else null)
		if P!=null and i>1 and X.act!="wait":
			if X.has("to"): P=(P+X.to)*.5
			var V:Vector2=g.get_viewport().get_visible_rect().size; if not Rect2(V.x*.17,V.y*.38,V.x*.64,V.y*.42).has_point(g.hud.scr(P)): g.rig.tf=P*Vector3(1,0,1)
	t+=d; if t>.6 and now().get("ok",false): ok+=d
	else: ok=0
	if ok>.35: ok=0; _next()
