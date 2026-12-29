class_name HudStory
# Giao dien cot truyen: chon chuong, ban do tac chien, the xuat kich, tieu de dau tran, bo dam, man ket thuc
var h:Hud; var g; var art:={}; var face:Texture2D; var w:=[1.0,1.0,1.0,1.0,1.0,1.0]; var now:=0.0; var dt:=0.0; var ch:=-1; var mi:=0; var chT:=0.0; var miT:=0.0; var dep:=-1; var depT:=0.0; var ff:Font; var fb:Font; var endT:=-1.0; var last:=0
const WH:=Color(.95,.95,.92); const GR:=Color(.72,.74,.74)
func setup(hud:Hud)->void:
	h=hud; g=h.g; last=Time.get_ticks_msec()
	if not OS.has_feature("windows"): # trinh duyet, dien thoai khong co Bahnschrift: bop ngang phong san co cho vua cac khung
		for b in [false,true]:
			var v:=FontVariation.new(); v.base_font=h.f; v.variation_transform=Transform2D(Vector2(.88,0),Vector2(0,1),Vector2.ZERO); v.variation_embolden=.75 if b else 0.0; v.spacing_glyph=-1
			if b: fb=v
			else: ff=v
		return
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
	if k=="vong": k="tro"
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
	for i in w.size(): tot+=w[i]
	var x:=x0; var U:=(W-68-SL)/tot; var R:=[]
	for i in w.size():
		R.append([x,x+w[i]*U])
		if g.mouse.y>top and g.mouse.y<bot and g.mouse.x>x+SL*.5 and g.mouse.x<x+w[i]*U+SL*.5: hv=i
		x+=w[i]*U
	var sel:=hv if hv>=0 else act; var bk:String=Biome.ART[sel]; cover(bk,Rect2(0,0,W,H),Color(.20,.21,.24),1.12,Vector2(sin(now*.05),0)); h.draw_rect(Rect2(0,0,W,H),Color(.02,.03,.04,.55))
	t(Vector2(44,56),ls("CỐT TRUYỆN"),15,Story.CH[sel].ac); t(Vector2(42,98),"Sáu chương, một dải sóng",38)
	for i in w.size(): mast(Vector2(W-334+i*34,56),Cfg.v.camp>=(i+1)*5,Story.CH[i].ac)
	t(Vector2(W-118,62),"%d"%Story.total(),24,Color(1,.84,.42),true,2,34); star(Vector2(W-68,54),9,true,Color(1,.84,.42)); t(Vector2(W-54,62),str(Story.M.size()*3),13,GR)
	t(Vector2(W-318,98),"%d / %d chương đã xong"%[Cfg.v.camp/5,w.size()],14,GR,false,2,274)
	for i in w.size():
		w[i]=lerpf(w[i],3.0 if i==sel else 1.0,1-exp(-dt*9)); var C:Dictionary=Story.CH[i]; var a:float=R[i][0]+4; var b:float=R[i][1]-4; var op:=Story.open(i); var k:=clampf((w[i]-1)/2.1,0,1); var on:=i==sel
		var P:=PackedVector2Array([Vector2(a+SL,top),Vector2(b+SL,top),Vector2(b,bot),Vector2(a,bot)]); var cx:=(a+b+SL)*.5; var cy:=(top+bot)*.5; var sc:=maxf((bot-top)/720,(W*.52)/1280)*(1.16-.06*k); var uv:=PackedVector2Array()
		for p in P: uv.append(Vector2(.5+(p.x-cx)/(1280*sc)+sin(now*.12+i)*.012,.5+(p.y-cy)/(720*sc)))
		h.draw_polygon(P,PackedColorArray([Color(.62,.62,.62).lerp(Color.WHITE,k) if op else Color(.17,.18,.20)]),uv,tex(Biome.ART[i]))
		if on and op: fall(Biome.ART[i],Rect2(a+SL,top+4,maxf(b-a-SL,10),bot-top-8),46,k)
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
	else: t(Vector2(W-424,H-44),"Bạn đã chơi hết cốt truyện. Cảm ơn bạn.",16,Color(1,.84,.42),true,2,380)
# ---------------- trang mot chuong
func open(id:int)->void:
	mi=clampi(id,0,Story.M.size()-1)
	if ch!=mi/5: ch=mi/5; chT=now
	miT=now
func first(c:int)->int: return clampi(Cfg.v.camp,c*5,c*5+4) if Cfg.v.camp<c*5+5 else c*5
func who(k:String,r:Rect2)->void:
	if face==null: face=ImageTexture.create_from_image(MB.img("portrait.png"))
	h.draw_texture_rect_region(face,r,Rect2(["vy","lam","bach","kor","radek","ilma","voss","brandt"].find("kor" if k=="korvin" else k)*256,0,256,256)); h.draw_rect(r,Color(Story.who(k)[2],.9),false,1.6)
func typed(s:String,t0:float,sp:=70.0)->String: return s.left(int((now-t0)*sp))
func chapter(W:float,H:float)->void:
	if ch<0: open(cur())
	var C:Dictionary=Story.CH[ch]; var bk:String=Biome.ART[ch] if ch<5 else Biome.rg(mi); var M:Dictionary=Story.M[mi]; var ac:Color=C.ac; var a:=clampf((now-chT)*2.2,0,1); var e:=1-pow(1-a,3)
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
# ---------------- chon doi hinh truoc tran: ben trai la cho, ben phai la cac doi vao duoc cho dang chon. Bam mot doi la doi, hoac keo tha
const ROLE:={rifle="Chiếm điểm, ném lựu đạn",mg="Ghìm địch từ xa",at="Phá xe địch",eng="Đào hào, phá công trình",tank="Hỏa lực mạnh nhất",apc="Chở lính, bắn yểm trợ"}
var lo:=[]; var lom:=-1; var sl:=0; var hv:=-1; var doT:=0.0; var dg:=-1; var dgp:=Vector2.ZERO; var fl:=-1; var flT:=-9.0 # dg: doi dang keo, fl: cho vua doi
func pick_open(id:int)->void: mi=clampi(id,0,Story.M.size()-1); lo=Doi.auto(mi); lom=mi; doT=now; dg=-1; var S:=slots(); sl=S[0] if S.size()>0 else -1
func slots()->Array:
	var o:=[]; var L:Array=Story.M[mi].me; for i in L.size(): if Doi.slot(L[i]): o.append(i)
	return o
