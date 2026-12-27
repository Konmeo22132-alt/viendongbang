class_name HudStory
# Giao dien cot truyen: chon chuong, ban do tac chien, the xuat kich, tieu de dau tran, bo dam, man ket thuc
var h:Hud; var g; var art:={}; var face:Texture2D; var w:=[1.0,1.0,1.0,1.0,1.0]; var now:=0.0; var dt:=0.0; var ch:=-1; var mi:=0; var chT:=0.0; var miT:=0.0; var dep:=-1; var depT:=0.0; var ff:Font; var fb:Font; var endT:=-1.0; var last:=0
const WH:=Color(.95,.95,.92); const GR:=Color(.72,.74,.74)
func setup(hud:Hud)->void:
	h=hud; g=h.g; last=Time.get_ticks_msec()
	for k in [[400,85],[700,78]]:
		var s:=SystemFont.new(); s.font_names=PackedStringArray(["Bahnschrift","Segoe UI","Noto Sans"]); s.font_weight=k[0]; s.font_stretch=k[1]; s.fallbacks=[h.f]
		if k[0]==400: ff=s
		else: fb=s
func tex(k:String)->Texture2D:
	if not art.has(k): var i:=Image.new(); i.load_jpg_from_buffer(FileAccess.get_file_as_bytes("res://assets/art_%s.jpg"%k)); i.generate_mipmaps(); art[k]=ImageTexture.create_from_image(i)
	return art[k]
func tick()->void: var n:=Time.get_ticks_msec(); dt=clampf((n-last)*.001,0,.1); last=n; now=n*.001
func t(p:Vector2,s:String,z:int,c:=WH,b:=true,al:=0,wd:=-1.0)->void: h.draw_string(fb if b else ff,p,s,al,wd,z,c)
func ls(s:String)->String: return " ".join(s.split("")) # gian chu
func para(p:Vector2,s:String,wd:float,z:int,c:=GR,n:=-1)->void: h.draw_multiline_string(ff,p,s,0,wd,z,n,c)
func wid(s:String,z:int)->float: return fb.get_string_size(s,0,-1,z).x
func quad(r:Rect2,a:Color,b:Color,c:Color,d:Color)->void: h.draw_polygon(PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]),PackedColorArray([a,b,c,d]))
func cover(k:String,r:Rect2,m:Color,z:=1.0,pan:=Vector2.ZERO)->void: # anh phu kin khung, phong nhe
	var s:=maxf(r.size.x/1280.0,r.size.y/720.0)*z; var q:=r.size/s; h.draw_texture_rect_region(tex(k),r,Rect2((Vector2(1280,720)-q)*(Vector2(.5,.5)+pan*.5),q),m)
func fall(k:String,r:Rect2,n:int,al:=1.0)->void: # thoi tiet ve phang tren tranh
	if r.size.x<1 or r.size.y<1: return
	for i in n:
		var a:=fmod(i*.6180339,1.0); var b:=fmod(i*.7548776,1.0); var s:=.6+.4*fmod(i*.569840,1.0); var v:Vector2={bang=Vector2(18,60),thu=Vector2(90,720),cat=Vector2(520,60),lua=Vector2(-110,860),tro=Vector2(-40,-46)}[k]*s
		var p:=r.position+Vector2(fposmod(a*r.size.x+v.x*now+(sin(now*.8+i)*14 if k in ["bang","tro"] else 0.0),r.size.x),fposmod(b*r.size.y+v.y*now,r.size.y))
		match k:
			"bang": h.draw_circle(p,1.2+2.2*s*a,Color(1,1,1,.65*al*s))
			"thu","lua": h.draw_line(p,p+v*.028,Color(.85,.92,1,.26*al),1.2)
			"cat": h.draw_line(p,p+v*.09,Color(1,.86,.62,.22*al),1.4)
			"tro": var f:=.5+.5*sin(now*5+i*1.7); h.draw_circle(p,1.0+1.8*a,Color(1,.45+.3*f,.15,(.35+.65*f)*al))
func star(p:Vector2,r:float,on:bool,c:Color)->void:
	var a:=PackedVector2Array(); for i in 11: a.append(p+Vector2.UP.rotated(i*TAU/10)*(r if i%2==0 else r*.44))
	if on: h.draw_colored_polygon(a.slice(0,10),c)
	else: h.draw_polyline(a,Color(1,1,1,.30),1.2,true)
func lock(p:Vector2,s:float,c:Color)->void: h.draw_arc(p+Vector2(0,-5)*s,6*s,PI,TAU,14,c,2.4*s,true); h.draw_rect(Rect2(p+Vector2(-9,-5)*s,Vector2(18,14)*s),c); h.draw_circle(p+Vector2(0,1)*s,2.2*s,Color(0,0,0,.7))
func mast(p:Vector2,on:bool,c:Color)->void: # cot phat song: sang khi chuong da xong
	var k:=c if on else Color(.55,.57,.58,.6); h.draw_line(p+Vector2(-6,14),p+Vector2(0,-8),k,1.6,true); h.draw_line(p+Vector2(6,14),p+Vector2(0,-8),k,1.6,true); h.draw_line(p+Vector2(-4,6),p+Vector2(4,6),k,1.4,true); h.draw_circle(p+Vector2(0,-9),2.6,k)
	if on:
		for i in 2: var f:=fposmod(now*.6+i*.5,1.0); h.draw_arc(p+Vector2(0,-9),4+f*13,-PI*.8,-PI*.2,14,Color(c,1-f),1.6,true)
