class_name HudCdich
# Ban do lon cua chien dich hai nguoi va man ket thuc tung vung
const YL:=Color(1,.80,.30); const WH:=Color(.95,.95,.92); const GR:=Color(.72,.74,.74); const OK:=Color(.30,.62,.98); const RED:=Color(.86,.27,.20)
var st:HudStory; var h:Hud; var g; var mr:=Rect2(); var k:=1.0; var redoT:=-99.0; var hov:=-1; var endT:=-1.0
func setup(s:HudStory)->void: st=s; h=s.h; g=s.g
func pt(i:int)->Vector2: return mr.position+Vector2(Cdich.R[i].pos[0],Cdich.R[i].pos[1])*k
func at(m:Vector2)->int: # vung nam duoi con tro
	var p:=(m-mr.position)/k; var C:=Cdich.cells()
	for i in C.size(): if Geometry2D.is_point_in_polygon(p,C[i]): return i
	return -1
func act(a:PackedStringArray)->void:
	var S:=Cdich.S(); var L=Net.live; if L and not L.host: return
	match a[1]:
		"m":
			var i:=at(g.mouse); if i>=0 and S.pend<0: Cdich.sel=i; if L and Cdich.open(i): L.pick("cd%d"%i)
		"d": S.d=int(a[2]); Cfg.save(); if L: L.cdset()
		"w":
			Cdich.reward(a[2]); if L: L.pick("cd%d"%Cdich.sel)
		"go": if Cdich.open(Cdich.sel): Cfg.save(); g.go({mode="hai",map="cd%d"%Cdich.sel})
		"moi": Net.coop=true; Net.camp=true; Cdich.fix(); g.page="net"
		"redo":
			if st.now-redoT>4: redoT=st.now; return
			redoT=-99; var d:int=S.d; Cfg.v.cd=Cdich.fresh(); Cfg.v.cd.d=d; Cfg.save(); Cdich.sel=0; if L: L.pick("cd0")
		"ve":
			if g.war.net: g.war.net.tolob()
			else: Cdich.back=true; g.go({})
func glyph(p:Vector2,win:String,c:Color,s:=1.0)->void: # hinh nho cho tung luat
	match win.split(":")[0]:
		"hold": h.draw_line(p+Vector2(-5,8)*s,p+Vector2(-5,-9)*s,c,2*s,true); h.draw_colored_polygon(PackedVector2Array([p+Vector2(-4,-9)*s,p+Vector2(8,-5)*s,p+Vector2(-4,-1)*s]),c)
		"wave": h.draw_colored_polygon(PackedVector2Array([p+Vector2(-8,-7)*s,p+Vector2(0,-10)*s,p+Vector2(8,-7)*s,p+Vector2(7,3)*s,p+Vector2(0,10)*s,p+Vector2(-7,3)*s]),c)
		"convoy": h.draw_rect(Rect2(p+Vector2(-10,-6)*s,Vector2(12,10)*s),c); h.draw_rect(Rect2(p+Vector2(3,-2)*s,Vector2(7,6)*s),c); h.draw_circle(p+Vector2(-6,6)*s,2.6*s,c); h.draw_circle(p+Vector2(6,6)*s,2.6*s,c)
		"raze": h.draw_circle(p+Vector2(-1,0)*s,8*s,c); h.draw_circle(p+Vector2(4,-3)*s,7*s,Color(.06,.07,.09))
		"kill": h.draw_line(p+Vector2(-7,5)*s,p+Vector2(9,-7)*s,c,3.4*s,true); h.draw_circle(p+Vector2(-4,5)*s,4.6*s,c)
		"hq": h.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-10)*s,p+Vector2(3,-3)*s,p+Vector2(10,-3)*s,p+Vector2(4.5,2)*s,p+Vector2(6.5,9)*s,p+Vector2(0,5)*s,p+Vector2(-6.5,9)*s,p+Vector2(-4.5,2)*s,p+Vector2(-10,-3)*s,p+Vector2(-3,-3)*s]),c)