func need(i:int)->String: return Story.M[mi].me[i][0]
func pick_slot(i:int)->void: sl=i; dg=lo[i]; dgp=g.mouse
func pick_vet(id:int)->void: dg=id; dgp=g.mouse; if id<0: put(sl,-1)
func put(i:int,id:int)->void: # dua doi vao cho i; dang o cho khac thi hai cho doi nhau
	if i<0: return
	if id>0:
		var r=Doi.by(id); if r==null or not Doi.fits(r.k,need(i)): return
		var at:=lo.find(id)
		if at>=0 and at!=i: var o=Doi.by(lo[i]) if lo[i]>0 else null; lo[at]=lo[i] if o!=null and Doi.fits(o.k,need(at)) else -1
	lo[i]=id; sl=i; fl=i; flT=now
func dragging()->bool: return dg>0 and dgp.distance_to(g.mouse)>10
func drop()->void: # nha chuot: keo toi mot cho thi vao cho do, con bam tai cho thi vao cho dang chon
	if dg<0: return
	var id:=dg; var far:=dragging(); dg=-1; var on:=""
	for b in h.btn: if b[0].has_point(g.mouse): on=b[1]; break
	if far:
		if on.begins_with("ds:"): put(int(on.substr(3)),id)
	elif on.begins_with("dv:"): put(sl,id)
	if on.begins_with("d"): g.fx.ui("click",-6)
func chev(p:Vector2,n:int,c:=Color(1,.84,.42),z:=1.0)->void: # vach cap bac
	for i in n: var q:=p+Vector2(0,-i*4.6*z); h.draw_polyline(PackedVector2Array([q+Vector2(-5,2)*z,q+Vector2(0,-2)*z,q+Vector2(5,2)*z]),c,2.0*z,true)
func box(r:Rect2,ac:Color,on:bool,al:=1.0)->bool:
	var hh:bool=r.has_point(g.mouse) and al>.9; h.draw_rect(r,Color(ac.r*.24,ac.g*.24,ac.b*.24,.96) if on else Color(.09,.10,.11,.96) if hh else Color(.05,.06,.07,.86*al)); h.draw_rect(r,Color(ac,1.0 if on else (.8 if hh else .24*al)),false,2.0 if on else 1.0); return hh
func badge(p:Vector2,n:int,c:Color,on:bool)->void: h.draw_circle(p,11,c if on else Color(c,.22)); t(p+Vector2(-11,5),str(n),13,Color(.05,.05,.06) if on else c,true,1,22)
func vcard(r:Rect2,o,ac:Color,S:Array)->void: # o==null: doi tan binh
	var on:bool=sl>=0 and (lo[sl]==o.id if o!=null else lo[sl]<0); var hh:=box(r,ac,on); var k:String=o.k if o!=null else need(sl); var p:=r.position
	h.icon(k,p+Vector2(24,25),ac if on else WH,1.2)
	if o==null: t(p+Vector2(48,21),"Đội tân binh",16); t(p+Vector2(48,39),"%s, chưa có kinh nghiệm"%Sim.KIND[k][0],12,GR,false,0,r.size.x-54)
	else:
		if hh: hv=o.id
		var l:=Doi.lv(o.xp); t(p+Vector2(48,21),o.n,16); t(p+Vector2(48,39),"%s · %s"%[Sim.KIND[k][0],Doi.RANK[l].to_lower()],12,GR,false,0,r.size.x-54); chev(p+Vector2(r.size.x-16,40),l)
		var at:=lo.find(o.id); if at>=0 and not on: t(p+Vector2(r.size.x-108,20),"đang ở chỗ %d"%(S.find(at)+1),12,ac,false,2,100)
	if on: t(p+Vector2(r.size.x-108,20),"đang chọn",12,ac,true,2,100)
	elif hh and (o==null or lo.find(o.id)<0): t(p+Vector2(r.size.x-108,20),"bấm để dùng",12,WH,true,2,100)
	h.btn.append([r,"dv:%d"%(o.id if o!=null else -1),true])
