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