func chips(x:float,y:float,w:float,n:String,c:Color,Q:Array)->void:
	h.draw_circle(Vector2(x+6,y+14),5,c); st.t(Vector2(x+18,y+19),n.left(14),14,c,true,0,112); var x0:=x+134; var cw:=(w-134)/Cdich.MAXQ
	for i in Cdich.MAXQ:
		var r:=Rect2(x0+i*cw,y,cw-5,28)
		if i>=Q.size(): h.draw_rect(r,Color(1,1,1,.06),false,1); continue
		st.rr(r,Color(c,.16),5,Color(c,.5),1); h.icon(Q[i].k,r.position+Vector2(14,14),WH,.8); st.t(r.position+Vector2(28,19),Q[i].n,12,WH,true,0,cw-52); st.chev(r.position+Vector2(r.size.x-11,18),Doi.lv(Q[i].xp),YL,.75)
func draw(W:float,H:float)->void:
	var L=Net.live; var S:=Cdich.S(); var me:bool=L==null or L.host; if me: Cdich.fix_view()
	elif Cdich.on(L.map): Cdich.sel=Cdich.rid(L.map)
	var sel:=Cdich.sel; var Q:Dictionary=Cdich.R[sel]; var pw:=clampf(W*.29,330,430); var cur:String=Biome.rg(Q.mp)
	st.cover(cur,Rect2(0,0,W,H),Color(.13,.15,.18),1.1); h.draw_rect(Rect2(0,0,W,H),Color(.02,.03,.045,.72))
	st.t(Vector2(44,44),st.ls("CHIẾN DỊCH HAI NGƯỜI"),14,YL); st.t(Vector2(42,82),"Vành đai mười vùng",32); st.t(Vector2(W-pw-60,82),"Đã chiếm %d / 10"%S.own.size(),18,YL,true,2,200)
	var top:=96.0; var bot:=H-176.0; k=minf((W-pw-84)/930.0,(bot-top)/560.0); mr=Rect2(Vector2(34+(W-pw-84-930*k)*.5-25*k,top+(bot-top-560*k)*.5),Vector2(1000,560)*k)
	hov=at(g.mouse) if me and not g.touch else -1; var C:=Cdich.cells()
	var sea:=PackedVector2Array(); for p in Cdich.LAND: sea.append(mr.position+(p+Vector2(5,9))*k)
	h.draw_colored_polygon(sea,Color(0,0,0,.5))
	for i in C.size():
		var P:=PackedVector2Array(); var uv:=PackedVector2Array(); var c0:=Vector2(Cdich.R[i].pos[0],Cdich.R[i].pos[1])
		for p in C[i]: P.append(mr.position+p*k); uv.append(Vector2(.5,.62)+(p-c0)/Vector2(620,350))
		var own:bool=S.own.has(i); var op:=Cdich.open(i); var c:=Color(.62,.80,1.0) if own else (Color(1.0,.86,.62)*(1.08 if i==hov else .92) if op else Color(.78,.62,.60)*(1.2 if i==hov else 1.0)); c.a=1
		h.draw_polygon(P,PackedColorArray([c]),uv,st.tex(Biome.rg(Cdich.R[i].mp))); h.draw_colored_polygon(P,Color(.05,.28,.62,.34) if own else (Color(.30,.18,.02,.16) if op else Color(.16,.03,.04,.40)))
	for i in C.size():
		var P:=PackedVector2Array(); for p in C[i]: P.append(mr.position+p*k)
		P.append(P[0]); h.draw_polyline(P,Color(.02,.03,.04,.9),3.0,true)
	for i in C.size(): # duong noi giua cac vung
		for j in Cdich.R[i].lk: if j>i: var on:bool=S.own.has(i) or S.own.has(j); h.draw_dashed_line(pt(i),pt(j),Color(1,.95,.8,.75) if on else Color(1,1,1,.22),2.4,7)
	if sel>=0:
		var P:=PackedVector2Array(); for p in C[sel]: P.append(mr.position+p*k)
		P.append(P[0]); h.draw_polyline(P,Color(YL,.75+.25*sin(st.now*4)),3.4,true)
	if me and S.pend<0: h.btn.append([mr,"cd:m",true])
	for i in C.size():
		var p:=pt(i); var own:bool=S.own.has(i); var op:=Cdich.open(i); var c:=OK if own else (YL if op else RED); var r:=19.0+(1.5*sin(st.now*4) if op and not own else 0.0)
		h.draw_circle(p,r+2,Color(.02,.03,.04,.9)); h.draw_circle(p,r,Color(.06,.07,.09)); h.draw_arc(p,r,0,TAU,32,c,2.6,true)
		if own: h.draw_polyline(PackedVector2Array([p+Vector2(-7,0),p+Vector2(-2,6),p+Vector2(8,-6)]),c,3.4,true)
		else: glyph(p,Cdich.R[i].win,c if op else Color(c,.8))
		var tw:=st.wid(Cdich.R[i].n,15)+16; st.rr(Rect2(p.x-tw/2,p.y+23,tw,23),Color(.03,.04,.05,.82),5); st.t(Vector2(p.x-tw/2,p.y+40),Cdich.R[i].n,15,WH if own or op else Color(1,1,1,.62),true,1,tw)
	_side(W,H,pw,S,me)
	var n2:String=L.pname if L and L.pname!="" else ("Đồng đội" if L else "Đồng đội (máy)"); var nm:=str(Cfg.v.name); if not me: var z:=nm; nm=n2; n2=z
	h.draw_rect(Rect2(0,H-168,W-pw-40,76),Color(0,0,0,.35)); chips(34,H-162,W-pw-88,nm,OK,S.r0); chips(34,H-128,W-pw-88,n2,Hud.ALLY,S.r2)
	if S.r0.is_empty() and S.own.is_empty(): st.t(Vector2(178,H-125),"Đội sống sót sau mỗi trận thắng sẽ hiện ở đây và đi tiếp cùng hai bạn.",14,GR,false)
	if L: st.btn(Rect2(34,H-76,170,50),"net:stop","Rời phòng",WH,17)
	else: st.btn(Rect2(34,H-76,150,50),"pg:main","Quay lại",WH,17)
	if me and not S.own.is_empty(): st.btn(Rect2(216,H-76,238,50),"cd:redo","Bấm lần nữa để xóa hết" if st.now-redoT<4 else "Chơi lại từ đầu",RED if st.now-redoT<4 else GR,15)
	if S.pend>=0: _gift(W,H,pw,S,me)
	if g.info!="": st.t(Vector2(470,H-44),g.info,15,YL,false)