func squad_page(W:float,H:float)->void:
	if lom!=mi: pick_open(mi)
	var C:Dictionary=Story.CH[mi/5]; var bk:String=Biome.rg(mi); var M:Dictionary=Story.M[mi]; var ac:Color=C.ac; hv=-1; var S:=slots(); var R:Array=Doi.list().duplicate(); R.sort_custom(func(a,b): return a.xp>b.xp)
	h.draw_rect(Rect2(0,0,W,H),Color.BLACK); cover(bk,Rect2(0,0,W,H),Color(.45,.45,.47),1.08,Vector2(sin(now*.045)*.6,0)); fall(bk,Rect2(0,0,W,H),50,.6); h.draw_rect(Rect2(0,0,W,H),Color(.02,.03,.04,.70))
	t(Vector2(60,40),ls("CHƯƠNG %s · PHẦN %d"%[C.r,mi%5+1]),13,ac); t(Vector2(58,80),M.n,34)
	t(Vector2(60,106),"Máy đã xếp sẵn. Bấm XUẤT KÍCH để vào trận ngay, hoặc đổi đội ở dưới." if R.size()>0 else "Trận này toàn đội mới. Thắng thì đội còn sống sẽ đi tiếp cùng bạn.",15,Color(.86,.86,.84),false)
	# ben trai: cac cho
	t(Vector2(60,146),"Đội ra trận",20); t(Vector2(60,146),"1. Bấm một chỗ",14,ac,true,2,430)
	var held=Doi.by(dg) if dragging() else null
	for j in S.size():
		var i:int=S[j]; var r:=Rect2(60+(j%2)*219,158+(j/2)*54,211,48); var o=Doi.by(lo[i]) if lo[i]>0 else null; var k:String=o.k if o!=null else need(i); var ok:bool=held==null or Doi.fits(held.k,need(i)); var on:bool=sl==i if held==null else ok and r.has_point(g.mouse)
		if box(r,ac,on,1.0 if ok else .4) and o!=null: hv=o.id
		if held!=null and ok: h.draw_rect(r.grow(2),Color(ac,.5+.4*sin(now*7)),false,1.6)
		if fl==i and now-flT<.7: h.draw_rect(r,Color(1,1,1,.32*(1-(now-flT)/.7)))
		badge(r.position+Vector2(18,24),j+1,ac,on); h.icon(k,r.position+Vector2(48,24),WH if o!=null else GR,1.05); t(r.position+Vector2(70,21),o.n if o!=null else "Tân binh",16,WH if o!=null else Color(.72,.74,.74)); t(r.position+Vector2(70,38),Sim.KIND[k][0],12,GR,false); if o!=null: chev(r.position+Vector2(195,30),Doi.lv(o.xp))
		h.btn.append([r,"ds:%d"%i,true])
	var y:=158.0+ceilf(S.size()/2.0)*54; var ex:int=M.me.size()-S.size(); if ex>0: t(Vector2(60,y+13),"Thêm %d đơn vị có sẵn của phần này."%ex,13,GR,false); y+=22
	# chi huy dich
	var F:Dictionary=Tuong.T[M.get("foe",Tuong.CH[mini(mi/5,4)])]; var fy:=maxf(y+8,508.0); var fr:=Rect2(60,fy,430,112); h.draw_rect(fr,Color(.05,.04,.045,.88)); h.draw_rect(Rect2(fr.position,Vector2(4,112)),Color(1,.36,.28)); who(M.get("foe",Tuong.CH[mini(mi/5,4)]),Rect2(fr.position+Vector2(16,14),Vector2(84,84)))
	t(fr.position+Vector2(114,24),"Địch: %s \"%s\""%[F.n,F.nick],16,Color(1,.62,.5)); para(fr.position+Vector2(114,43),F.d,306,13,Color(.86,.86,.84),2); para(fr.position+Vector2(114,80),"Cách trị: "+F.tip,306,13,ac,2)
	# ben phai: cac doi vao duoc cho dang chon
	var x0:=520.0; var ww:=W-60-x0; var cw:=(ww-16)/3.0; var D:Array=Doi.data().f; h.draw_rect(Rect2(x0-14,120,ww+28,508),Color(.02,.03,.035,.55))
	if sl>=0:
		var k:=need(sl); t(Vector2(x0,146),"Chỗ %d: %s"%[S.find(sl)+1,Sim.KIND[k][0]],20); t(Vector2(x0+wid("Chỗ %d: %s"%[S.find(sl)+1,Sim.KIND[k][0]],20)+14,146),ROLE[k],14,GR,false); t(Vector2(x0,146),"2. Bấm đội muốn dùng, hoặc kéo sang trái",14,ac,true,2,ww)
		var A:=R.filter(func(q): return q.k==k); var B:=R.filter(func(q): return q.k!=k and Doi.fits(q.k,k)); var L:=[null]+A; y=158
		for j in L.size(): vcard(Rect2(x0+(j%3)*(cw+8),y+(j/3)*54,cw,48),L[j],ac,S)
		y+=ceilf(L.size()/3.0)*54
		if B.size()>0:
			t(Vector2(x0,y+17),"Loại khác cũng vào được chỗ này",14,Color(.80,.81,.80)); y+=26
			for j in B.size(): vcard(Rect2(x0+(j%3)*(cw+8),y+(j/3)*54,cw,48),B[j],ac,S)
		elif A.is_empty(): para(Vector2(x0,y+24),"Tiểu đoàn chưa có %s nào. Thắng một trận có loại này và giữ họ sống, lần sau họ sẽ hiện ở đây."%Sim.KIND[k][0].to_lower(),ww,15,GR,3)
	# chi tiet doi dang tro toi, khong thi doi o cho dang chon
	var o=Doi.by(hv) if hv>0 else (Doi.by(lo[sl]) if sl>=0 and lo[sl]>0 else null); var dy:=546.0
	if o!=null:
		var l:=Doi.lv(o.xp); h.draw_line(Vector2(x0,dy),Vector2(x0+ww,dy),Color(1,1,1,.16)); t(Vector2(x0,dy+25),o.n,18); t(Vector2(x0,dy+44),"Đội trưởng %s · hạ %d · %d trận"%[o.l,o.kl,o.tr],12,GR,false,0,218); t(Vector2(x0,dy+64),"Đã lên cấp cao nhất" if l>=3 else "Còn %d kinh nghiệm để lên cấp"%ceil(Doi.XP[l+1]-o.xp),12,Color(1,.84,.42),false)
		for i in 3: var op:=l>i; var p:=Vector2(x0+232,dy+23+i*22); chev(p+Vector2(8,-2),i+1,Color(1,.84,.42) if op else Color(1,1,1,.28),.7); t(p+Vector2(26,2),Doi.SK[o.k][i][0],14,WH if op else Color(.55,.57,.58)); t(p+Vector2(136,2),Doi.SK[o.k][i][1]+("" if op else " (chưa mở)"),13,GR if op else Color(.50,.52,.53),false,0,ww-370)
	btn(Rect2(60,H-62,130,42),"pg:chap","Quay lại",WH,16); btn(Rect2(200,H-62,160,42),"da:auto","Để máy xếp lại",WH,16,R.size()>0)
	t(Vector2(380,H-45),"Thắng: đội còn sống lên kinh nghiệm. Thua: đội hình trở lại như cũ.",13,GR,false)
	if D.size()>0: t(Vector2(380,H-26),"Đã hy sinh: "+", ".join(D.slice(0,3).map(func(q): return q.n))+(" và %d đội khác"%(D.size()-3) if D.size()>3 else ""),13,Color(1,.56,.46),false,0,W-720)
	btn(Rect2(W-320,H-68,260,50),"go:camp:%d"%mi,"XUẤT KÍCH",ac,22,true,true)
	if held!=null: var q:=Rect2(g.mouse+Vector2(8,8),Vector2(180,42)); h.draw_rect(q,Color(ac.r*.3,ac.g*.3,ac.b*.3,.96)); h.draw_rect(q,ac,false,1.6); h.icon(held.k,q.position+Vector2(22,21),WH,1.0); t(q.position+Vector2(44,26),held.n,16)