func btn(r:Rect2,id:String,s:String,c:Color,z:=18,en:=true,fill:=false)->void:
	var o:bool=en and r.has_point(g.mouse); var k:=8.0; var q:=PackedVector2Array([r.position+Vector2(k,0),Vector2(r.end.x,r.position.y),r.end-Vector2(k,0),Vector2(r.position.x,r.end.y)]); h.draw_colored_polygon(q,Color(c,.95 if o else .80) if fill and en else Color(.06,.07,.08,.88 if o else .66)); q.append(q[0]); h.draw_polyline(q,Color(c,1.0 if o else .55) if en else Color(1,1,1,.15),1.4,true)
	t(Vector2(r.position.x,r.get_center().y+z*.35),s,z,(Color(.05,.05,.06) if fill else (Color.WHITE if o else WH)) if en else Color(.5,.5,.5),true,1,r.size.x); h.btn.append([r,id,en])
func cur()->int: return clampi(Cfg.v.camp,0,Story.M.size()-1)
# ---------------- trang chon chuong
func chapters(W:float,H:float)->void:
	var hv:=-1; var act:=Story.ch(cur()); var top:=128.0; var bot:=H-104.0; var x0:=34.0; var tot:=0.0; var SL:=56.0
	for i in 5: tot+=w[i]
	var x:=x0; var U:=(W-68-SL)/tot; var R:=[]
	for i in 5:
		R.append([x,x+w[i]*U])
		if g.mouse.y>top and g.mouse.y<bot and g.mouse.x>x+SL*.5 and g.mouse.x<x+w[i]*U+SL*.5: hv=i
		x+=w[i]*U
	var sel:=hv if hv>=0 else act; var bk:String=Biome.ORDER[sel]; cover(bk,Rect2(0,0,W,H),Color(.20,.21,.24),1.12,Vector2(sin(now*.05),0)); h.draw_rect(Rect2(0,0,W,H),Color(.02,.03,.04,.55))
	t(Vector2(44,56),ls("CỐT TRUYỆN"),15,Story.CH[sel].ac); t(Vector2(42,98),"Năm trạm phát Vành đai",38)
	for i in 5: mast(Vector2(W-300+i*34,56),Cfg.v.camp>=(i+1)*5,Story.CH[i].ac)
	t(Vector2(W-118,62),"%d"%Story.total(),24,Color(1,.84,.42),true,2,34); star(Vector2(W-68,54),9,true,Color(1,.84,.42)); t(Vector2(W-54,62),"75",13,GR)
	t(Vector2(W-318,98),"%d / 5 trạm đã phát sóng"%(Cfg.v.camp/5),14,GR,false,2,274)
	for i in 5:
		w[i]=lerpf(w[i],3.1 if i==sel else 1.0,1-exp(-dt*9)); var C:Dictionary=Story.CH[i]; var a:float=R[i][0]+4; var b:float=R[i][1]-4; var op:=Story.open(i); var k:=clampf((w[i]-1)/2.1,0,1); var on:=i==sel
		var P:=PackedVector2Array([Vector2(a+SL,top),Vector2(b+SL,top),Vector2(b,bot),Vector2(a,bot)]); var cx:=(a+b+SL)*.5; var cy:=(top+bot)*.5; var sc:=maxf((bot-top)/720,(W*.52)/1280)*(1.16-.06*k); var uv:=PackedVector2Array()
		for p in P: uv.append(Vector2(.5+(p.x-cx)/(1280*sc)+sin(now*.12+i)*.012,.5+(p.y-cy)/(720*sc)))
		h.draw_polygon(P,PackedColorArray([Color(.62,.62,.62).lerp(Color.WHITE,k) if op else Color(.17,.18,.20)]),uv,tex(Biome.ORDER[i]))
		if on and op: fall(Biome.ORDER[i],Rect2(a+SL,top+4,maxf(b-a-SL,10),bot-top-8),46,k)
		var my:=lerpf(bot,top,.62); var mx:=SL*.62; h.draw_polygon(PackedVector2Array([Vector2(a+mx,my),Vector2(b+mx,my),P[2],P[3]]),PackedColorArray([Color(.02,.03,.04,0),Color(.02,.03,.04,0),Color(.02,.03,.04,.94),Color(.02,.03,.04,.94)]))
		var L:=P.duplicate(); L.append(P[0]); h.draw_polyline(L,Color(C.ac,.25+.75*k) if op else Color(1,1,1,.12+.2*k),1.0+1.4*k,true); if op: h.draw_line(P[0],P[1],C.ac,4)
		# chu so La Ma
		t(Vector2(a+SL+6,top+58),C.r,46,Color(1,1,1,.92 if op else .35)); if not op: lock(Vector2(cx,cy-20),1.7,Color(1,1,1,.42))
		if k<.75: h.draw_set_transform(Vector2(a+48,bot-22),-atan2(bot-top,SL),Vector2.ONE); t(Vector2.ZERO,C.n,24,Color(1,1,1,(1-k*1.33)*(.95 if op else .45))); h.draw_set_transform(Vector2.ZERO)
		if k>.55:
			var al:=(k-.55)/.45; var tx:=a+30.0; t(Vector2(tx+10,bot-122),C.sub if op else "Chưa mở",15,Color(C.ac if op else GR,al)); t(Vector2(tx+8,bot-72),C.n,40,Color(WH,al)); t(Vector2(tx+6,bot-46),C.line if op else "Hoàn thành chương %s để mở."%Story.CH[i-1].r,15,Color(GR,al),false)
			if op:
				for m in 5: var id:=i*5+m; var p:=Vector2(tx+10+m*46,bot-24); h.draw_rect(Rect2(p,Vector2(40,5)),Color(C.ac,al) if id<Cfg.v.camp else Color(1,1,1,.22*al)); if id==Cfg.v.camp: h.draw_rect(Rect2(p,Vector2(40,5)),Color(1,1,1,al*(.35+.35*sin(now*4))))
				var st:=0; for m in 5: st+=Story.stars(i*5+m)
				t(Vector2(tx+246,bot-16),"%d/15"%st,16,Color(1,.84,.42,al)); star(Vector2(tx+296,bot-22),7,true,Color(1,.84,.42,al))
		h.btn.append([Rect2(a+SL*.5,top,b-a,bot-top),"ch:%d"%i,op])
	btn(Rect2(44,H-72,150,44),"pg:main","Quay lại",WH,16)
	var c:=cur(); if Cfg.v.camp<Story.M.size(): btn(Rect2(W-424,H-76,380,50),"mi:%d"%c,"%s  ·  Chương %s, phần %d"%["BẮT ĐẦU" if c==0 else "TIẾP TỤC",Story.CH[Story.ch(c)].r,c%5+1],Story.CH[Story.ch(c)].ac,19,true,true)
	else: t(Vector2(W-424,H-44),"Cả năm trạm đã phát sóng. Cảm ơn bạn đã chơi.",16,Color(1,.84,.42),true,2,380)
