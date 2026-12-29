class_name Net extends Node
# Choi mang 2 nguoi. May chu tinh toan bo tran; may khach chi ve lai va gui lenh.
const PORT:=24555; const VER:=9; const HZ:=12.0
static var live=null; static var note:=""; static var coop:=true; static var camp:=false; static var lvl:=1 # coop: hai nguoi chong hai may, map la "hai0".."hai3" theo do kho
static func mkey(k:String)->String: return ("cd%d"%Cdich.sel if camp else "hai%d"%lvl) if coop else k
static func okmap(m:String)->bool: return m in Biome.ORDER or m in ["hai0","hai1","hai2","hai3"] or m.length()==3 and Cdich.on(m) and m[2].is_valid_int()
static func mname(m:String)->String: return "Chiến dịch hai người" if Cdich.on(m) else "2 người chống 2 máy" if m.begins_with("hai") else str(Biome.NAME.get(m,""))
var iam_name:=""
func co()->bool: return map.begins_with("hai") or Cdich.on(map)
func cs()->int: return 2 if co() else 1 # ghe cua may khach
var host:=false; var peer=null; var rel:=false; var pname:=""; var inlob:=false; var map:="bang"; var code:=""; var rkey:=""; var url:=""; var want:=false; var w=null; var s:Sim; var ready_:=false; var st:=0.0; var sl:=0.0; var ku:={}; var kv:={}; var kw:={}; var um:={}; var vm:={}; var cn:=[]; var left:=false; var quota:=60.0; var bytes:=0; var other:=0; var got:=0; var seqn:=0; var lastq:=-1
var hist:=[]; var first:={}; var wait:=0.0; var rt:=0.0; var ct:=0.0; var linked:=false; var quiet_t:=0.0; var buf:=PackedByteArray(); var srv:PacketPeerUDP; var ip_:=""; var po:=PORT; var closed:=false; var rejoin:=0; var hb:=0.0
func log_(m:String)->void: if OS.get_environment("AUTO")=="net": print("%.0fs mang: "%(Time.get_ticks_msec()/1000.0),m)
@rpc("any_peer","call_remote","unreliable") func beat()->void: quiet_t=0
const WAIT:=120.0; const CH:=1000 # goi nho hon MTU 1280 cua Tailscale
static var back:=false; static var rooms:={}; static var scan:PacketPeerUDP; static var scan_t:=0.0
# ---------- dia chi: moi loai VPN kieu LAN va mang LAN that
static func label(ip:String,nm:String)->String:
	var a:=ip.split("."); if a.size()!=4: return ""
	var x:=int(a[0]); var y:=int(a[1]); var n:=nm.to_lower()
	for k in ["vethernet","virtualbox","vmware","wsl","docker"]: if k in n: return ""
	if x==127 or x==169 or x==0: return ""
	if "zerotier" in n: return "ZeroTier"
	if "radmin" in n or x==26: return "Radmin VPN"
	if "hamachi" in n or x==25: return "Hamachi"
	if "tailscale" in n or (x==100 and y>=64 and y<128): return "Tailscale"
	if ip.begins_with("192.168.137."): return "điểm phát Wi-Fi"
	if x==10 or (x==192 and y==168) or (x==172 and y>15 and y<32): return "mạng LAN"
	return nm.left(18)
static func addrs()->Array: # [[ip,nhan]], VPN dung truoc
	var o:=[]
	for i in IP.get_local_interfaces():
		for a in i.addresses:
			if ":" in a: continue
			var l:=label(a,i.friendly); if l!="": o.append([a,l])
	o.sort_custom(func(a,b): return rank(a[1])<rank(b[1])); return o
static func rank(l:String)->int: return 0 if l=="mạng LAN" else (1 if l in ["Tailscale","Radmin VPN","ZeroTier","Hamachi"] else 2)
static func parse(s:String)->Array: # "ip", "ip:cong", chap nhan ten may
	var x:=s.strip_edges(); var k:=PORT
	if x.count(":")==1: var q:=x.split(":"); x=q[0].strip_edges(); if not q[1].strip_edges().is_valid_int(): return []
	if s.count(":")==1: k=int(s.split(":")[1])
	if x=="" or " " in x or ":" in x or k<1 or k>65535: return []
	return [x,k]
# ---------- may chu web: mot dia chi cho ca trinh duyet va app
const AB:="ACDEFGHJKMNPQRTUVWXY34679"
static var lob:WebSocketPeer; static var wrooms:=[]; static var lobT:=0.0; static var lobU:=""; static var lobQ:=0.0; static var lobP:=-1; static var ask:="" # ask: ma phong lay tu duong dan
static func web()->bool: return OS.has_feature("web")
static func enet(): return ClassDB.instantiate("ENetMultiplayerPeer") if ClassDB.class_exists("ENetMultiplayerPeer") else null
static func wsurl(s:String)->String: # "ten.mien", "https://ten/?phong=X", "1.2.3.4:20123" -> dia chi ws
	var x:=s.strip_edges(); if x=="": return ""
	var sec:=not x.begins_with("http://") and not x.begins_with("ws://"); var had:="://" in x; if had: x=x.split("://",true,1)[1]
	x=x.split("/")[0].split("?")[0].to_lower(); if x=="" or " " in x or x.count(":")>1: return ""
	if not had: sec=not (x.begins_with("localhost") or x.split(":")[0].is_valid_ip_address())
	return ("wss://" if sec else "ws://")+x+"/ws"