func card(W:float,H:float,id:int,al:float)->void:
	var C:Dictionary=Story.CH[id/5]; var M:Dictionary=Story.M[id]; cover(Biome.rg(id),Rect2(0,0,W,H),Color(.42,.42,.44,al),1.06); h.draw_rect(Rect2(0,H*.5-92,W,184),Color(0,0,0,.62*al))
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
	var a:=smoothstep(0,.25,u)*(1-smoothstep(life-.5,life,u)); var K:Array=Story.who(L[0]); var r:=Rect2(W-346-(92 if g.touch else 0)+(1-a)*60,H-(260 if g.touch else 140),338,108); h.pans.append(r); h.draw_rect(r,Color(.04,.05,.06,.90*a)); h.draw_rect(Rect2(r.position,Vector2(3,108)),Color(K[2],a)); if a>.6: who(L[0],Rect2(r.position+Vector2(12,12),Vector2(72,72)))
	for i in 9: var hh:=3+9*absf(sin(now*9+i*1.3))*(1.0 if u<L[1].length()/45.0 else .15); h.draw_rect(Rect2(r.position+Vector2(14+i*8,99-hh),Vector2(5,hh)),Color(K[2],.8*a))
	t(r.position+Vector2(96,24),K[0],15,Color(K[2],a)); t(r.position+Vector2(104+wid(K[0],15),24),K[1],11,Color(GR,a),false); para(r.position+Vector2(96,44),L[1].left(int(u*45)),232,14,Color(WH,a),4)
func finish(W:float,H:float)->void: # man ket thuc nhiem vu
	var s:Sim=g.sim; var win:bool=s.over==s.me; var id:=int(g.war.cf.id); var C:Dictionary=Story.CH[id/5]; var M:Dictionary=Story.M[id]; if endT<0: endT=now
	var u:=now-endT; var a:=smoothstep(.2,.9,u); var ac:Color=C.ac if win else Color(1,.36,.28); var fin:bool=win and id%5==4; var RP:Dictionary=g.war.rep; var vr:bool=win and RP.has("up") and RP.up.size()+RP.lost.size()+RP.new.size()>0; var ht:=430.0+(92 if vr else 0); var y:=H*.5-ht*.5
	h.draw_rect(Rect2(0,0,W,H),Color(0,0,0,.55*a)); cover(Biome.rg(id),Rect2(0,y,W,ht),(Color(.42,.42,.44,a) if win else Color(.40,.16,.14,a)),1.05); quad(Rect2(0,y,W,ht),Color(0,0,0,.25*a),Color(0,0,0,.25*a),Color(0,0,0,.85*a),Color(0,0,0,.85*a)); h.draw_rect(Rect2(W*.5-W*.5*a,y,W*a,3),ac); h.draw_rect(Rect2(W*.5-W*.5*a,y+ht-3,W*a,3),ac)
	t(Vector2(0,y+48),ls("CHƯƠNG %s HOÀN THÀNH"%C.r if fin else "CHƯƠNG %s · PHẦN %d"%[C.r,id%5+1]),16,Color(ac,a),true,1,W); t(Vector2(0,y+108),(("TRẠM SỐ %s ĐÃ PHÁT SÓNG"%["MỘT","HAI","BA","BỐN","NĂM"][id/5] if id<25 else "HẾT CHIẾN TRANH") if fin else M.n) if win else "THẤT BẠI",54,Color(WH,a),true,1,W)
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
# ---------------- huan luyen va cach choi: ve chuot, phim
var sb:=StyleBoxFlat.new()
func rr(r:Rect2,c:Color,rad:=6,bc:=Color(0,0,0,0),bw:=0)->void: sb.bg_color=c; sb.set_corner_radius_all(rad); sb.border_color=bc; sb.set_border_width_all(bw); sb.anti_aliasing=true; h.draw_style_box(sb,r)
func cap(p:Vector2,s:String,on:=false,sz:=Vector2(30,30))->void: rr(Rect2(p,sz),YL if on else Color(.16,.18,.20),6,Color(.62,.64,.64),1); t(p+Vector2(0,sz.y*.5+6),s,16 if s.length()<3 else 13,Color(.06,.06,.07) if on else WH,true,1,sz.x)
const YL:=Color(1,.80,.30)
func mice(p:Vector2,k:String)->void: # chuot 34x48, sang nut can bam
	var u:=fmod(now,1.3)/1.3; var hit:=u<.45; if k=="drag": p.x+=smoothstep(.2,.8,u)*22-11
	rr(Rect2(p,Vector2(36,50)),Color(.13,.15,.17),17,Color(.80,.82,.82),2); var c:=YL if hit or k=="drag" else Color(YL,.45)
	if k in ["lmb","drag"]: h.draw_colored_polygon(PackedVector2Array([p+Vector2(3,20),p+Vector2(4,12),p+Vector2(9,5),p+Vector2(16.5,3),p+Vector2(16.5,20)]),c)
	if k=="rmb": h.draw_colored_polygon(PackedVector2Array([p+Vector2(33,20),p+Vector2(32,12),p+Vector2(27,5),p+Vector2(19.5,3),p+Vector2(19.5,20)]),c)
	h.draw_line(p+Vector2(18,2),p+Vector2(18,21),Color(.80,.82,.82),1.5); h.draw_line(p+Vector2(2,21),p+Vector2(34,21),Color(.80,.82,.82),1.5); rr(Rect2(p+Vector2(15,8),Vector2(6,10)),YL if k=="wheel" else Color(.5,.52,.53),3)
	if k=="wheel": var y:=sin(now*4)*3; for z in [-1,1]: h.draw_polyline(PackedVector2Array([p+Vector2(46,25+z*7+z*y),p+Vector2(52,25+z*14+z*y),p+Vector2(58,25+z*7+z*y)]),YL,2.5,true)
