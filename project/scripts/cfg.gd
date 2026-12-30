class_name Cfg
# Cai dat nguoi choi, luu o user://caidat.cfg
const FILE:="user://caidat.cfg"
const ACTS:=[["run","Chạy thẳng, không dừng bắn",KEY_C],["fire","Bắn vào điểm",KEY_F],["stop","Dừng",KEY_X],["hold","Ngừng / cho phép bắn",KEY_V],["retreat","Rút lui",KEY_B],["unload","Xuống xe",KEY_U],["rotl","Xoay trái",KEY_Q],["rotr","Xoay phải",KEY_E],["up","Tầng trên",KEY_R],["down","Tầng dưới",KEY_T],["slow","Chạy chậm",KEY_SPACE],["trench","Đào hào",KEY_G],["build","Bảng công sự",KEY_H],["ping","Đánh dấu cho đồng đội",KEY_Z],["mute","Tắt tiếng",KEY_M],["hide","Ẩn giao diện",KEY_F10],["full","Toàn màn hình",KEY_F11],["save","Lưu nhanh",KEY_F5],["load","Tải nhanh",KEY_F9]]
const DEF:={vol=.9,sfx=.9,wind=.6,ui=.8,shadow=2,scale=1.0,fxq=2,snow=true,msaa=0,vsync=true,full=false,fps=false,edge=false,cam=1.0,tut=false,camp=0,star={},doi={},cd={},name="Người chơi",ip="",sv="",pub=true,touch=0,upd=true}
static var v:=DEF.duplicate(true); static var keys:={}; static var ready:=false
static func boot()->void:
	if ready: return
	ready=true; for a in ACTS: keys[a[0]]=a[2]
	var c:=ConfigFile.new()
	if c.load(FILE)==OK:
		for k in DEF: v[k]=c.get_value("v",k,v[k])
		for k in keys: keys[k]=c.get_value("k",k,keys[k])
	Touch.boot()
	if c.get_sections().is_empty() and (Net.web() or Touch.seen): v.shadow=0 if Touch.seen else 1; v.fxq=1; v.scale=.7 if Touch.seen else .9 # lan dau tren trinh duyet hoac dien thoai: do nhe may
	Net.boot_web()
	for b in ["SFX","GIO","UI"]: if AudioServer.get_bus_index(b)<0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,b)
static func save()->void:
	var c:=ConfigFile.new()
	for k in v: c.set_value("v",k,v[k])
	for k in keys: c.set_value("k",k,keys[k])
	c.save(FILE)
static func act(code:int)->String:
	for k in keys: if keys[k]==code: return k
	return ""
static func key(a:String)->String: return OS.get_keycode_string(keys.get(a,0))
static func bind(a:String,code:int)->void: # trung phim thi doi cho cho nhau
	for k in keys: if keys[k]==code and k!=a: keys[k]=keys[a]
	keys[a]=code; save()
static func apply(g)->void:
	for q in [["Master","vol"],["SFX","sfx"],["GIO","wind"],["UI","ui"]]: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(q[0]),linear_to_db(maxf(.0001,v[q[1]])))
	if g==null: return
	var w:Viewport=g.get_viewport(); w.scaling_3d_scale=v.scale; w.msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][v.msaa]
	g.rig.sun.shadow_enabled=v.shadow>0; RenderingServer.directional_shadow_atlas_set_size([1024,2048,4096][v.shadow],false); g.fx.q=[.35,.65,1.0][v.fxq]; g.fx.snow_on(v.snow)
	if OS.has_environment("AUTO"): return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if v.vsync else DisplayServer.VSYNC_DISABLED)
	var fs:=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN; if fs!=v.full: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v.full else DisplayServer.WINDOW_MODE_WINDOWED)
