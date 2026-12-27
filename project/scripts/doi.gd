class_name Doi
# Tieu doan di cung nguoi choi qua cac chuong: ten, cap, thanh tich. Luu trong Cfg.v.doi
# ho so: {id, n ten, l doi truong, k loai, xp, kl ha, tr so tran, m phan gia nhap}
const MAX:=15
const XP:=[0,60,200,450]
const RANK:=["Tân binh","Quen trận","Dày dạn","Tinh nhuệ"]
const INF:=["rifle","mg","at","eng"]; const VEH:=["tank","apc"]
const SK:={ # ky nang mo o cap 1, 2, 3
	rifle=[["Tay ném","Ném lựu đạn xa hơn 10 m"],["Lì đòn","Hết bị áp chế nhanh gần gấp đôi"],["Thiện xạ","Bắn trúng hơn 25%"]],
	mg=[["Thay dây nhanh","Nạp đạn nhanh hơn một phần ba"],["Lưới lửa","Áp chế địch mạnh hơn 60%"],["Tầm xa","Bắn xa thêm 12 m"]],
	at=[["Nạp nhanh","Bắn quả tiếp theo sớm hơn 1,5 giây"],["Ngắm kỹ","Đạn RPG tản ít hơn một nửa"],["Đầu đạn kép","Phá xe mạnh hơn 30%"]],
	eng=[["Tay xẻng","Đào hào và xây nhanh hơn 40%"],["Thuốc nổ lớn","Phá công trình mạnh hơn 60%"],["Áo giáp","Chịu ít sát thương hơn 25%"]],
	tank=[["Nạp đạn nhanh","Bắn quả tiếp theo sớm hơn 1,2 giây"],["Pháo thủ giỏi","Đạn tản ít hơn một nửa"],["Giáp phụ","Chịu ít sát thương hơn 20%"]],
	apc=[["Tay lái","Chạy nhanh hơn 20%"],["Pháo thủ giỏi","Đạn tản ít hơn gần một nửa"],["Giáp phụ","Chịu ít sát thương hơn 20%"]]}
const TEN:=["Sói","Ưng","Báo","Gấu","Cáo","Hổ","Quạ","Diều","Lửng","Cú"]
const HO:=["Xám","Lửa","Bạc","Đêm","Sương","Đá","Thép","Gió","Tro","Vàng"]
const NG:=["Tùng","Hạnh","Khoa","Mai","Sơn","Dũng","Linh","Phúc","Nga","Bình","Quân","Thảo","Việt","Yến","Long","Trang","Hải","Châu"]
static func lv(xp:float)->int:
	var n:=0; for i in 4: if xp>=XP[i]: n=i
	return n
static func data()->Dictionary:
	if not Cfg.v.get("doi") is Dictionary or Cfg.v.doi.is_empty(): # lan dau: ai da di xa san co vai doi quen tran
		Cfg.v.doi={r=[],f=[],c=0}; var x:=mini(int(Cfg.v.camp)*14,190)
		if x>0: for k in ["rifle","rifle","mg","at","eng"]: _new(k,float(x),name(k,[]),0)
	return Cfg.v.doi
static func _new(k:String,xp:float,n:String,m:int)->Dictionary:
	var D:Dictionary=Cfg.v.doi; D.c+=1; var o:={id=D.c,n=n,l=NG[randi()%NG.size()],k=k,xp=xp,kl=0,tr=0,m=m}; D.r.append(o); return o
static func list()->Array: return data().r
static func by(id:int): for q in list(): if q.id==id: return q
static func name(k:String,used:Array)->String: # ten chua ai dung, ke ca doi da hy sinh
	var U:=used.duplicate(); if Cfg.v.get("doi") is Dictionary: for q in Cfg.v.doi.get("r",[])+Cfg.v.doi.get("f",[]): U.append(q.n)
	for i in 80:
		var a:String={tank="Tăng",apc="BTR"}.get(k,TEN[randi()%10]); var n:String=a+" "+HO[randi()%10]; if not U.has(n): return n
	return "%s %d"%[{tank="Tăng",apc="BTR"}.get(k,TEN[randi()%10]),10+randi()%90]
# ---------- xep doi hinh
static func slot(q:Array)->bool: return q.size()==3 and (q[0] in INF or q[0] in VEH)
static func fits(k:String,want:String)->bool: return k==want or k in INF and want in INF
static func auto(id:int)->Array: # moi cho lay doi cung loai gioi nhat con ranh
	var o:=[]; var R:=list().duplicate(); R.sort_custom(func(a,b): return a.xp>b.xp)
	for q in Story.M[id].me:
		var p:=-1
		if slot(q): for r in R: if r.k==q[0] and not o.has(r.id): p=r.id; break
		o.append(p)
	return o
# ---------- het tran
static func settle(w)->Dictionary: # chi goi khi thang: ghi cong, nhan doi moi, nho nguoi da mat
	var s:Sim=w.s; var D:=data(); var rep:={up=[],new=[],lost=[]}; var seen:={}; var L:=[]
	for q in s.squads: if q.team==0 and q.kind in INF and q.m.any(func(u): return u.st!=Unit.DEAD): L.append([q,float(q.m.filter(func(u): return u.st!=Unit.DEAD).size())/Sim.KIND[q.kind][1].size()])
	var N:Array=w.names(0)
	for v in s.vehs: if v.team==0 and not v.dead and not v.auto and v.kind in VEH and not v.name in N: L.append([v,v.hp/v.mhp])
	for e in L:
		var q=e[0]; var xp:float=q.x0+(q.xp-q.x0+25.0)*lerpf(.5,1.0,clampf(e[1],0,1)); var o=by(q.rid) if q.rid>0 else null
		if o==null: o=_new(q.kind,0.0,q.name if not q.name.begins_with("Dân quân") else name(q.kind,[]),int(w.cf.id)); q.rid=o.id; rep.new.append(o)
		var a:=lv(o.xp); o.xp=maxf(o.xp,xp); o.kl+=q.kl; o.tr+=1; seen[o.id]=1; if lv(o.xp)>a: rep.up.append([o,lv(o.xp)])
	for id in w.bro: if not seen.has(id):
		var o=by(id); if o==null: continue
		D.r.erase(o); o=o.duplicate(); o.m=int(w.cf.id); D.f.push_front(o); rep.lost.append(o)
	if D.f.size()>24: D.f.resize(24)
	if D.r.size()>MAX: # qua dong thi cho ve hau cu doi it kinh nghiem nhat
		D.r.sort_custom(func(a,b): return a.xp>b.xp)
		for o in D.r.slice(MAX): rep.new.erase(o)
		D.r.resize(MAX)
	return rep