func deed(p:Vector2,k:String,key:="")->void: # hinh thao tac trong o 72x60
	match k:
		"wasd": var n:=int(now*1.6)%4; for i in 4: cap(p+[Vector2(21,0),Vector2(-9,32),Vector2(21,32),Vector2(51,32)][i],"WASD"[i],i==n,Vector2(28,28))
		"key": cap(p+Vector2(14,8),Cfg.key(key),fmod(now,1.2)<.6,Vector2(44,44))
		"wait": for i in 3: h.draw_circle(p+Vector2(18+i*18,31),4.5,Color(YL,.35+.65*maxf(0,sin(now*4-i*.9))))
		"ok": pass
		"tap","hold","pan","swipe","pinch": finger(p+Vector2(36,20),k)
		_: mice(p+Vector2(18,5),k)
func finger(p:Vector2,k:String)->void: # dau ngon tay tron, vong song cho biet cham, giu, keo, chum
	var u:=fmod(now,1.5)/1.5; var A:=[p]; var e:=smoothstep(.15,.8,u)*30-15
	if k=="pan" or k=="swipe": A=[p+Vector2(e,0)]; h.draw_line(p-Vector2(22,0),p+Vector2(22,0),Color(YL,.5),2)
	if k=="pinch": A=[p-Vector2(16+e*.6,0),p+Vector2(16+e*.6,0)]
	for q in A:
		if k=="tap": h.draw_arc(q,8+u*18,0,TAU,24,Color(YL,1-u),2.5,true)
		if k=="hold": h.draw_arc(q,20,-PI/2,-PI/2+TAU*minf(1,u*1.3),28,YL,4,true)
		rr(Rect2(q-Vector2(9,9),Vector2(18,38)),Color(.86,.84,.80),9,Color(0,0,0,.5),1); rr(Rect2(q-Vector2(5,6),Vector2(10,10)),Color(1,.95,.9),4)
func arrow(p:Vector2,c:Color,dir:=Vector2.DOWN)->void: # mui ten nhun, dau nhon tai p
	var q:=p-dir*(6+absf(sin(now*4))*10); var n:=Vector2(-dir.y,dir.x); var a:=PackedVector2Array([q,q-dir*17+n*15,q-dir*17+n*6,q-dir*36+n*6,q-dir*36-n*6,q-dir*17-n*6,q-dir*17-n*15]); h.draw_colored_polygon(a,c); a.append(a[0]); h.draw_polyline(a,Color(0,0,0,.75),1.6,true)
func tutor(W:float,H:float,T:Tutor)->void:
	if T.i>=T.N.size(): return
	var D:=T.now(); var c:=Color(1,.42,.3) if D.get("bad",false) else YL; var wait:bool=D.act=="wait"
	# chi vao dung cho
	var P=null; var up:float=D.get("up",0.0)
	if D.has("q") and D.q!=null:
		var s:bool=D.q is Squad; P=(D.q.center() if s else D.q.pos); h.ring(P*Vector3(1,0,1),3.6 if s else 4.6,Color(c,.9),2.5); up=4.9 if s else 5.4
	elif D.has("at"): P=D.at; for k in 2: h.ring(P,D.r*(1.0-.12*k*absf(sin(now*3))),Color(c,.95-.5*k),3.0 if k==0 else 1.6)
	if D.has("to"): var a:Vector2=h.scr(D.at); var b:Vector2=h.scr(D.to); h.draw_dashed_line(a,b,YL,4,12); h.draw_circle(b,7,YL); h.draw_circle(a.lerp(b,smoothstep(.1,.9,fmod(now,1.6)/1.6)),6,Color.WHITE)
	if P!=null and not wait:
		var p:Vector2=h.scr(P+Vector3(0,up,0)); var R:=Rect2(Vector2(210,190),Vector2(W-440,H-300))
		if R.has_point(p): arrow(p,c)
		else: # ngoai man hinh: mui ten o mep, nhac cach nhin toi
			var o:=R.get_center(); var v:=(p-o).normalized(); arrow(o+v*minf(R.size.x*.5/maxf(.001,absf(v.x)),R.size.y*.5/maxf(.001,absf(v.y))),c,v)
	if D.has("b") and not wait:
		var B:=Rect2(W/2-190,8,380,46) if D.b=="ve" else Rect2(); for b in h.btn: if b[1]==D.b: B=b[0]
		if B.size.x>0:
			h.draw_rect(B.grow(3+2*sin(now*6)),YL,false,3)
			if D.b=="ve": arrow(Vector2(B.end.x+4,31),YL,Vector2.LEFT)
			elif B.position.x>W*.7: arrow(Vector2(B.position.x-4,B.get_center().y),YL,Vector2.RIGHT)
			else: arrow(Vector2(B.get_center().x,B.position.y-4),YL)
	# bang loi dan
	var pw:=640.0; var r:=Rect2(W/2-pw/2,64,pw,104); if r.position.x<202: r.position.x=202
	h.pans.append(r); rr(r,Color(.04,.05,.06,.94),8,Color(YL,.75),2); who("vy",Rect2(r.position+Vector2(12,12),Vector2(80,80)))
	t(r.position+Vector2(108,27),"%d/%d  %s"%[T.i+1,T.N.size(),T.N[T.i]],15,YL); para(r.position+Vector2(108,54),D.say,352,19,WH,2); deed(r.position+Vector2(480,22),D.act,D.get("key",""))
	if now-T.praise<1.6: t(r.position+Vector2(300,27),"Tốt lắm!",15,Color(.55,1,.6,clampf(1.6-(now-T.praise),0,1)),true,2,160)
	var q:=Rect2(r.end-Vector2(84,34),Vector2(74,24)); if D.act=="ok": btn(Rect2(r.position+Vector2(474,28),Vector2(152,40)),"tutok","Đã hiểu",YL,17,true,true)
	else: var o:bool=q.has_point(g.mouse); t(q.position+Vector2(0,17),"Bỏ qua",13,WH if o else GR,false,2,74); h.btn.append([q,"tutskip",true])
	for i in T.N.size(): h.draw_rect(Rect2(r.position+Vector2(108+i*28,86),Vector2(24,4)),YL if i<T.i else (Color(YL,.55+.45*sin(now*4)) if i==T.i else Color(1,1,1,.16)))
