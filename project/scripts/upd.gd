class_name Upd extends Node
# Tu cap nhat: hoi GitHub Releases, tai goi du lieu moi, ghep voi phan engine cua chinh file .exe dang chay, lan mo sau thi doi.
# Moi ban phat hanh gom Salient.zip (cho nguoi moi), Salient.pck va ban.json (cho nguoi da co game). Xem docs/09.
const N:="1.1.1"
const URL:="https://github.com/Konmeo22132-alt/viendongbang/releases/latest/download/"
const TRANG:="https://github.com/Konmeo22132-alt/viendongbang/releases/latest"
const GHI:="user://capnhat.json"; const TAM:="user://capnhat.pck"
static var live:Upd=null; static var st:="" # "" chua biet/moi nhat, co, tai, ghep, xong, tay (phai tai ca goi), loi
static var ver:=""; static var err:=""; static var hoi_:=false
var h:HTTPRequest; var info:={}; var th:Thread=null; var lan:=0
static func src()->String: return OS.get_environment("SALIENT_UPD") if OS.has_environment("SALIENT_UPD") else URL
static func eng()->String: var v:=Engine.get_version_info(); return "%d.%d%s-%s"%[v.major,v.minor,".%d"%v.patch if v.patch>0 else "",v.status]
static func newer(a:String,b:String)->bool: # a moi hon b
	var x:=a.split("."); var y:=b.split(".")
	for i in maxi(x.size(),y.size()):
		var p:=int(x[i]) if i<x.size() else 0; var q:=int(y[i]) if i<y.size() else 0
		if p!=q: return p>q
	return false
static func moi(e:String)->String: return e.get_basename()+".moi"
static func cu(e:String)->String: return e.get_basename()+".cu"
static func cut(e:String)->int: # do dai phan engine trong file .exe da dong goi, -1 neu dang chay tu ma nguon
	return duoi(e) if e.to_lower().ends_with(".exe") else -1
static func duoi(e:String)->int:
	var f:=FileAccess.open(e,FileAccess.READ); if f==null: return -1
	var L:=f.get_length(); f.seek(L-12); var s:=f.get_64(); if f.get_buffer(4).get_string_from_ascii()!="GDPC" or s<=0 or s>L-12: return -1
	f.seek(L-12-s); return L-12-s if f.get_buffer(4).get_string_from_ascii()=="GDPC" else -1
static func swap()->bool: # doi file roi mo ban moi. Windows cho doi ten file .exe dang chay
	var e:=OS.get_executable_path(); var m:=moi(e); if not FileAccess.file_exists(m): return false
	var j=JSON.parse_string(FileAccess.get_file_as_string(GHI)) if FileAccess.file_exists(GHI) else null; var f:=FileAccess.open(m,FileAccess.READ); var L:=f.get_length() if f else -1; f=null
	DirAccess.remove_absolute(GHI) # chi thu mot lan, hong thi thoi, khong lap vo han
	if not j is Dictionary or not newer(str(j.get("ver","")),N) or int(j.get("size",0))!=L: DirAccess.remove_absolute(m); return false
	DirAccess.remove_absolute(cu(e))
	if DirAccess.rename_absolute(e,cu(e))!=OK: return false
	if DirAccess.rename_absolute(m,e)!=OK: DirAccess.rename_absolute(cu(e),e); return false
	if OS.create_process(e,OS.get_cmdline_args()+OS.get_environment("SALIENT_ARG").split(" ",false))<0: DirAccess.rename_absolute(e,m); DirAccess.rename_absolute(cu(e),e); return false
	return true
static func start(g:Node)->bool: # goi dau tien khi mo game. true: ban moi dang duoc mo, thoat ngay
	if hoi_ or OS.has_feature("web"): return false
	hoi_=true; var e:=OS.get_executable_path(); if cut(e)<0: return false
	if swap(): return true
	var n:=Upd.new(); n.name="Upd"; n.process_mode=Node.PROCESS_MODE_ALWAYS; live=n; g.get_tree().root.add_child.call_deferred(n); return false