func _side(W:float,H:float,pw:float,S:Dictionary,me:bool)->void:
	var L=Net.live; var i:=Cdich.sel; var Q:Dictionary=Cdich.R[i]; var x:=W-pw-20; var own:bool=S.own.has(i); var op:=Cdich.open(i); var c:=OK if own else (YL if op else RED); var r:=Rect2(x,20,pw,H-40); st.rr(r,Color(.045,.055,.068,.95),10,Color(1,1,1,.14),1)
	var ar:=Rect2(x+1,21,pw-2,118); st.cover(Biome.rg(Q.mp),ar,Color.WHITE if op or own else Color(.5,.45,.45)); st.quad(Rect2(ar.position+Vector2(0,48),Vector2(ar.size.x,70)),Color(.045,.055,.068,0),Color(.045,.055,.068,0),Color(.045,.055,.068,1),Color(.045,.055,.068,1))
	h.draw_circle(Vector2(x+38,132),21,Color(.06,.07,.09)); h.draw_arc(Vector2(x+38,132),21,0,TAU,32,c,2.6,true); glyph(Vector2(x+38,132),Q.win,c,1.1)
	st.t(Vector2(x+70,128),Q.n,26); st.t(Vector2(x+70,149),Cdich.RL[Q.win.split(":")[0]]+(" · đã chiếm" if own else ("" if op else " · chưa tới được")),15,c); var y:=182.0
	st.para(Vector2(x+20,y),Q.d,pw-40,15,WH,5); y+=st.ff.get_multiline_string_size(Q.d,0,pw-40,15).y+8
	for q in Q.goal: h.draw_rect(Rect2(x+21,y-9,9,9),c,false,1.6); st.t(Vector2(x+40,y),q,14,GR,false); y+=21
	if not op and not own: st.para(Vector2(x+20,y+10),"Chiếm ít nhất %d vùng trước."%Cdich.NEED if i==9 and S.own.size()<Cdich.NEED else "Chiếm một vùng bên cạnh để mở đường tới đây.",pw-40,14,RED); y+=26
	var pw_:=[]; for n in S.pw: if S.pw[n]>0: pw_.append("%s x%d"%[Cdich.PW[n][0],S.pw[n]])
	if pw_.size()>0: y+=10; st.t(Vector2(x+20,y),"Đang có",13,YL); y+=19; st.para(Vector2(x+20,y),", ".join(pw_),pw-40,14); y+=20
	y=H-(232.0 if L==null else 176.0); st.t(Vector2(x+20,y),"Độ khó",14,GR,false); y+=8; var bw:=(pw-40-18)/4
	for j in 4: var b:=Rect2(x+20+j*(bw+6),y,bw,40); st.rr(b,Color(YL,.22) if j==S.d else Color(.09,.10,.11),6,YL if j==S.d else Color(1,1,1,.2),2 if j==S.d else 1); st.t(b.position+Vector2(0,26),War.DIFF[j],14,WH if j==S.d or me else GR,j==S.d,1,bw); if me: h.btn.append([b,"cd:d:%d"%j,true])
	y+=54; var en:bool=op and S.pend<0; var tx:String="Đã chiếm vùng này" if own else ("Chưa tới được" if not op else ("Chọn phần thưởng trước" if S.pend>=0 else ("ĐÁNH CÙNG ĐỒNG ĐỘI MÁY" if L==null else "BẮT ĐẦU")))
	if L==null: st.btn(Rect2(x+20,y,pw-40,54),"cd:go",tx,YL,18,en,true); st.btn(Rect2(x+20,y+64,pw-40,50),"cd:moi","Rủ bạn cùng chơi",WH,17,S.pend<0)
	elif L.host: st.btn(Rect2(x+20,y,pw-40,62),"net:go",tx,YL,22,en,true)
	else: st.t(Vector2(x+20,y+34),"Chủ phòng đang chọn vùng",17,YL,true,1,pw-40)