func tut_done(W:float,H:float)->void:
	h.draw_rect(Rect2(0,0,W,H),Color(0,0,0,.72)); var y:=H/2-190; t(Vector2(0,y),"Bạn đã sẵn sàng",44,WH,true,1,W); t(Vector2(0,y+32),"Bốn điều cần nhớ khi vào trận",17,YL,false,1,W)
	var A:=[["Giữ nhiều cờ hơn địch","Quân lực của họ tụt dần. Về 0 là bạn thắng."],["Luôn cho lính chỗ nấp","Trong nhà, trong hào hoặc sau tường."],["Rút lui trước khi quá muộn","Đội còn sống sẽ lên cấp và đi tiếp cùng bạn."],["Hết đạn thì về gần căn cứ","Đứng cạnh sở chỉ huy, kho hoặc xe tiếp tế."]]
	for i in 4: var r:=Rect2(W/2-330+(i%2)*336,y+58+(i/2)*88,324,78); rr(r,Color(.08,.09,.10,.95),8,Color(1,1,1,.18),1); h.draw_circle(r.position+Vector2(30,39),15,YL); t(r.position+Vector2(15,45),str(i+1),17,Color(.06,.06,.07),true,1,30); t(r.position+Vector2(58,32),A[i][0],17); para(r.position+Vector2(58,53),A[i][1],256,14,GR,2)
	btn(Rect2(W/2-330,y+254,324,52),"pg:camp","VÀO CỐT TRUYỆN",YL,20,true,true); btn(Rect2(W/2+6,y+254,156,52),"again","Tập lại",WH,17); btn(Rect2(W/2+174,y+254,156,52),"menu","Về menu",WH,17)
# ---------------- choi mang: mot trang cho ca app va trinh duyet
func maps_row(p:Vector2,w0:float,sel_:String,en:bool)->void:
	var cw:=(w0-32)/5.0
	for i in 5: var k:String=Biome.ORDER[i]; var r:=Rect2(p+Vector2(i*(cw+8),0),Vector2(cw,58)); var on:=sel_==k; cover(k,r,Color.WHITE if on else Color(.42,.42,.42)); h.draw_rect(r,YL if on else Color(1,1,1,.2),false,3 if on else 1); t(Vector2(r.position.x,r.end.y+18),Biome.NAME[k],13,WH if on else GR,on,1,cw); if en: h.btn.append([r,"mpn:"+k,true])
func mode_row(p:Vector2,w0:float,m:String,en:bool)->void: # chon kieu choi, roi ban do hoac do kho
	var cp:=Cdich.on(m); var co:=m.begins_with("hai") or cp; var L:=[["nm:2","CHIẾN DỊCH",cp],["nm:1","2 CHỐNG 2 MÁY",co and not cp],["nm:0","1 CHỌI 1",not co]]; var bw:=(w0-20)/3
	for i in 3:
		var r:=Rect2(p+Vector2(i*(bw+10),0),Vector2(bw,40)); rr(r,Color(YL,.95) if L[i][2] else Color(.09,.10,.11),6,Color(1,1,1,.2),1); t(r.position+Vector2(0,26),L[i][1],16,Color(.06,.06,.07) if L[i][2] else (WH if en else GR),true,1,bw)
		if en and not L[i][2]: h.btn.append([r,L[i][0],true])
	if not co: maps_row(p+Vector2(0,50),w0,m,en); return
	var q:=Rect2(p+Vector2(0,50),Vector2(w0*.34,76)); cover("hai" if not cp else Biome.rg(Cdich.R[Cdich.rid(m)].mp),q,Color.WHITE); h.draw_rect(q,YL,false,3); quad(Rect2(q.position.x,q.end.y-30,q.size.x,30),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,.85),Color(0,0,0,.85)); t(Vector2(q.position.x+10,q.end.y-9),"Bốn Cửa Ô" if not cp else Cdich.R[Cdich.rid(m)].n,15)
	if cp: var z:=q.end.x+14; t(Vector2(z,q.position.y+20),"Đã chiếm %d / 10 vùng"%Cdich.S().own.size(),18,YL); para(Vector2(z,q.position.y+42),"Hai bạn cùng chiếm dần một vành đai, quân sống sót đi tiếp. Bạn vào phòng rồi mới chọn vùng trên bản đồ lớn.",p.x+w0-z,14); return
	var x:=q.end.x+14; var dw:=(p.x+w0-x-18)/4; t(Vector2(x,q.position.y+14),"Hai máy địch đánh ở mức",14,GR,false); var lv:=int(m.substr(3))
	for i in 4: var r:=Rect2(x+i*(dw+6),q.position.y+26,dw,50); rr(r,Color(YL,.22) if i==lv else Color(.09,.10,.11),6,YL if i==lv else Color(1,1,1,.2),2 if i==lv else 1); t(r.position+Vector2(0,31),War.DIFF[i],15 if W_()>1200 else 13,WH if i==lv or en else GR,i==lv,1,dw); if en: h.btn.append([r,"nd:%d"%i,true])