# ---------------- trang mot chuong
func open(id:int)->void:
	mi=clampi(id,0,24)
	if ch!=mi/5: ch=mi/5; chT=now
	miT=now
func first(c:int)->int: return clampi(Cfg.v.camp,c*5,c*5+4) if Cfg.v.camp<c*5+5 else c*5
func who(k:String,r:Rect2)->void:
	if face==null: face=ImageTexture.create_from_image(MB.img("portrait.png"))
	h.draw_texture_rect_region(face,r,Rect2(["vy","lam","bach","kor","radek","ilma","voss","brandt"].find("kor" if k=="korvin" else k)*256,0,256,256)); h.draw_rect(r,Color(Story.who(k)[2],.9),false,1.6)
func typed(s:String,t0:float,sp:=70.0)->String: return s.left(int((now-t0)*sp))
func chapter(W:float,H:float)->void:
	if ch<0: open(cur())
	var C:Dictionary=Story.CH[ch]; var bk:String=Biome.ORDER[ch]; var M:Dictionary=Story.M[mi]; var ac:Color=C.ac; var a:=clampf((now-chT)*2.2,0,1); var e:=1-pow(1-a,3)
	h.draw_rect(Rect2(0,0,W,H),Color.BLACK); cover(bk,Rect2(0,0,W,H),Color(1,1,1,a),1.10+.05*sin(now*.07)-.06*e,Vector2(sin(now*.045)*.6,cos(now*.06)*.5)); fall(bk,Rect2(0,0,W,H),90,.9)
	quad(Rect2(0,0,W*.78,H),Color(.02,.03,.04,.93),Color(.02,.03,.04,0),Color(.02,.03,.04,.10),Color(.02,.03,.04,.93)); quad(Rect2(0,H-330,W,330),Color(.02,.03,.04,0),Color(.02,.03,.04,0),Color(.02,.03,.04,.95),Color(.02,.03,.04,.95))
	var x:=60.0-(1-e)*60; t(Vector2(x,58),ls("CHƯƠNG "+C.r),16,Color(ac,a)); h.draw_line(Vector2(x+wid(ls("CHƯƠNG "+C.r),16)+16,53),Vector2(x+wid(ls("CHƯƠNG "+C.r),16)+16+240*e,53),Color(ac,.6),1.4)
	t(Vector2(x-3,118),C.n,62,Color(WH,a)); para(Vector2(x,148),C.lead if Cfg.v.camp<ch*5+5 else C.out,600,18,Color(.84,.85,.84,a),3)
	# loi giao nhiem vu
	var by:=222.0; var bh:=H-by-206; var P:=Rect2(60,by,minf(W-480,820),bh); h.draw_rect(P,Color(.03,.04,.05,.80)); h.draw_rect(Rect2(P.position,Vector2(4,bh)),ac); var wk:Array=Story.WHO[M.by]; var ps:=minf(116,bh-90)
	who(M.by,Rect2(P.position+Vector2(24,22),Vector2(ps,ps))); t(P.position+Vector2(24,ps+42),wk[0],16,wk[2]); t(P.position+Vector2(24,ps+60),wk[1],12,GR,false)
	var tx:=P.position.x+ps+48; var tw:=P.end.x-tx-20; t(Vector2(tx,by+42),"%d. %s"%[mi%5+1,M.n],30); for i in 3: star(Vector2(P.end.x-86+i*28,by+34),10,Story.stars(mi)>i,Color(1,.84,.42))
	para(Vector2(tx,by+70),typed(M.d,miT),tw,19,Color(.90,.90,.88),3); var gy:=by+158.0
	for q in M.goal: h.draw_rect(Rect2(tx,gy-9,9,9),ac,false,1.6); t(Vector2(tx+20,gy+1),q,17,WH,false); gy+=25
	t(Vector2(tx,by+bh-18),"%s   ·   thưởng sao: dưới %d phút%s, mất ít hơn nửa số địch"%[Story.SKYN[M.sky],M.par/60," %d giây"%(M.par%60) if M.par%60>0 else ""],13,GR,false)
	# ban do tac chien
	var ms:=minf(H-by-206+162,W-P.end.x-96); var mr:=Rect2(W-60-ms,60,ms,ms); map(mr,M,bk,ac)
	var en:bool=mi<=Cfg.v.camp; btn(Rect2(W-60-ms,mr.end.y+14,ms,minf(54,H-206-mr.end.y)),"doi:%d"%mi,"CHỌN ĐỘI HÌNH" if en else "CHƯA MỞ",ac,20,en,true)
	# duong chien dich: 5 phan
	var y:=H-176.0; var cw:=(W-120-56)/5.0; h.draw_line(Vector2(60,y+13),Vector2(W-60,y+13),Color(1,1,1,.16),2); var dn:=clampi(Cfg.v.camp-ch*5,0,4); h.draw_line(Vector2(60,y+13),Vector2(60+dn*(cw+14)+18,y+13),Color(ac,.9),2.4)
	for i in 5:
		var id:=ch*5+i; var q:Dictionary=Story.M[id]; var op:bool=id<=Cfg.v.camp; var r:=Rect2(60+i*(cw+14),y+32,cw,72); var s:=id==mi; var o:bool=r.has_point(g.mouse); var n:=Vector2(r.position.x+18,y+13)
		h.draw_circle(n,11,Color(.05,.06,.07)); h.draw_circle(n,8 if id<Cfg.v.camp or s else 4,ac if op else Color(.4,.42,.43)); if s: h.draw_arc(n,13+1.5*sin(now*4),0,TAU,26,ac,1.8,true)
		h.draw_rect(r,Color(ac.r*.22,ac.g*.22,ac.b*.22,.92) if s else Color(.05,.06,.07,.90 if o and op else .72)); h.draw_rect(r,Color(ac,1.0 if s else (.7 if o and op else .22)),false,1.6 if s else 1.0)
		t(r.position+Vector2(14,29),q.n,18,WH if op else Color(.5,.51,.52),true,0,cw-22); t(r.position+Vector2(14,53),Story.SKYN[q.sky] if op else "Chưa mở",13,GR if op else Color(.45,.46,.47),false)
		if op:
			for j in 3: star(r.position+Vector2(cw-58+j*19,49),6.5,Story.stars(id)>j,Color(1,.84,.42))
		else: lock(r.position+Vector2(cw-24,48),.75,Color(1,1,1,.35))
		h.btn.append([r,"mi:%d"%id,op])
	btn(Rect2(60,H-56,150,36),"pg:camp","Các chương",WH,15)
	if g.info!="": t(Vector2(230,H-32),g.info,14,Color(1,.7,.4),false)
