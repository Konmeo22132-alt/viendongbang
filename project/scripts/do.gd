class_name Do
# Dong ho do thoi gian nap: bat bang bien moi truong DO=1 hoac them ?do=1 vao dia chi web
static var on:=-1; static var t0:=0; static var t:=0; static var out:=[]
static func start()->void:
	if on<0: on=int(OS.has_environment("DO") or Net.web() and str(JavaScriptBridge.eval("location.search",true)).contains("do=1"))
	t0=Time.get_ticks_usec(); t=t0; out=[]
static func m(n:String)->void:
	var x:=Time.get_ticks_usec()
	if on==1: out.append("%s %d"%[n,(x-t)/1000])
	if on==1 and x-t>150000 and Net.web(): print("DO %s %d ms (tu dau %d)"%[n,(x-t)/1000,(x-t0)/1000])
	t=Time.get_ticks_usec()
static func frame(i:int)->void:
	if on!=1 or i>14: return
	m("k%d"%i); if i==14: print("DO tong ",(Time.get_ticks_usec()-t0)/1000," ms: "," | ".join(out.filter(func(s): return int(s.get_slice(" ",1))>7)))
# Do khung hinh trong tran: ?do=1&thu=<phan> mo thang mot phan, hai may tu danh, 4 giay in mot dong
static var acc:={}; static var bt:=0; static var fr:=[]; static var ft:=0
static func thu()->int:
	if on!=1: return -1
	var s:=OS.get_environment("THU") if not Net.web() else str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('thu')||''",true)); return int(s) if s.is_valid_int() else -1
static func b()->int: return Time.get_ticks_usec() if on==1 else 0
static func e(n:String,t1:int)->void: if on==1: acc[n]=acc.get(n,0)+Time.get_ticks_usec()-t1
static func khung(g)->void:
	if on!=1 or g.state!="play": return
	var x:=Time.get_ticks_usec(); if ft>0: fr.append((x-ft)/1000.0)
	ft=x; if bt==0: bt=x
	if x-bt<4000000: return
	var n:=fr.size(); fr.sort(); var o:=[]; for k in acc: o.append("%s %.1f"%[k,acc[k]/1000.0/n])
	print("KHUNG t=%d fps %.1f giua %.0f p95 %.0f max %.0f | xu ly %.1f | %s | ve %d hinh %dk | linh %d khoi %d"%[g.sim.time,n*1000000.0/(x-bt),fr[n/2],fr[int(n*.95)],fr[-1],Performance.get_monitor(Performance.TIME_PROCESS)*1000,", ".join(o),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)/1000,g.sim.units.size(),g.fx.puffs.size()]); fr=[]; acc={}; bt=x; if g.sim.time>4: pha(g)
	if thu()>=0: g.rig.tf=g.town.flags[0].p
static var pi:=-1
static func pha(g)->void: # &pha=1: lan luot tat tung thu de biet cai nao nang
	if pi==-2: return
	if pi==-1 and (not Net.web() or not str(JavaScriptBridge.eval("location.search",true)).contains("pha=1")): pi=-2; return
	pi+=1; var w:Viewport=g.get_viewport(); var P:=["nen","net 50%","-","khong hud","khong grade","khong khoi","khong tuyet","khong nha cay","khong dat","khong linh","dung mo phong","nen"]; if pi>=P.size(): return
	w.scaling_3d_scale=.5 if pi==1 else Cfg.v.scale; g.hud.visible=pi!=3; g.fx.grade.visible=pi!=4; g.fx.visible=pi!=5; g.fx.snow_on(pi!=6 and Cfg.v.snow); g.town.visible=pi!=7; g.ground.visible=pi!=8; g.sim.visible=pi!=9; g.sim.process_mode=Node.PROCESS_MODE_DISABLED if pi==10 else Node.PROCESS_MODE_PAUSABLE
	print("--- ",P[pi])