func W_()->float: return h.size.x
func card_(r:Rect2,s:String)->void: rr(r,Color(.055,.065,.075,.93),10,Color(1,1,1,.14),1); t(r.position+Vector2(22,38),s,24)
func net_page(W:float,H:float)->void:
	h.draw_rect(Rect2(0,0,W,H),Color(.02,.03,.04,.80)); t(Vector2(60,70),"Chơi mạng",44); var L=Net.live; var x0:=60.0; var cw:=(W-144)/2.0; var x1:=x0+cw+24; var y:=98.0; var ch_:=H-98-150
	for e in h.eds.values(): if L!=null: e.visible=false
	if L==null:
		Net.look(); t(Vector2(W-470,66),"Tên của bạn",16,GR,false,2,130); h.field("name",Rect2(W-326,40,266,40)); var U:=Net.wsurl(Cfg.v.sv)
		card_(Rect2(x0,y,cw,ch_),"Tạo phòng"); t(Vector2(x0+22,y+64),("Chọn kiểu chơi. Hai máy cùng mạng thì bấm nút LAN." if not Net.web() else "Chọn kiểu chơi, tạo phòng, rồi gửi mã cho bạn bè."),15,GR,false); mode_row(Vector2(x0+22,y+78),cw-44,Net.mkey(g.mapk),true); y+=46
		btn(Rect2(x0+22,y+176,cw-44,60),"net:hostw","TẠO PHÒNG TRÊN MÁY CHỦ WEB" if W>1200 else "TẠO PHÒNG QUA WEB",YL,20,U!="",true); t(Vector2(x0+22,y+258),"Bạn bè vào được bằng máy tính, trình duyệt hoặc điện thoại." if U!="" else "Cần địa chỉ máy chủ web ở dòng cuối trang.",14,GR,false)
		var pr:=Rect2(x0+22,y+272,28,28); rr(pr,YL if Cfg.v.pub else Color(.1,.11,.12),5,Color(1,1,1,.5),1); if Cfg.v.pub: h.draw_polyline(PackedVector2Array([pr.position+Vector2(6,15),pr.position+Vector2(12,21),pr.position+Vector2(22,8)]),Color(.05,.05,.06),3,true)
		h.btn.append([Rect2(pr.position,Vector2(330,28)),"net:pub",true]); t(pr.position+Vector2(38,20),"Hiện phòng trong danh sách chung",15,WH,false)
		var hw:=(cw-54)*(.62 if Net.coop else 1.0)+(0.0 if Net.coop else 10.0)
		if not Net.web(): btn(Rect2(x0+22,y+312,hw,48),"net:host","TẠO PHÒNG CÙNG MẠNG (LAN)",YL if U=="" else WH,17,true,U==""); t(Vector2(x0+22,y+382),"Cùng Wi-Fi, cùng dây mạng, hoặc cùng VPN như Radmin, Tailscale.",14,GR,false)
		if Net.coop: btn(Rect2(x0+cw-22-(cw-54)*.38,y+312,(cw-54)*.38,48) if not Net.web() else Rect2(x0+22,y+312,cw-44,48),"pg:cd" if Net.camp else "go:hai","Mở bản đồ" if Net.camp else "Đồng đội là máy",WH,16)
		y-=46
		card_(Rect2(x1,y,cw,ch_),"Vào phòng"); h.field("ip",Rect2(x1+22,y+58,cw-44-152,48)); btn(Rect2(x1+cw-22-142,y+58,142,48),"net:join","Vào phòng",YL,18,true,true)
		t(Vector2(x1+22,y+140),"Phòng đang chờ",18,YL); var yy:=y+154; var R:=[]
		for q in Net.wrooms: R.append(["net:to:"+str(q.c),str(q.n).left(20),Net.mname(str(q.get("m",""))),"Web",int(q.get("v",0))==Net.VER])
		for ip in Net.rooms: R.append(["net:to:"+ip,("Phòng của "+Net.rooms[ip][3]) if Net.rooms[ip][3]!="" else ip,Net.mname(Net.rooms[ip][2]),"LAN",Net.rooms[ip][1]==Net.VER])
		if R.is_empty(): para(Vector2(x1+22,yy+22),"Chưa thấy phòng nào. Bạn có thể tạo phòng, hoặc nhập mã 5 ký tự mà bạn bè gửi.",cw-44,15)
		for q in R.slice(0,int((ch_-164)/54)): var r:=Rect2(x1+22,yy,cw-44,48); btn(r,q[0],"",WH,16,q[4]); t(r.position+Vector2(20,30),q[1],18,WH if q[4] else GR); t(r.position+Vector2(0,30),(q[2]+"   "+q[3]) if q[4] else "khác phiên bản",15,GR,false,2,r.size.x-20); yy+=54
		var by:=H-140; var c:=Color(.45,.85,.5) if Net.lobP>=0 else (Color(1,.75,.3) if U!="" else Color(.5,.5,.5)); h.draw_circle(Vector2(x0+8,by+20),6,c); t(Vector2(x0+24,by+26),"Máy chủ web",16)
		if Net.web(): t(Vector2(x0+140,by+26),Net.home_url().get_slice("://",1),16,GR,false)
		else: h.field("sv",Rect2(x0+130,by,420,40))
		t(Vector2(x0+(566 if not Net.web() else 460),by+26),"%d ms"%Net.lobP if Net.lobP>=0 else ("đang gọi..." if U!="" else "chưa đặt, vẫn chơi LAN được"),15,c,false)
	elif not L.inlob:
		card_(Rect2(x0,y,W-120,ch_),"Phòng đang chờ người chơi" if L.host else "Đang vào phòng"); for i in 3: h.draw_circle(Vector2(W-120+i*18,y+30),5,Color(YL,.3+.7*maxf(0,sin(now*4-i*.9))))
		if L.host and L.rel:
			t(Vector2(0,y+84),"Mã phòng",18,GR,false,1,W); t(Vector2(0,y+170),ls(L.code) if L.code!="" else "...",84,YL,true,1,W); if L.code!="": t(Vector2(0,y+206),Net.link(L.code),17,GR,false,1,W)
			btn(Rect2(W/2-260,y+230,250,54),"net:link","Chép đường dẫn",YL,19,L.code!="",true); btn(Rect2(W/2+10,y+230,250,54),"net:code","Chép mã",WH,19,L.code!=""); t(Vector2(0,y+316),"Gửi đường dẫn cho bạn bè. Mở bằng điện thoại hay máy tính đều vào thẳng phòng.",15,GR,false,1,W)
		elif L.host:
			var A:=Net.addrs(); t(Vector2(x0+22,y+70),"Máy kia cùng mạng chỉ cần mở Chơi mạng là thấy phòng này. Không thấy thì nhập địa chỉ dưới đây. Windows hỏi tường lửa thì cho phép cả hai loại mạng." if A.size()>0 else "Không thấy mạng nào. Hãy bật Wi-Fi hoặc VPN.",15,GR,false); var yy:=y+90
			for q in A.slice(0,5): rr(Rect2(x0+22,yy,520,46),Color(.09,.10,.11),6,Color(1,1,1,.15),1); t(Vector2(x0+38,yy+31),q[0],20); t(Vector2(x0+250,yy+30),q[1],15,GR,false); btn(Rect2(x0+556,yy,110,46),"net:cp:"+q[0],"Chép",WH,16); yy+=54
		if L.host: mode_row(Vector2(W/2-360,y+ch_-140),720,L.map,true)
		else: t(Vector2(0,y+ch_*.5),L.note,20,WH,true,1,W)
	else: # da du hai nguoi
		card_(Rect2(x0,y,W-120,ch_),"Đủ hai người"); var P:=[[Cfg.v.name,"Bạn",Hud.US],[L.pname,"Đồng đội" if L.co() else "Đối thủ",Hud.ALLY if L.co() else Hud.EN]]
		for i in 2: var r:=Rect2(W/2-440+i*460,y+64,420,104); rr(r,Color(P[i][2],.16),10,Color(P[i][2],.8),2); t(r.position+Vector2(24,46),P[i][0],28); t(r.position+Vector2(24,78),P[i][1]+(" · chủ phòng" if L.host==(i==0) else ""),16,GR,false)
		t(Vector2(0,y+126),"+" if L.co() else "VS",26,YL,true,1,W); mode_row(Vector2(W/2-360,y+184),720,L.map,L.host)
		if L.host: btn(Rect2(W/2-190,y+334,380,64),"net:go","BẮT ĐẦU",YL,24,true,true)
		else: t(Vector2(0,y+366),"Chờ chủ phòng bấm bắt đầu",20,YL,true,1,W)
	var ms_:String=Net.note if L==null else ""; if g.info!="": ms_=g.info
	t(Vector2(x0+220 if L!=null else x0+196,H-46),ms_.replace("\n"," "),16,YL,false)
	if L!=null: btn(Rect2(x0,H-76,200,48),"net:stop","Rời phòng",WH,17)
	else: btn(Rect2(x0,H-76,170,48),"pg:main","Quay lại",WH,17)