var lc:={}
func land(r:Rect2,D:Dictionary,rc:Color)->void: # duong, nuoc, da, tuong, cau
	var k:=r.size.x/192.0; var O:=r.get_center()
	if D.is_empty():
		for z in Biome.TUYET.roads: h.draw_rect(Rect2(O+z[0].position*k,z[0].size*k),rc)
		return
	var key:=str(D.g0,D.g1,D.f)
	if not lc.has(key):
		var c:={riv=[],road=[],rid=[]}; for n in c: for q in D.get(n,[]): c[n].append([Town.curve(q[0]),float(q[1])])
		lc[key]=c
	var C:Dictionary=lc[key]; var T:=func(p): return (O+p*k).clamp(r.position,r.end)
	var wc:=Color(.26,.46,.62,.60) if not D.get("ice",false) else Color(.66,.84,.95,.42)
	for q in D.get("lak",[]):
		var P:=PackedVector2Array(); for i in 28: P.append(T.call(Vector2(q[0]+cos(i*TAU/28)*q[2],q[1]+sin(i*TAU/28)*q[3])))
		h.draw_colored_polygon(P,wc)
	for q in C.riv: h.draw_polyline(PackedVector2Array(Array(q[0]).map(T)),wc,q[1]*k)
	for q in C.road: h.draw_polyline(PackedVector2Array(Array(q[0]).map(T)),rc,q[1]*k)
	for q in C.rid: h.draw_polyline(PackedVector2Array(Array(q[0]).map(T)),Color(.50,.44,.38,.85),q[1]*1.4*k)
	for q in D.get("rk",[]): h.draw_circle(T.call(Vector2(q[0],q[1])),q[2]*k,Color(.50,.44,.38,.85))
	for q in D.get("br",[]): var s:=Vector2(q[2],q[3]) if q[4]==0 else Vector2(q[3],q[2]); h.draw_rect(Rect2(O+(Vector2(q[0],q[1])-s*.5)*k,s*k),Color(.80,.66,.44,.95))
	for q in D.get("wall",[]): h.draw_line(T.call(Vector2(q[0],q[1])),T.call(Vector2(q[2],q[3])),Color(.92,.76,.50),2)