static func home_url()->String: # duong dan de gui ban be
	var u:=wsurl(Cfg.v.sv); return u.trim_suffix("/ws").replace("wss://","https://").replace("ws://","http://") if u!="" else ""
static func link(c:String)->String: return home_url()+"/?phong="+c
static func find_code(s:String)->String: # nhan ma phong hoac ca duong dan
	var x:=s.strip_edges(); if "phong=" in x: x=x.split("phong=")[1].split("&")[0]
	x=x.to_upper().replace(" ","").replace("-",""); if x.length()!=5: return ""
	for c in x: if not c in AB: return ""
	return x
static func boot_web()->void: # tren trinh duyet: may chu la chinh trang dang mo
	if not web(): return
	Cfg.v.sv=str(JavaScriptBridge.eval("location.origin",true)); ask=find_code("phong="+str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('phong')||''",true)))
static func peek()->void: # hoi danh sach phong tren may chu web
	var u:=wsurl(Cfg.v.sv); var now:=Time.get_ticks_msec()/1000.0
	if u!=lobU: unpeek(); lobU=u; lobT=0
	if u=="": return
	if lob==null:
		if now<lobT: return
		lob=WebSocketPeer.new(); lobT=now+4; lobQ=0; if lob.connect_to_url(u)!=OK: lob=null; return
	lob.poll(); var s:=lob.get_ready_state()
	if s==WebSocketPeer.STATE_CLOSED: lob=null; lobP=-1; wrooms=[]; return
	if s!=WebSocketPeer.STATE_OPEN: return
	if now>lobQ: lobQ=now+2; lob.send_text(JSON.stringify({t="p",k=Time.get_ticks_msec()})); lob.send_text('{"t":"list"}')
	while lob.get_available_packet_count()>0:
		var j=JSON.parse_string(lob.get_packet().get_string_from_utf8()); if not j is Dictionary: continue
		if j.get("t")=="p": lobP=Time.get_ticks_msec()-int(j.get("k",0))
		if j.get("t")=="rooms" and j.get("l") is Array: wrooms=j.l.filter(func(q): return q is Dictionary and q.has("c"))
static func unpeek()->void:
	if lob: lob.close(); lob=null
	lobP=-1; wrooms=[]; lobU=""
# ---------- tim phong: khach hoi quang ba, chu tra loi
static func look()->void: # goi moi khung khi dang o trang choi mang
	peek(); if web(): return
	var now:=Time.get_ticks_msec()/1000.0
	if scan==null: scan=PacketPeerUDP.new(); scan.set_broadcast_enabled(true)
	if now>scan_t:
		scan_t=now+2.0; var d:={}
		if OS.has_environment("NETBIND"): d["127.0.0.1"]=1
		else:
			d["255.255.255.255"]=1
			for a in addrs(): var q:PackedStringArray=a[0].split("."); d["26.255.255.255" if a[1]=="Radmin VPN" else "%s.%s.%s.255"%[q[0],q[1],q[2]]]=1
		for ip in d: if scan.set_dest_address(ip,PORT+1)==OK: scan.put_packet("VDB?".to_utf8_buffer())
	for i in 20:
		if scan.get_available_packet_count()<=0: break
		var b:=scan.get_packet(); if b.size()>=5 and b.slice(0,4).get_string_from_ascii()=="VDB!": var x:=b.slice(5).get_string_from_utf8().split("|"); rooms[scan.get_packet_ip()]=[now,b[4],x[0] if okmap(x[0]) else "",x[1].left(20) if x.size()>1 else ""]
	for k in rooms.keys(): if now-rooms[k][0]>6: rooms.erase(k)
static func unlook()->void:
	unpeek()
	if scan: scan.close(); scan=null
	rooms.clear()
func reply()->void:
	if srv==null: return
	for i in 20:
		if srv.get_available_packet_count()<=0: return
		var b:=srv.get_packet(); if b.get_string_from_ascii()=="VDB?" and other==0: srv.set_dest_address(srv.get_packet_ip(),srv.get_packet_port()); srv.put_packet("VDB!".to_utf8_buffer()+PackedByteArray([VER])+(map+"|"+str(Cfg.v.name)).to_utf8_buffer())
static func act(g,k:String)->void: # host: mang LAN/VPN, hostw: may chu web, join: theo o nhap
	if live: live.bye(); live.close()
	if k=="stop": note=""; return
	var n:=Net.new(); n.name="Net"; n.process_mode=Node.PROCESS_MODE_ALWAYS; n.map=mkey(g.mapk); g.get_tree().root.add_child(n); var a:String=Cfg.v.ip; var c:=find_code(a)
	if k=="join" and c!="":
		if "://" in a: Cfg.v.sv=a.split("?")[0]
		n.rel=true; n.code=c
	if k=="hostw": n.rel=true
	if n.rel: n.url=wsurl(Cfg.v.sv); if n.url=="": n.close(); note="Hãy nhập địa chỉ máy chủ web trước."; return
	if web() and not n.rel: n.close(); note="Mã phòng gồm 5 chữ hoặc số. Hãy kiểm tra lại."; return
	var e:int=n.open(k!="join",a)
	if e!=OK: n.close(); note="Không mở được phòng: cổng %d đang bận. Có thể game đang mở ở cửa sổ khác."%PORT if k=="host" else ("Không gọi được máy chủ web." if n.rel else "Hãy nhập mã phòng 5 ký tự, đường dẫn, hoặc địa chỉ như 100.101.102.103"); return
	live=n; Cfg.save(); unlook(); note="" if k!="join" else "Đang vào phòng %s..."%(c if n.rel else a)
func open(h:bool,ip:String)->int:
	host=h; multiplayer.server_relay=false
	multiplayer.peer_connected.connect(_join); multiplayer.peer_disconnected.connect(_left); multiplayer.server_disconnected.connect(_left.bind(1)); multiplayer.connection_failed.connect(func(): ct=minf(ct,1.0))
	if not h:
		ip_=code; rt=45.0 if rel else 20.0
		if not rel: var a:=parse(ip); if a.is_empty(): return ERR_INVALID_PARAMETER
		if not rel: var a:=parse(ip); ip_=a[0]; po=a[1]
		return dial()
	if rel: return dial()
	peer=enet(); if peer==null: return FAILED
	var bi:=OS.get_environment("NETBIND") if OS.has_environment("NETBIND") else "*"; if bi!="*": peer.set_bind_ip(bi)
	var e:int=peer.create_server(PORT,4); if e!=OK: return e
	multiplayer.multiplayer_peer=peer; srv=PacketPeerUDP.new(); if srv.bind(PORT+1,bi)!=OK: srv=null # khong tim thay phong tu dong, van vao bang dia chi duoc
	return OK
func dial()->int:
	if peer: multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new(); peer.close()
	ct=14.0 if rel else 5.0; log_("goi"); var e:int
	if rel: peer=Relay.new(); e=peer.start(url,host,code,rkey,{ver=VER,name=Cfg.v.name,map=map,pub=Cfg.v.pub})
	else:
		peer=enet(); if peer==null: return FAILED
		e=peer.create_client(ip_,po)
	if e!=OK: return e
	multiplayer.multiplayer_peer=peer; return OK
func fl()->void: if peer and not rel and peer.host: peer.host.flush()
func client()->bool: return not host
func bye()->void: # bao cho ben kia biet la roi han, khong phai rot mang
	if closed or not linked or peer==null or other==0: return
	rpc_id(other,"gone"); linked=false; fl(); if rel and not host: peer.leave()
func close()->void:
	if closed: return
	closed=true; linked=false
	if peer: multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new(); peer.close(); peer=null
	if srv: srv.close(); srv=null
	if live==self: live=null
	if get_parent(): get_parent().remove_child.call_deferred(self)
	name="Net_cu"; queue_free()
func _notification(k:int)->void: if k==NOTIFICATION_WM_CLOSE_REQUEST: bye()
func _join(id:int)->void:
	if closed or (not host and id!=1): return
	if other!=0: return
	log_("noi %d"%id); other=id; linked=true; quiet_t=0.0; var q=null if rel else peer.get_peer(id); if q: q.set_timeout(64,12000,20000) # VPN hay khung vai giay
	if host: peer.refuse_new_connections=true; 
	if host:
		cdset()
		if s==null: rpc_id(id,"hey",VER,Cfg.v.name,map)
		else: rpc_id(id,"hello",VER,map)
# ---------- phong cho: hai ben thay ten nhau, chu phong chon ban do roi bam bat dau
@rpc("authority","call_remote","reliable") func hey(v:int,n:String,m:String)->void:
	if v!=VER: fail("Hai máy dùng phiên bản game khác nhau. Hãy dùng chung một bản."); return
	if s!=null: return
	inlob=true; pname=n.left(20); set_map(m); note=""; rpc_id(1,"iam",Cfg.v.name)
@rpc("any_peer","call_remote","reliable") func iam(n:String)->void: if host: pname=n.left(20); inlob=true; note=""
@rpc("authority","call_remote","reliable") func set_map(m:String)->void: if okmap(m): map=m
func cdset()->void: if host and other and co(): rpc_id(other,"cdst",Cdich.S(),Cdich.rep)
@rpc("authority","call_remote","reliable") func cdst(d:Dictionary,r:Dictionary)->void:
	if host or not Cdich.good(d): return
	Cdich.far=d; Cdich.rep=r if r.get("up") is Array and r.get("lost") is Array and r.up.size()==2 and r.lost.size()==2 else {}
func tolob()->void: # het tran, ca phong quay ve ban do chien dich
	if not host: return
	if linked and other: cdset(); rpc_id(other,"lobby_")
	Cdich.fix(); map=mkey("") if camp or Cdich.on(map) else map; if Cdich.on(map): map="cd%d"%Cdich.sel
	_home(); if other==0: inlob=false; pname=""; peer.refuse_new_connections=false
	elif Cdich.on(map): rpc_id(other,"set_map",map)
@rpc("authority","call_remote","reliable") func lobby_()->void: if not host: inlob=true; _home()
func _home()->void:
	s=null; w=null; ready_=false; left=false; want=false; rejoin=0; quiet_t=0; wait=0; lastq=-1; buf.clear(); hist.clear(); first.clear(); back=true; get_tree().current_scene.go({})
func pick(m:String)->void:
	if Cdich.on(m): cdset()
	set_map(m); if host and other and s==null: rpc_id(other,"set_map",map)
	if host and rel: peer.ctl({t="info",map=map,pub=Cfg.v.pub})
@rpc("any_peer","call_remote","reliable") func again()->void: if host: want=true
func begin_()->void: # chu phong bat dau hoac dau lai
	if not host or not linked or other==0: return
	s=null; w=null; ready_=false; left=false; want=false; rejoin=0; quiet_t=0; wait=0; hist.clear(); first.clear(); cdset(); rpc_id(other,"hello",VER,map); _go()
func _left(id:int)->void:
	if closed or left or id!=other: return
	log_("rot"); linked=false; other=0
	if host and co() and s and is_instance_valid(s) and s.over<0: # ban roi: tran cu tiep, may giu quan thay, phong van mo cho ho quay lai
		ready_=false; peer.refuse_new_connections=false; rejoin=maxi(1,rejoin); stand_in()
	elif host:
		ready_=false; inlob=false; pname=""; wait=WAIT; peer.refuse_new_connections=false; if s and s.over>=0: left=true
	elif s==null or not is_instance_valid(s): ct=1.0
	elif s.over>=0: left=true
	else: rt=90.0; ct=.5
@rpc("any_peer","call_remote","reliable") func gone()->void:
	if closed or left: return
	if co() and s and is_instance_valid(s) and s.over<0:
		if host: stand_in()
		else: fail("Chủ phòng đã rời, trận đấu kết thúc.")
		return
	left=true; linked=false
	if s and is_instance_valid(s) and s.over<0: s.over=s.me; s.say("Đối phương đã rời trận",null,Color(1,.7,.4))
func stand_in()->void:
	if w==null or w.s.ais.any(func(a): return a.n==2): return
	w.buddy(true); s.say("%s đã rời trận. Máy tạm giữ quân thay, phòng vẫn mở."%w.mate(),null,Color(1,.75,.4)); log_("may giu quan thay")
func fail(m:String)->void: note=m; var g=get_tree().current_scene; var inm:bool=s!=null; close(); if inm: back=true; g.go({})
func _go()->void: get_tree().current_scene.go({mode="net",map=map})
@rpc("authority","call_remote","reliable") func hello(v:int,m:String)->void:
	if v!=VER: fail("Hai máy dùng phiên bản game khác nhau. Hãy dùng chung một bản."); return
	set_map(m); s=null; w=null; left=false; want=false; ready_=false; buf.clear(); lastq=-1; quiet_t=0.0; _go()
func ping()->int:
	if rel: return peer.rtt if peer and linked else -1
	var q=peer.get_peer(other) if peer and linked and other else null; return int(q.get_statistic(3)) if q else -1
func status()->String: # dong bao tren man hinh; rong khi moi thu on
	if left or s==null or s.over>=0: return ""
	if host and co() and rejoin>0: return "" if ready_ else ("Đồng đội đang vào lại trận..." if linked else "Đồng đội mất kết nối. Máy đang giữ quân thay.")
	if host: return "" if ready_ else ("Đối phương đang vào trận..." if linked or wait<=0 else "Đối phương mất kết nối. Trận tạm dừng, chờ họ quay lại: %d giây"%ceil(wait))
	if not linked: return "Mất kết nối. Đang tự nối lại: %d giây"%ceil(rt)
	return "Mạng đang khựng, chờ dữ liệu từ máy chủ..." if quiet_t>2.5 else ""
func begin(war)->void: # goi tu War.start khi canh tran da dung xong
	w=war; s=war.s; cn=SoldierMesh.clips.keys(); ku={}; kv={}; kw={}; um={}; vm={}
	if host:
		s.rec=true; s.fx.rec=true; s.netq.clear(); hist.clear(); for i in s.works.items: kw[i.id]=1; first[i.id]=1
	else: s.puppet=true; rpc_id(1,"im_ready",hash_())
func hash_()->int:
	var h:=0; for p in s.town.props: h=hash([h,p.k,snappedf(p.p.x,.01),snappedf(p.p.z,.01)])
	return hash([h,s.town.trees.size(),s.town.blds.size()])
@rpc("any_peer","call_remote","reliable") func im_ready(h:int)->void:
	if not host: return
	log_("ban do %s"%(h==hash_()))
	if h!=hash_(): s.say("Bản đồ hai máy khác nhau, hãy cập nhật cùng phiên bản",null,Color(1,.4,.3)); return
	if co(): w.buddy(false)
	if rejoin>0: resend()
	rejoin+=1; ready_=true; wait=0; quiet_t=0; log_("khach san sang lan %d"%rejoin); s.say("Đồng đội đã vào trận" if co() else "Người chơi kia đã vào trận",null,Color(.6,.9,.6))
func resend()->void: # khach vao lai: dung lai toan bo the gioi tu dau
	ku.clear(); kv.clear(); kw=first.duplicate(); var o:=[]
	for i in s.works.items: if i.done and not first.has(i.id): o.append(["wd",i.id])
	s.netq=o+hist.duplicate(); hist.clear(); st=0; sl=0
func keep(e:Array)->void: # nhung thay doi vinh vien cua ban do
	match e[0]:
		"bp","bd","bf","pk","tf","fo","wx": hist.append(e)
		"x": if e[1].y<1.8: hist.append(["cr",e[1],e[2]])
func big(k:String,b:PackedByteArray)->void: # chia nho, may khach rap lai
	b=b.compress(FileAccess.COMPRESSION_DEFLATE); bytes+=b.size()
	for i in range(0,b.size(),CH): rpc_id(other,"part",k,b.slice(i,i+CH),i+CH>=b.size()); fl()
@rpc("authority","call_remote","reliable") func part(k:String,b:PackedByteArray,end:bool)->void:
	if host: return
	quiet_t=0; got+=b.size(); buf.append_array(b); if not end: return
	var x:=buf.decompress_dynamic(1<<22,FileAccess.COMPRESSION_DEFLATE); buf=PackedByteArray(); if x.is_empty(): return
	if k=="ev": events(x)
	else: info(x)
# ---------- lenh: khach -> chu
func send(c:Array)->void: if peer and other: rpc_id(1,"order",c)
@rpc("any_peer","call_remote","reliable") func order(c:Array)->void:
	if not host or s==null or s.over>=0 or not legit(c): return
	quota-=1; if quota<0: return
	if not w.run(cs(),c): s.netq.append(["m","Chưa đủ điểm hoặc đã đủ quân" if c[0]=="buy" else "Không thực hiện được lệnh",null,Color(1,.6,.4),10+cs()])
static func legit(c:Array)->bool: # chi nhan dung dang lenh, dung kieu, so huu han
	var F:={move="LPBIP",atk="LSI",raze="LI",board="LI",unload="L",stop="L",hold="LB",retreat="L",fire="LP",buy="S",build="SPPL",ping="P",gift="",tw="SP"}
	if c.is_empty() or not c[0] is String or not F.has(c[0]): return false
	var f:String=F[c[0]]; if c.size()!=f.length()+1: return false
	for i in f.length():
		var x=c[i+1]
		match f[i]:
			"L":
				if not x is Array or x.size()>80: return false
				for e in x: if not e is Array or e.size()!=2 or not e[0] is bool or not e[1] is int: return false
			"P": if not x is Vector3 or not x.is_finite() or x.length()>400: return false
			"B": if not x is bool: return false
			"I": if not x is int: return false
			"S": if not x is String or x.length()>12: return false
	if c[0]=="buy" and not Sim.KIND.has(c[1]): return false
	return true
# ---------- vong lap
func _process(d:float)->void:
	if closed: return
	if d>.4: log_("khung %.1fs"%d)
	d=minf(d,.25); quiet_t+=d; reply()
	if linked and other and not left and s!=null and is_instance_valid(s) and s.over<0:
		if not host: hb-=d; if hb<=0: hb=1.0; rpc_id(1,"beat")
		if quiet_t>8 and (ready_ or not host and lastq>=0):
			log_("im lang, cat"); var o:=other; _left(o)
			if host: multiplayer.disconnect_peer(o)
			else: peer.close()
			return
	if rel and peer:
		if peer.code!="": code=peer.code
		if peer.key!="": rkey=peer.key
		if peer.err!="" and not linked and (host or s==null or peer.err in ["khong","ban"]) and peer.err!="mang" and peer.err!="roi":
			fail({khong="Không có phòng %s. Phòng có thể đã đóng."%code,ban="Hai máy dùng phiên bản game khác nhau. Hãy tải lại trang hoặc cập nhật game.",day="Phòng %s đã đủ người."%code,vang="Chủ phòng đang mất mạng. Thử lại sau vài giây.",dong="Máy chủ đang đầy phòng. Thử lại sau."}.get(peer.err,"Máy chủ từ chối.")); return
		if host and peer.err=="mang" and code=="": fail("Không gọi được máy chủ web. Kiểm tra địa chỉ máy chủ và mạng."); return
	if not host and not linked and not left:
		ct-=d; rt-=d
		if rt<=0 and rel: fail("Không vào được phòng %s. Kiểm tra mạng rồi thử lại."%code); return
		if rt<=0: fail("Không kết nối được tới %s.\nKiểm tra: hai máy cùng bật VPN, địa chỉ đúng, chủ phòng đã bấm Tạo phòng\nvà đã cho phép game qua tường lửa Windows."%ip_ if s==null else "Mất kết nối với chủ phòng. Bấm Vào phòng để thử vào lại trận."); return
		if ct<=0: dial()
	if w==null or not is_instance_valid(s) or left: return
	if host and not linked and wait>0 and s.over<0 and not co():
		wait-=d; if wait<=0: left=true; s.over=s.me; s.say("Đối phương không quay lại",null,Color(1,.7,.4)); return
	quota=minf(60,quota+d*30)
	if not host: return
	s.process_mode=Node.PROCESS_MODE_PAUSABLE if ready_ or co() and rejoin>0 else Node.PROCESS_MODE_DISABLED
	if not ready_ or not linked:
		for e in s.netq: keep(e)
		s.netq.clear(); return
	var ev:=[]
	for q in s.squads: for u in q.m:
		if not ku.has(u.id): ku[u.id]=0; ev.append(["nu",u.id,q.id,q.seat,q.kind,q.name,u.w,u.pos,q.sk])
		if u.st==Unit.DEAD and ku[u.id]==0: ku[u.id]=1; ev.append(["ud",u.id,u.clip,u.pos,u.yaw])
	for i in s.works.items: if not kw.has(i.id): kw[i.id]=1; ev.append(["wa",i.id,i.seat,i.k,i.p,i.yaw])
	for e in s.netq: keep(e)
	ev.append_array(s.netq); s.netq.clear()
	for v in s.vehs: if not kv.has(v.id): kv[v.id]=1; ev.append(["nv",v.id,v.seat,v.kind,v.name,v.pos,v.nest.id if v.nest else -1,v.auto,v.sk]); if v.dead: ev.append(["vk",v.id])
	if ev.size()>0: big("ev",var_to_bytes(ev))
	st-=d; sl-=d
	if st<=0:
		st=1/HZ; var L:=s.units.filter(func(u): return u.st!=Unit.DEAD); var V:=s.vehs.filter(func(v): return not v.dead)
		for i in range(0,maxi(1,L.size()),65): _snap(L.slice(i,i+65),[])
		for i in range(0,V.size(),42): _snap([],V.slice(i,i+42))
	if sl<=0: sl=.4; big("in",var_to_bytes(slow()))
func _snap(L:Array,V:Array)->void: seqn+=1; var b:=snap(L,V); bytes+=b.size(); rpc_id(other,"state",b); fl()
func snap(L:Array,V:Array)->PackedByteArray:
	var b:=StreamPeerBuffer.new(); b.put_u32(seqn); b.put_float(s.time); b.put_u16(L.size())
	for u in L:
		b.put_u16(u.id); b.put_16(int(u.pos.x*200)); b.put_16(int(u.pos.y*200)); b.put_16(int(u.pos.z*200)); b.put_u8(int(fposmod(u.yaw,TAU)/TAU*255)); b.put_u8(cn.find(u.clip)); b.put_u8(clampi(int(u.hp*2),0,255))
		b.put_u8(u.st|int(u.seen>0)<<2|int(u.prone)<<3|int(u.act>0 and u.acta=="dig")<<4|int(u.supp>.6)<<5); b.put_u8(u.fl); b.put_8(int(u.dip*100))
	b.put_u16(V.size())
	for v in V:
		b.put_u16(v.id); b.put_16(int(v.pos.x*200)); b.put_16(int(v.pos.y*200)); b.put_16(int(v.pos.z*200)); b.put_u16(int(fposmod(v.yaw,TAU)/TAU*65535)); b.put_u16(int(fposmod(v.tyaw,TAU)/TAU*65535)); b.put_u16(int(clampf(v.hp/v.mhp,0,1)*65535)); b.put_u8(int(clampf(v.rec,0,1)*255)); b.put_u8(int(minf(v.sp,25)*10)); b.put_u8(int(v.seen>0)|int(v.crewed)<<1|int(v.hold_fire)<<2)
	return b.data_array
func slow()->Dictionary: # tin cham, chi phan cua phe khach
	var o:={t=s.time,k=s.tickets,p=s.pts,l=s.lost,s=s.stat,o=s.over,f=s.town.flags.map(func(f): return f.prog),q=[],v=[],w=[],b=[]}; for a in s.ais: o.b.append_array(a.bars)
	for q in s.squads: if q.seat==cs() and not q.living().is_empty(): o.q.append([q.id,q.order,q.hold_fire,q.ride.id if q.ride else -1,q.alive().map(func(u): return [u.id,u.why,u.mags,u.rock,u.path[-1] if u.pi<u.path.size() else null])])
	for v in s.vehs: if v.seat==cs() and not v.dead: o.v.append([v.id,v.why,v.ammo,v.order,v.gp,v.path[-1] if v.pi<v.path.size() else null,v.cargo.map(func(q): return q.id)])
	for i in s.works.items: if not i.done or i.hp<i.mhp: o.w.append([i.id,i.prog,i.hp])
	if w.M.size()>0: o.m=[w.done,w.step,w.wave,w.bad,w.hold,w.kills,w.t0,w.tw.x.ab,w.tw.x.awake,w.tw.x.get("dem",0.0),Biome.P.get("g1")]
	return o
# ---------- phia khach
func ok_()->bool: return not host and w!=null and is_instance_valid(s)
@rpc("authority","call_remote","unreliable_ordered") func state(b:PackedByteArray)->void:
	if not ok_(): return
	quiet_t=0; got+=b.size(); var r:=StreamPeerBuffer.new(); r.data_array=b; var q:=r.get_u32(); if q<=lastq: return
	lastq=q; s.time=lerpf(s.time,r.get_float(),.2) if s.time>1 else r.get_float()
	for k in r.get_u16():
		var u=um.get(r.get_u16()); var p:=Vector3(r.get_16(),r.get_16(),r.get_16())/200.0; var y:=r.get_u8()/255.0*TAU; var c:=r.get_u8(); var hp:=r.get_u8()/2.0; var f:=r.get_u8(); var fl:=r.get_u8(); var dip:=r.get_8()/100.0
		if u==null or u.st==Unit.DEAD: continue
		var o:int=u.st; if u.np==Vector3.INF or u.np.distance_to(p)>8: u.pos=p; u.yaw=y
		u.np=p; u.tyaw=y; u.st=f&3; u.seen=1.0 if f&4 else -1.0; u.prone=f&8!=0; u.act=.5 if f&16 else 0.0; u.acta="dig" if f&16 else ""; u.supp=.8 if f&32 else 0.0; u.fl=fl; u.dip=dip; u.bld=s.town.bld_at(p) if u.st!=Unit.RIDE else null
		if c<cn.size() and u.clip!=cn[c]: u.play(cn[c])
		if hp<u.hp-1 and u.st!=Unit.RIDE: s.ground.blood(p,.35); if o==Unit.ALIVE and u.st==Unit.DOWN: s.ground.blood(p,.8); s.fx.puff(p+Vector3(0,1,0),.55,Color(.42,.05,.04,.8),.45,Vector3(0,.3,0),.3)
		u.hp=hp
	for k in r.get_u16():
		var v=vm.get(r.get_u16()); var p:=Vector3(r.get_16(),r.get_16(),r.get_16())/200.0; var y:=r.get_u16()/65535.0*TAU; var ty:=r.get_u16()/65535.0*TAU; var hp:=r.get_u16()/65535.0; var rec:=r.get_u8()/255.0; var sp:=r.get_u8()/10.0; var f:=r.get_u8()
		if v==null or v.dead: continue
		if v.np==Vector3.INF or v.np.distance_to(p)>12: v.pos=p; v.yaw=y; v.tyaw=ty
		if hp<v.hp/v.mhp-.01: s.fx.flash(p+Vector3(0,1.5,0),1.6,Color(2.2,1.1,.3),.12); if hp<v.hp/v.mhp-.05: s.fx.spark(p+Vector3(0,1.6,0),26,10)
		v.np=p; v.ny=y; v.nt=ty; v.hp=hp*v.mhp; v.rec=maxf(rec,v.rec) if rec>.9 else rec; v.sp=sp; v.seen=1.0 if f&1 else -1.0; v.crewed=f&2!=0; v.hold_fire=f&4!=0
func info(b:PackedByteArray)->void:
	if not ok_(): return
	var o:Dictionary=bytes_to_var(b); s.tickets=o.k; s.pts=o.p; s.lost=o.l; s.stat=o.s; if o.o>=0 and s.over<0: s.fx.ui("radio",0)
	s.over=o.o; s.nbars=o.b
	if o.has("m") and w.tw: var m:Array=o.m; w.done=m[0]; w.step=m[1]; w.wave=m[2]; w.bad=m[3]; w.hold=m[4]; w.kills=m[5]; w.t0=m[6]; w.tw.x.ab=m[7]; w.tw.x.awake=m[8]; w.tw.x.dem=m[9]; Biome.P.g1=m[10]
	for i in o.f.size(): s.town.flags[i].prog=o.f[i]
	for v in s.vehs: v.cargo=[]
	for a in o.q:
		if a[0]>=s.squads.size(): continue
		var q:Squad=s.squads[a[0]]; q.order=a[1]; q.hold_fire=a[2]; q.ride=vm.get(a[3]); for e in a[4]: var u=um.get(e[0]); if u: u.why=e[1]; u.mags=e[2]; u.rock=e[3]; u.path=PackedVector3Array([e[4]]) if e[4]!=null else PackedVector3Array(); u.pi=0
	for a in o.v:
		var v=vm.get(a[0]); if v==null: continue
		v.why=a[1]; v.ammo=a[2]; v.order=a[3]; v.gp=a[4]; v.path=PackedVector3Array([a[5]]) if a[5]!=null else PackedVector3Array(); v.pi=0; v.cargo=a[6].filter(func(k): return k<s.squads.size()).map(func(k): return s.squads[k])
	for a in o.w: var i=s.works.by_id(a[0]); if i: i.prog=a[1]; i.hp=a[2]
func events(b:PackedByteArray)->void:
	if not ok_(): return
	s.quiet=true; for e in bytes_to_var(b): _ev(e)
	s.quiet=false
func _ev(e:Array)->void:
	var T:Town=s.town; var X:FX=s.fx
	match e[0]:
		"sp": w.line=[e[1],e[2],Time.get_ticks_msec()]; X.ui("radio",-6)
		"pg": w.ping(e[1],e[2])
		"rk":
			if e[1] and e[2]<s.squads.size(): s.squads[e[2]].sk=e[3]
			elif not e[1] and vm.has(e[2]): vm[e[2]].sk=e[3]
		"sk": s.smokes.append([e[1],e[2],s.time,s.time+e[3]])
		"m": s.quiet=false; s.say(e[1],e[2],e[3],e[4]); s.quiet=true
		"tr": X.tracer(e[1],e[2],e[3],e[4],e[5],e[6])
		"mz": X.muzzle(e[1],e[2],e[3],e[4])
		"sd": X.sound(e[1],e[2],e[3])
		"x": s.explode(e[1],e[2],null)
		"cr": var z:float={shell=2.6,ac=.8,rpg=1.7,gren=1.2,arty=3.0,phao=2.2,mine=1.7,fpv=1.3}.get(e[2],1.0); s.ground.crater(e[1],z); s.ground.scorch(e[1],z*1.4)
		"nu":
			while s.squads.size()<=e[2]: var q:=Squad.new(); q.id=s.squads.size(); q.team=-1; s.squads.append(q)
			var q:Squad=s.squads[e[2]]; q.seat=e[3]; q.team=e[3]&1; q.kind=e[4]; q.name=e[5]; q.sk=e[8]; var u:=Unit.new(); u.id=e[1]; u.sq=q; u.team=q.team; u.w=e[6]; u.pos=e[7]; u.yaw=PI if q.team==0 else 0.0; u.play("idle"); q.m.append(u); s.units.append(u); um[u.id]=u
		"ud": var u=um.get(e[1]); if u: u.st=Unit.DEAD; u.pos=e[3]; u.yaw=e[4]; u.play(e[2]); s.ground.blood(u.pos,.7)
		"nv":
			var v:Vehicle=s.spawn(e[2],e[3],e[5],e[4]); v.id=e[1]; v.auto=e[7]; v.sk=e[8]; vm[v.id]=v; if e[6]>=0: v.nest=s.works.by_id(e[6]); if v.nest: v.nest.v=v; v.yaw=v.nest.yaw
		"vk": var v=vm.get(e[1]); if v and not v.dead: s.kill_v(v)
		"vr": var v=vm.get(e[1]); if v and not v.dead: s.remove_v(v)
		"wa": s.works.add(e[2],e[3],e[4],e[5],false,e[1])
		"wd": var i=s.works.by_id(e[1]); if i and not i.done: s.works.finish(i)
		"wx": var i=s.works.by_id(e[1]); if i: s.works.destroy(i)
		"bp": T.blds[e[1]].breach(e[2],e[3],e[4],9.0)
		"bd": var B:Building=T.blds[e[1]]; B.pan[B.key(e[2],e[3],e[4])][1]=e[5]; B.dirty[e[2]]=true
		"bf": T.fall(T.blds[e[1]],e[2],e[3])
		"pk": if T.props[e[1]].hp>0: T.kill_prop(T.props[e[1]],e[2])
		"tf": T.fell(e[1],e[2])
		"fo": var f=T.flags[e[1]]; f.own=e[2]; f.node.material_override=MB.variant({team_col=Sim.COL[e[2]] if e[2]>=0 else Color(.75,.75,.75),snow_amt=0.0}); X.ui("radio")