func _gift(W:float,H:float,pw:float,S:Dictionary,me:bool)->void: # chon mot trong hai phan thuong
	h.draw_rect(Rect2(0,0,W-pw-28,H-172),Color(.01,.02,.03,.66)); var cx:=(W-pw-28)/2; var O:=Cdich.opts(); var y:=H*.24
	st.t(Vector2(0,y),"Đã chiếm %s"%Cdich.R[S.pend].n,34,WH,true,1,cx*2); st.t(Vector2(0,y+32),"Chọn một phần thưởng" if me else "Chủ phòng đang chọn phần thưởng",18,YL,true,1,cx*2)
	for i in O.size():
		var r:=Rect2(cx-290+i*300,y+58,280,150); var on:bool=me and r.has_point(g.mouse); st.rr(r,Color(.12,.13,.13,.98) if on else Color(.06,.07,.08,.98),10,YL if on else Color(1,1,1,.3),2); var p:=r.position+Vector2(140,40)
		match O[i]:
			"diem": for j in 3: st.rr(Rect2(p+Vector2(-16-j*3,8-j*9),Vector2(32,7)),YL,3)
			"phao": glyph(p,"kill",YL,1.7)
			"dan": for j in 3: h.icon("rifle",p+Vector2(-22+j*22,0),YL,1.1)
			"quan": h.icon("mg",p+Vector2(-14,0),YL,1.5); st.chev(p+Vector2(22,6),2,YL,1.3)
			"xe": h.icon("tank",p,YL,2.0)
			"huan": st.chev(p+Vector2(4,8),3,YL,2.2)
		st.t(r.position+Vector2(0,92),Cdich.PW[O[i]][0],20,WH,true,1,280); h.draw_multiline_string(st.ff,r.position+Vector2(16,117),Cdich.PW[O[i]][1],1,248,14,2,GR); if me: h.btn.append([r,"cd:w:"+O[i],true])