func map(r:Rect2,M:Dictionary,bk:String,ac:Color)->void: # ban do tac chien ve tu so do that
	var D:Dictionary=Biome.layout(mi); var k:=r.size.x/192.0; var O:=r.get_center(); var V:=func(x,z): return O+Vector2(x,z)*k
	h.draw_rect(r,Color(.035,.05,.06,.90)); for i in 9: var u:=r.size.x*i/8; h.draw_line(r.position+Vector2(u,0),r.position+Vector2(u,r.size.y),Color(1,1,1,.05),1); h.draw_line(r.position+Vector2(0,u),r.position+Vector2(r.size.x,u),Color(1,1,1,.05),1)
	for f in D.get("fld",[]): h.draw_rect(Rect2(V.call(f[0],f[1]),Vector2(f[2],f[3])*k).intersection(r),Color(ac,.10))
	for f in D.get("wood",[]):
		var P:=PackedVector2Array(); for i in 20: P.append(V.call(clampf(f[0]+cos(i*TAU/20)*f[2],-96,96),clampf(f[1]+sin(i*TAU/20)*f[3],-96,96)))
		h.draw_colored_polygon(P,Color(ac.r*.5,ac.g*.6,ac.b*.45,.20))
	land(r,D,Color(1,1,1,.20))
	for f in D.get("lots",[]): # khu nha: cham o theo mat do
		var nx:=int(f[2]/(13.0 if f[4]!=1 else 24.0)); var nz:=int(f[3]/(13.0 if f[4]!=1 else 20.0))
		for i in maxi(1,nx): for j in maxi(1,nz): if fposmod(i*7.31+j*3.17+f[0],1.0)<f[5]: h.draw_rect(Rect2(V.call(f[0]+2+i*f[2]/maxi(1,nx),f[1]+2+j*f[3]/maxi(1,nz)),Vector2(8,7)*k*(1.0 if f[4]!=1 else 1.7)),Color(.78,.80,.80,.42))
	for b in D.get("apt",[]): h.draw_rect(Rect2(V.call(b[0],b[1]),Vector2(b[2],b[3])*3*k),Color(.78,.80,.80,.55))
	var sw:=fposmod((now-miT)*.45,1.6); if sw<1: h.draw_rect(Rect2(r.position+Vector2(0,r.size.y*(1-sw)),Vector2(r.size.x,2)),Color(ac,.35*(1-sw)))
	var wn:PackedStringArray=M.win.split(":"); var tg:=[]
	for i in 3:
		var f:Array=D.f[i]; var c:Vector2=V.call(f[0],f[1]); var on:bool=wn[0] in ["hold","defend","convoy"] and "ABC"[i] in wn[1]; if on: tg.append(c)
		h.draw_circle(c,9,Color(.05,.06,.07,.95)); h.draw_arc(c,9,0,TAU,24,ac if on else Color(.75,.76,.76,.7),1.8,true); t(c+Vector2(-9,5),"ABC"[i],14,ac if on else GR,true,1,18)
	if wn[0]=="convoy" and "," in wn[1]: var z:=wn[1].split(","); tg.append(V.call(float(z[0]),float(z[1])))
	if wn[0]=="hq": tg.append(V.call(D.h1[0],D.h1[1]))
	for q in M.get("works",[]): if q[0]==(wn[1] if wn[0]=="raze" else ("depot" if wn[0]=="trucks" else "")): tg.append(V.call(q[1],q[2]))
	for q in M.en: if q.size()>3 or wn[0]=="kill" and q[0]==wn[1]: tg.append(V.call(q[1],q[2]))
	var me:=Vector2.ZERO; for q in M.me: me+=V.call(q[1],q[2])/M.me.size()
	for p in tg: # mui ten tien cong
		var d:Vector2=(p-me); if d.length()<34: continue
		var m:Vector2=(me+p)*.5+d.orthogonal().normalized()*d.length()*.13; var gr:=clampf((now-miT-.35)*1.3,0,1); var L:=PackedVector2Array()
		for i in 25: var u:=i/24.0*gr; L.append(me.lerp(m,u).lerp(m.lerp(p,u),u))
		for i in 12: if i*2+1<L.size(): h.draw_line(L[i*2],L[i*2+1],Color(.50,.74,1,.85),2.2,true)
	for p in tg: var f:=fposmod(now*.8,1.0); var own:bool=wn[0] in ["defend","convoy"]; var c:=Color(.45,.85,1) if own else Color(1,.36,.26); h.draw_arc(p,11+f*12,0,TAU,28,Color(c,1-f),1.8,true); h.draw_arc(p,11,0,TAU,28,c,1.8,true)
	for q in M.me: h.draw_circle(V.call(q[1],q[2]),2.6,Color(.45,.70,1))
	h.draw_rect(r,Color(ac,.55),false,1.4); t(r.position+Vector2(10,20),ls("BẢN ĐỒ TÁC CHIẾN"),10,Color(ac,.9)); t(Vector2(r.position.x,r.end.y-9),"%s · 192 m"%Story.CH[Biome.ORDER.find(bk)].sub,11,GR,false,2,r.size.x-10)
# ---------------- the xuat kich, tieu de dau tran, bo dam, ket thuc
func deploy(id:int)->void: dep=id; depT=now
# ---------------- chon doi hinh truoc tran
var lo:=[]; var lom:=-1; var sl:=0; var hv:=-1; var doT:=0.0
func pick_open(id:int)->void: mi=clampi(id,0,24); lo=Doi.auto(mi); lom=mi; doT=now; sl=next_slot(-1)
func slots()->Array:
	var o:=[]; var L:Array=Story.M[mi].me; for i in L.size(): if Doi.slot(L[i]): o.append(i)
	return o
func next_slot(a:int)->int: # cho trong ke tiep, khong co thi giu nguyen
	var S:=slots()
	for i in S: if i>a and lo[i]<0: return i
	return a if a in S else (S[0] if S.size()>0 else -1)
func pick_slot(i:int)->void:
	if sl==i and lo[i]>0: lo[i]=-1
	else: sl=i
func pick_vet(id:int)->void: # dang mang thi bo ra, chua mang thi vao cho dang chon hoac cho hop dau tien
	var at:=lo.find(id); if at>=0: lo[at]=-1; sl=at; return
	var r=Doi.by(id); if r==null: return
	var L:Array=Story.M[mi].me; var S:=slots(); var to:=sl if sl>=0 and Doi.fits(r.k,L[sl][0]) else -1
	if to<0 or lo[to]>0 and S.any(func(i): return lo[i]<0 and L[i][0]==r.k):
		var c:=S.filter(func(i): return lo[i]<0 and L[i][0]==r.k)+S.filter(func(i): return lo[i]<0 and Doi.fits(r.k,L[i][0])); if c.size()>0: to=c[0]
	if to<0: g.info="Phần này không có chỗ cho %s"%Sim.KIND[r.k][0].to_lower(); return
	g.info=""; lo[to]=id; sl=next_slot(to)
func chev(p:Vector2,n:int,c:=Color(1,.84,.42),z:=1.0)->void: # vach cap bac
	for i in n: var q:=p+Vector2(0,-i*4.6*z); h.draw_polyline(PackedVector2Array([q+Vector2(-5,2)*z,q+Vector2(0,-2)*z,q+Vector2(5,2)*z]),c,2.0*z,true)