func pointer(c:Dictionary)->void: # con tro ve tay cho hinh dong trong sach
	var p:Vector2=c.p; var col:=YL if c.b!=2 else Color(.45,.85,1); if c.t<.5 or c.dn: h.draw_arc(p,8+40*minf(c.t,.5) if not c.dn else 13.0,0,TAU,28,Color(col,1 if c.dn else 1-c.t*2),4,true)
	h.draw_set_transform(p,0,Vector2(1.7,1.7)); var a:=PackedVector2Array([Vector2.ZERO,Vector2(0,17),Vector2(4,13.4),Vector2(7,19.6),Vector2(9.8,18.4),Vector2(7,12.4),Vector2(12,12)]); h.draw_colored_polygon(a,Color.WHITE); a.append(a[0]); h.draw_polyline(a,Color.BLACK,1.2,true); h.draw_set_transform(Vector2.ZERO)
	var S:Vector2=h.size; var k:=Vector2(S.x/2-22,S.y-(160.0 if g.sel.size()>0 and g.shown else 80.0))
	if c.kt<1.4 and c.key!="": cap(k,c.key,true,Vector2(46,46))
	elif c.t<1.0 or c.dn: rr(Rect2(k-Vector2(6,6),Vector2(66 if c.b==4 else 50,64)),Color(0,0,0,.65),8); mice(k,{1:"lmb",2:"rmb",4:"wheel"}.get(c.b,"lmb"))