func finish(W:float,H:float)->void: # het tran
	if endT<0: endT=st.now
	var u:=clampf((st.now-endT)*2,0,1); var s:Sim=g.sim; var win:bool=s.over==0; var R_:Dictionary=Cdich.rep; var nt=g.war.net; var i:=Cdich.rid(g.war.cf.map); var last:bool=i==Cdich.R.size()-1; var seat:int=1 if s.seat==2 else 0
	h.draw_rect(Rect2(0,0,W,H),Color(.01,.02,.03,.80*u)); if u<.6: return
	var y:=H*.17; st.t(Vector2(0,y),st.ls("CHIẾN DỊCH HAI NGƯỜI"),14,YL,true,1,W); st.t(Vector2(0,y+54),("CẢ VÀNH ĐAI ĐÃ GIẢI PHÓNG" if last else "ĐÃ CHIẾM %s"%Cdich.R[i].n.to_upper()) if win else "CHƯA CHIẾM ĐƯỢC %s"%Cdich.R[i].n.to_upper(),44,WH if win else RED,true,1,W)
	st.t(Vector2(0,y+86),"%d:%02d   ·   phe ta mất %d người, địch mất %d"%[int(s.time)/60,int(s.time)%60,s.lost[0],s.lost[1]],16,GR,false,1,W); y+=122
	if win and not R_.is_empty():
		for n in 2:
			var j:int=n if seat==0 else 1-n; var r:=Rect2(W/2-450+n*460,y,440,150); var c:=OK if n==0 else Hud.ALLY; st.rr(r,Color(.05,.06,.07,.95),10,Color(c,.6),1); st.t(r.position+Vector2(20,32),"Quân của bạn" if n==0 else "Quân của %s"%g.war.mate(),18,c)
			var Q:Array=Cdich.S()["r%d"%(j*2)]; st.t(r.position+Vector2(20,60),"%d đội đi tiếp sang trận sau"%Q.size(),15); var a:Array=R_.up[j]; var b:Array=R_.lost[j]
			st.para(r.position+Vector2(20,86),"Lên cấp: "+(", ".join(a.slice(0,5)) if a.size()>0 else "chưa có đội nào"),400,14,YL if a.size()>0 else GR,2); st.para(r.position+Vector2(20,126),"Đã mất: "+", ".join(b.slice(0,4)) if b.size()>0 else "Không mất đội cũ nào",400,14,RED if b.size()>0 else GR,1)
		y+=176
	elif not win: st.t(Vector2(0,y+20),"Quân của hai bạn vẫn còn nguyên như trước trận. Thử lại, đổi cách đánh, hoặc chọn vùng khác.",16,WH,false,1,W); y+=60
	var A:=[]; var host:bool=nt==null or nt.host
	if host and not win: A.append(["again" if nt==null else "net:re","ĐÁNH LẠI",true])
	if host: A.append(["cd:ve","CHỌN PHẦN THƯỞNG" if win and not last else "VỀ BẢN ĐỒ",win])
	A.append(["menu","Về menu chính",false]); var x:=W/2-A.size()*135.0
	for q in A: st.btn(Rect2(x+5,y,260,56),q[0],q[1],YL if q[2] else WH,18,true,q[2]); x+=270
	if not host: st.t(Vector2(0,y+92),"Chờ chủ phòng chọn bước tiếp theo",16,YL,true,1,W)