func vcard(r:Rect2,o:Dictionary,ac:Color,on:bool)->void:
	var hh:bool=r.has_point(g.mouse); if hh: hv=o.id
	var l:=Doi.lv(o.xp); h.draw_rect(r,Color(ac.r*.22,ac.g*.22,ac.b*.22,.94) if on else Color(.05,.06,.07,.92 if hh else .78)); h.draw_rect(r,Color(ac,1.0 if on else (.7 if hh else .22)),false,1.6 if on else 1.0)
	h.icon(o.k,r.position+Vector2(24,25),ac if on else WH,1.25); chev(r.position+Vector2(24,50),l); t(r.position+Vector2(48,24),o.n,17); t(r.position+Vector2(48,42),"%s  ·  hạ %d  ·  %d trận"%[Doi.RANK[l],o.kl,o.tr],12,GR,false)
	var a:float=Doi.XP[l]; var k:float=1.0 if l>=3 else (o.xp-a)/(Doi.XP[l+1]-a); h.draw_rect(Rect2(r.position+Vector2(48,50),Vector2(r.size.x-62,3)),Color(1,1,1,.14)); h.draw_rect(Rect2(r.position+Vector2(48,50),Vector2((r.size.x-62)*clampf(k,0,1),3)),Color(1,.84,.42,.9)); if on: t(Vector2(r.end.x-70,r.position.y+20),"mang theo",11,ac,false,2,60)
	h.btn.append([r,"dv:%d"%o.id,true])
func squad_page(W:float,H:float)->void:
	if lom!=mi: pick_open(mi)
	var C:Dictionary=Story.CH[mi/5]; var bk:String=Biome.ORDER[mi/5]; var M:Dictionary=Story.M[mi]; var ac:Color=C.ac; hv=-1
	h.draw_rect(Rect2(0,0,W,H),Color.BLACK); cover(bk,Rect2(0,0,W,H),Color(.45,.45,.47),1.08,Vector2(sin(now*.045)*.6,0)); fall(bk,Rect2(0,0,W,H),50,.6); h.draw_rect(Rect2(0,0,W,H),Color(.02,.03,.04,.66))
	t(Vector2(60,52),ls("CHƯƠNG %s · PHẦN %d"%[C.r,mi%5+1]),14,ac); t(Vector2(58,98),"Đội hình cho \"%s\""%M.n,38)
	# chi huy dich
	var F:Dictionary=Tuong.T[Tuong.CH[mi/5]]; var fr:=Rect2(60,120,430,164); h.draw_rect(fr,Color(.05,.04,.045,.88)); h.draw_rect(Rect2(fr.position,Vector2(4,164)),Color(1,.36,.28)); who(Tuong.CH[mi/5],Rect2(fr.position+Vector2(18,16),Vector2(100,100))); t(fr.position+Vector2(18,140),F.n,17,Color(1,.62,.5),true,1,100)
	t(fr.position+Vector2(134,28),"Chỉ huy địch: %s"%F.nick,17); para(fr.position+Vector2(134,50),F.d,284,14,Color(.88,.88,.86),4); t(fr.position+Vector2(134,120),"Cách trị",13,ac); para(fr.position+Vector2(134,137),F.tip,284,13,GR,2)
	# cho xuat kich
	t(Vector2(60,312),"Xuất kích",18); t(Vector2(150,312),"bấm một chỗ, rồi bấm đội ở bên phải",13,GR,false); var S:=slots()
	for j in S.size():
		var i:int=S[j]; var r:=Rect2(60+(j%2)*219,324+(j/2)*52,211,46); var o=Doi.by(lo[i]) if lo[i]>0 else null; var k:String=o.k if o!=null else M.me[i][0]; var hh:bool=r.has_point(g.mouse); var on:=sl==i; if hh and o!=null: hv=o.id
		h.draw_rect(r,Color(ac.r*.22,ac.g*.22,ac.b*.22,.94) if on else Color(.05,.06,.07,.92 if hh else .78)); h.draw_rect(r,Color(ac,1.0 if on else (.7 if hh else .25)),false,1.6 if on else 1.0); h.icon(k,r.position+Vector2(23,23),ac if o!=null else GR,1.1)
		t(r.position+Vector2(44,21),o.n if o!=null else "Đội mới",16,WH if o!=null else GR); t(r.position+Vector2(44,37),(Sim.KIND[k][0]+", "+Doi.RANK[Doi.lv(o.xp)].to_lower()) if o!=null else Sim.KIND[k][0]+", tân binh",12,GR,false); if o!=null: chev(r.position+Vector2(194,32),Doi.lv(o.xp))
		h.btn.append([r,"ds:%d"%i,true])
	var ex:int=M.me.size()-S.size(); if ex>0: t(Vector2(60,324+ceilf(S.size()/2.0)*52+16),"Có thêm %d xe hoặc drone riêng của phần này."%ex,13,GR,false)
	# tieu doan
	var x0:=520.0; var R:Array=Doi.list().duplicate(); R.sort_custom(func(a,b): return a.xp>b.xp); t(Vector2(x0,142),"Tiểu đoàn Sói",22); t(Vector2(x0+150,142),"%d / %d đội"%[R.size(),Doi.MAX],14,GR,false); var cw:=(W-60-x0-16)/3.0
	if R.is_empty(): para(Vector2(x0,186),"Chưa có đội nào. Thắng phần này, mọi đội còn người sống sẽ có tên trong tiểu đoàn, giữ kinh nghiệm và đi tiếp cùng bạn.",W-60-x0,18,Color(.86,.86,.84),4)
	for j in R.size(): vcard(Rect2(x0+(j%3)*(cw+8),156+(j/3)*68,cw,61),R[j],ac,lo.has(R[j].id))
	# chi tiet doi dang tro toi
	var dy:=506.0; var o=Doi.by(hv) if hv>0 else (Doi.by(lo[sl]) if sl>=0 and lo[sl]>0 else (R[0] if R.size()>0 else null))
	if o!=null:
		var l:=Doi.lv(o.xp); var dr:=Rect2(x0,dy,W-60-x0,110); h.draw_rect(dr,Color(.03,.04,.05,.88)); t(dr.position+Vector2(16,26),o.n,20); t(dr.position+Vector2(16,46),"Đội trưởng %s"%o.l,13,GR,false); t(dr.position+Vector2(16,66),"Vào đội từ %s"%Story.M[o.m].n,13,GR,false); t(dr.position+Vector2(16,92),"%d kinh nghiệm"%int(o.xp) if l>=3 else "Còn %d kinh nghiệm để lên cấp"%ceil(Doi.XP[l+1]-o.xp),13,Color(1,.84,.42),false)
		for i in 3:
			var op:=l>i; var p:=dr.position+Vector2(262,27+i*31); chev(p+Vector2(8,0),i+1,Color(1,.84,.42) if op else Color(1,1,1,.25),.8); t(p+Vector2(26,2),Doi.SK[o.k][i][0],15,WH if op else Color(.5,.52,.53)); t(p+Vector2(140,2),Doi.SK[o.k][i][1],13,GR if op else Color(.45,.47,.48),false)
	var D:Array=Doi.data().f
	if D.size()>0: t(Vector2(x0,642),"Đã hy sinh",13,Color(1,.5,.4)); t(Vector2(x0+78,642),", ".join(D.slice(0,5).map(func(q): return "%s (%s)"%[q.n,Story.M[q.m].n]))+(" và %d đội khác"%(D.size()-5) if D.size()>5 else ""),13,GR,false,0,W-60-x0-78)
	btn(Rect2(60,H-62,150,42),"pg:chap","Quay lại",WH,16); btn(Rect2(222,H-62,150,42),"da:auto","Tự xếp",WH,16,R.size()>0)
	if g.info!="": t(Vector2(390,H-36),g.info,14,Color(1,.7,.4),false)
	else: t(Vector2(390,H-36),"Thắng thì đội còn sống lên kinh nghiệm. Thua thì đội hình trở lại như trước trận.",13,GR,false)
	btn(Rect2(W-320,H-68,260,50),"go:camp:%d"%mi,"XUẤT KÍCH",ac,22,true,true)