func _ready()->void:
	get_tree().create_timer(5).timeout.connect(func(): DirAccess.remove_absolute(cu(OS.get_executable_path()))) # luc nay ban cu da thoat han
	get_tree().create_timer(3).timeout.connect(ask) # doi menu nap xong, neu khong thi het gio oan
func ask()->void:
	err=""; h=HTTPRequest.new(); h.timeout=30; h.body_size_limit=65536; add_child(h); h.request_completed.connect(_info)
	if h.request(src()+"ban.json")!=OK: _info(1,0,[],PackedByteArray())
func _info(r:int,c:int,_h,b:PackedByteArray)->void:
	h.queue_free(); h=null; if r!=0 or c!=200: _lai(r,c); return
	var j=JSON.parse_string(b.get_string_from_utf8()); if not j is Dictionary or not newer(str(j.get("ver","")),N): print("cap nhat: dang dung ban moi nhat"); return
	info=j; ver=str(j.ver).left(12); print("cap nhat: co ban ",ver)
	if str(j.get("eng",""))!=eng(): st="tay"; return
	st="co"; if Cfg.v.upd: get_()
func _lai(r:int,c:int)->void: # mat mang thi im lang choi tiep, thu lai vai lan
	print("cap nhat: khong hoi duoc (",r,", ",c,")"); lan+=1; if lan<4: get_tree().create_timer(30*lan).timeout.connect(ask)
func get_()->void:
	if st!="co" and st!="loi": return
	st="tai"; h=HTTPRequest.new(); h.use_threads=true; h.download_file=TAM; add_child(h); h.request_completed.connect(_got)
	if h.request(src()+"Salient.pck")!=OK: _got(1,0,[],PackedByteArray())
func part()->float: return clampf(float(h.get_downloaded_bytes())/maxf(1,float(info.get("size",1))),0,1) if h else 0.0
func _got(r:int,c:int,_h,_b)->void:
	h.queue_free(); h=null; if r!=0 or c!=200: _fail("Tải bản mới bị ngắt giữa chừng"); return
	st="ghep"; th=Thread.new(); th.start(_join)
func _join()->void: # chay o luong rieng: kiem ma bam, ghep engine + goi moi
	var e:=OS.get_executable_path(); var n:=cut(e); var m:=moi(e); var bad:=""; var a:=FileAccess.open(e,FileAccess.READ); var p:=FileAccess.open(TAM,FileAccess.READ); var L:=p.get_length() if p else 0
	if p==null or FileAccess.get_sha256(TAM)!=str(info.get("sha256","")).to_lower() or p.get_buffer(4).get_string_from_ascii()!="GDPC": bad="Bản mới tải về bị lỗi"
	else:
		var o:=FileAccess.open(m,FileAccess.WRITE)
		if o==null: bad="Không ghi được vào thư mục game"
		else:
			p.seek(0); var ok:=true; const K:=4194304
			var left:=n; while left>0 and ok: ok=o.store_buffer(a.get_buffer(mini(K,left))); left-=K
			left=L; while left>0 and ok: ok=o.store_buffer(p.get_buffer(mini(K,left))); left-=K
			ok=ok and o.store_64(L) and o.store_buffer("GDPC".to_ascii_buffer()); o.close(); o=null
			if not ok or duoi(m)!=n: bad="Không đủ chỗ trống trên ổ đĩa"; DirAccess.remove_absolute(m)
			else:
				var g:=FileAccess.open(GHI,FileAccess.WRITE)
				if g: g.store_string(JSON.stringify({ver=ver,size=n+L+12})); g.close()
	a=null; p=null; DirAccess.remove_absolute(TAM); _done.call_deferred(bad)
func _done(bad:String)->void:
	th.wait_to_finish(); th=null; if bad!="": _fail(bad); return
	st="xong"; print("cap nhat: ban ",ver," da san sang")
func _fail(s:String)->void: st="loi"; err=s; print("cap nhat loi: ",s)
func _exit_tree()->void: if th: th.wait_to_finish()
static func click(g:Node)->void: # nut o menu
	match st:
		"co","loi": live.get_()
		"tay": OS.shell_open(TRANG)
		"xong": if swap(): g.get_tree().quit()