func card(W:float,H:float,id:int,al:float)->void:
	var C:Dictionary=Story.CH[id/5]; var M:Dictionary=Story.M[id]; cover(Biome.ORDER[id/5],Rect2(0,0,W,H),Color(.42,.42,.44,al),1.06); h.draw_rect(Rect2(0,H*.5-92,W,184),Color(0,0,0,.62*al))
	t(Vector2(0,H*.5-44),ls("CHƯƠNG %s · PHẦN %d"%[C.r,id%5+1]),18,Color(C.ac,al),true,1,W); t(Vector2(0,H*.5+22),M.n,64,Color(WH,al),true,1,W); t(Vector2(0,H*.5+62),"%s  ·  %s"%[C.sub,Story.SKYN[M.sky]],17,Color(GR,al),false,1,W)
func deploying(W:float,H:float)->bool: # tra ve true khi dang chuyen canh
	if dep<0: return false
	h.btn.clear(); var a:=clampf((now-depT)*3.4,0,1); card(W,H,dep,a); if now-depT>.65: var d:=dep; dep=-1; g.go.call_deferred({mode="mission",id=d,doi=(lo if lom==d else Doi.auto(d)).duplicate()})
	return true
var in0:=-1.0
func intro(W:float,H:float)->void: # canh mo dau mo dan sau khi nap
	var s:Sim=g.sim; if g.war.cf.get("mode","")!="mission" or s.time>7: return
	if in0<0: in0=now; if s.time>1.5: in0=-99.0
	var u:=now-in0; if u<1.0: card(W,H,int(g.war.cf.id),1-smoothstep(.25,1.0,u))
	elif u<5.4:
		var id:=int(g.war.cf.id); var a:=smoothstep(1.0,1.6,u)*(1-smoothstep(4.6,5.4,u)); var C:Dictionary=Story.CH[id/5]; var y:=H*.30; quad(Rect2(W*.5-420,y-52,420,112),Color(0,0,0,0),Color(0,0,0,.62*a),Color(0,0,0,.62*a),Color(0,0,0,0)); quad(Rect2(W*.5,y-52,420,112),Color(0,0,0,.62*a),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,.62*a))
		t(Vector2(0,y-22),ls("CHƯƠNG %s · PHẦN %d"%[C.r,id%5+1]),15,Color(C.ac,a),true,1,W); t(Vector2(0,y+26),Story.M[id].n,46,Color(WH,a),true,1,W); h.draw_line(Vector2(W*.5-190*a,y+44),Vector2(W*.5+190*a,y+44),Color(C.ac,a),1.6)
func radio(W:float,H:float)->void:
	var L:Array=g.war.line; if L.is_empty(): return
	var u:float=(Time.get_ticks_msec()-L[2])*.001; var life:float=5.0+L[1].length()*.075; if u>life: g.war.line=[]; return
	var a:=smoothstep(0,.25,u)*(1-smoothstep(life-.5,life,u)); var K:Array=Story.who(L[0]); var r:=Rect2(W-346+(1-a)*60,H-140,338,108); h.pans.append(r); h.draw_rect(r,Color(.04,.05,.06,.90*a)); h.draw_rect(Rect2(r.position,Vector2(3,108)),Color(K[2],a)); if a>.6: who(L[0],Rect2(r.position+Vector2(12,12),Vector2(72,72)))
	for i in 9: var hh:=3+9*absf(sin(now*9+i*1.3))*(1.0 if u<L[1].length()/45.0 else .15); h.draw_rect(Rect2(r.position+Vector2(14+i*8,99-hh),Vector2(5,hh)),Color(K[2],.8*a))
	t(r.position+Vector2(96,24),K[0],15,Color(K[2],a)); t(r.position+Vector2(104+wid(K[0],15),24),K[1],11,Color(GR,a),false); para(r.position+Vector2(96,44),L[1].left(int(u*45)),232,14,Color(WH,a),4)
func finish(W:float,H:float)->void: # man ket thuc nhiem vu
	var s:Sim=g.sim; var win:bool=s.over==s.me; var id:=int(g.war.cf.id); var C:Dictionary=Story.CH[id/5]; var M:Dictionary=Story.M[id]; if endT<0: endT=now
	var u:=now-endT; var a:=smoothstep(.2,.9,u); var ac:Color=C.ac if win else Color(1,.36,.28); var fin:bool=win and id%5==4; var RP:Dictionary=g.war.rep; var vr:bool=win and RP.has("up") and RP.up.size()+RP.lost.size()+RP.new.size()>0; var ht:=430.0+(92 if vr else 0); var y:=H*.5-ht*.5
	h.draw_rect(Rect2(0,0,W,H),Color(0,0,0,.55*a)); cover(Biome.ORDER[id/5],Rect2(0,y,W,ht),(Color(.42,.42,.44,a) if win else Color(.40,.16,.14,a)),1.05); quad(Rect2(0,y,W,ht),Color(0,0,0,.25*a),Color(0,0,0,.25*a),Color(0,0,0,.85*a),Color(0,0,0,.85*a)); h.draw_rect(Rect2(W*.5-W*.5*a,y,W*a,3),ac); h.draw_rect(Rect2(W*.5-W*.5*a,y+ht-3,W*a,3),ac)
	t(Vector2(0,y+48),ls("CHƯƠNG %s HOÀN THÀNH"%C.r if fin else "CHƯƠNG %s · PHẦN %d"%[C.r,id%5+1]),16,Color(ac,a),true,1,W); t(Vector2(0,y+108),("TRẠM SỐ %s ĐÃ PHÁT SÓNG"%["MỘT","HAI","BA","BỐN","NĂM"][id/5] if fin else M.n) if win else "THẤT BẠI",54,Color(WH,a),true,1,W)
	if win:
		for i in 3:
			var k:=clampf((u-.8-i*.28)*4,0,1); star(Vector2(W*.5+(i-1)*62,y+154),lerpf(44,22,k) if k>0 else 22.0,k>0 and g.war.stars>i,Color(1,.84,.42,k))
			if k<=0 or g.war.stars<=i: star(Vector2(W*.5+(i-1)*62,y+154),22,false,WH)
	else: t(Vector2(0,y+156),"Tiểu đoàn Sói phải lùi lại. Thử cách khác xem.",17,Color(GR,a),false,1,W)
	var S:=[["Thời gian","%d:%02d"%[int(s.time)/60,int(s.time)%60]],["Ta mất","%d người"%s.lost[s.me]],["Địch mất","%d người"%s.lost[1-s.me]],["Cứu sống","%d người"%s.stat.healed]]
	for i in 4: var x:=W*.5-320+i*160; t(Vector2(x,y+214),S[i][1],24,Color(WH,a),true,1,160); t(Vector2(x,y+234),S[i][0],13,Color(GR,a),false,1,160)
	var q:Array=["vy" if not fin else M.end[0],C.out] if fin and u>7 else M.end
	if win: who(q[0],Rect2(W*.5-330,y+256,72,72)); t(Vector2(W*.5-244,y+274),Story.WHO[q[0]][0],15,Color(Story.WHO[q[0]][2],a)); para(Vector2(W*.5-244,y+298),typed(q[1],endT+(7.0 if fin and u>7 else 1.2),45),580,17,Color(WH,a),2)
	if vr: # doi len cap, doi moi, doi da mat
		var ry:=y+356.0; h.draw_rect(Rect2(W*.5-330,ry-20,660,1),Color(1,1,1,.14*a)); var rows:=[]
		if RP.up.size()>0: rows.append(["Lên cấp",", ".join(RP.up.map(func(q): return "%s (%s)"%[q[0].n,Doi.SK[q[0].k][q[1]-1][0]])),Color(1,.84,.42)])
		if RP.new.size()>0: rows.append(["Vào tiểu đoàn",", ".join(RP.new.map(func(q): return q.n)),C.ac])
		if RP.lost.size()>0: rows.append(["Hy sinh",", ".join(RP.lost.map(func(q): return "%s (%s)"%[q.n,Doi.RANK[Doi.lv(q.xp)].to_lower()])),Color(1,.45,.36)])
		for i in rows.size(): t(Vector2(W*.5-330,ry+4+i*24),rows[i][0],14,Color(rows[i][2],a)); t(Vector2(W*.5-220,ry+4+i*24),rows[i][1],14,Color(WH,a),false,0,550)
	var A:=[["again","Đánh lại"],["pg:camp","Các chương"],["menu","Về menu"]]; if win and id<Story.M.size()-1: A.push_front(["mi:%d"%(id+1),"Chương %s"%Story.CH[id/5+1].r if fin else "Phần tiếp theo"])
	var bx:=W*.5-A.size()*96; for i in A.size(): btn(Rect2(bx+i*192,y+ht-72,182,46),A[i][0],A[i][1],ac if i==0 else WH,17,u>.6,i==0)
