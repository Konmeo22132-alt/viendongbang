class_name Sach
# Cuon sach huong dan: moi muc mot trang doi, trai la hinh dong quay trong game, phai la cac buoc
const SEC:=[["Điều khiển",Color(.24,.45,.66)],["Chiến đấu",Color(.70,.25,.18)],["Lực lượng",Color(.34,.48,.22)],["Công sự",Color(.62,.44,.16)],["Chơi mạng",Color(.42,.30,.58)]]
# [phan, ten, doan hinh, loi mo dau, [[hinh thao tac chuot, phim, loi chuot, hinh cam ung, loi cam ung]...], meo]
const P:=[
[0,"Nhìn quanh","nhin","Chiến trường rộng hơn màn hình. Hãy tập đưa mắt tới chỗ cần xem.",[["wasd","","Giữ W A S D để đi khắp bản đồ.","pan","Kéo một ngón tay."],["wheel","","Lăn chuột để nhìn gần hoặc xa.","pinch","Chụm hoặc mở hai ngón tay."],["key","rotr","Bấm {rotl} hoặc {rotr} để xoay.","pinch","Vặn hai ngón tay để xoay."]],"Bấm vào bản đồ nhỏ ở góc để tới nhanh một chỗ."],
[0,"Chọn đội","chon","Bạn ra lệnh cho cả đội, không phải từng người.",[["lmb","","Bấm chuột trái vào đội.","tap","Chạm vào đội."],["drag","","Kéo khung để chọn nhiều đội.","swipe","Bấm nút Khung rồi kéo quanh các đội."],["key","","Phím 1 đến 0 chọn theo thẻ bên trái.","tap","Chạm thẻ đội ở bên trái."]],"Chọn lại đội đang chọn bằng thẻ thì máy quay bay tới chỗ họ."],
[0,"Di chuyển","di","Lính tự tìm đường và tự chọn chỗ nấp gần nơi bạn chỉ.",[["rmb","","Bấm chuột phải vào nơi cần tới.","tap","Chạm vào nơi cần tới."],["rmb","","Giữ chuột phải rồi kéo để chọn hướng canh.","hold","Giữ ngón tay rồi kéo để chọn hướng canh."],["key","stop","Bấm {stop} để dừng ngay.","tap","Chạm Dừng lại để dừng ngay."]],"Chỗ nấp chỉ che được phía trước. Hãy quay mặt về phía địch."],
[0,"Vào nhà","nha","Nhà che chắn tốt hơn mọi thứ ngoài trời. Tầng cao thì nhìn xa.",[["rmb","","Bấm chuột phải vào căn nhà.","tap","Chạm vào căn nhà."],["key","up","Rê chuột lên nhà, bấm {up} hoặc {down} để chọn tầng.","tap","Đang ở trong nhà thì chạm Lên tầng, Xuống tầng."]],"Xe tăng và pháo có thể đánh sập nhà. Thấy xe tăng thì đừng ở lì một chỗ."],
[1,"Tấn công","danh","Đội tự bắn khi thấy địch. Lệnh tấn công bảo họ tập trung vào một mục tiêu.",[["rmb","","Bấm chuột phải vào địch.","tap","Chạm vào địch."],["key","attack","Bấm {attack} rồi bấm vào đất: vừa đi vừa bắn.","tap","Chạm Tiến công rồi chạm nơi cần tới."]],"Vạch lính chuyển vàng là đang bị ghìm. Họ bắn kém và khó chạy."],
[1,"Chiếm cờ để thắng","co","Bên nào giữ nhiều cờ hơn thì quân lực bên kia tụt dần. Về 0 là thua.",[["rmb","","Đưa đội vào vòng tròn quanh cờ.","tap","Đưa đội vào vòng tròn quanh cờ."],["wait","","Đứng đó vài giây. Càng đông càng nhanh.","wait","Đứng đó vài giây. Càng đông càng nhanh."]],"Không cần giữ cả ba cờ. Giữ hai cờ thật chắc là đủ thắng."],
[1,"Ghìm và đánh sườn","suon","Đây là cách thắng cơ bản nhất: một đội ghìm, một đội vòng sang bên.",[["lmb","","Cho đội Hỏa lực bắn từ phía trước.","tap","Cho đội Hỏa lực bắn từ phía trước."],["rmb","","Đưa Bộ binh vòng sang bên hông địch.","tap","Đưa Bộ binh vòng sang bên hông địch."]],"Địch bị ghìm sẽ cúi đầu, lúc đó đội vòng sườn ít bị bắn nhất."],
[1,"Rút lui","rut","Mất vài người thì rút về. Đội còn sống đáng giá hơn một góc phố.",[["key","retreat","Chọn đội rồi bấm {retreat}. Lính tự ném khói che.","tap","Chạm Rút lui. Lính tự ném khói che."],["wait","","Ở căn cứ, đội được bù người và lấy đạn.","wait","Ở căn cứ, đội được bù người và lấy đạn."]],"Trong cốt truyện, đội sống sót lên cấp và đi tiếp sang màn sau."],
[2,"Gọi quân","goi","Điểm tự tăng theo thời gian. Giữ cờ và lập kho thì tăng nhanh hơn.",[["lmb","","Chọn thẻ Quân hoặc Xe ở bảng bên phải.","tap","Chạm Gọi quân, rồi chọn thẻ Quân hoặc Xe."],["lmb","","Bấm loại cần gọi. Họ tới từ phía sau.","tap","Chạm loại cần gọi. Họ tới từ phía sau."]],"Bộ binh chiếm cờ, Hỏa lực ghìm địch, Chống tăng diệt xe, Công binh đào hào."],
[2,"Xe chở lính","xe","Xe thiết giáp đưa cả đội băng qua chỗ trống mà không sợ súng trường.",[["rmb","","Chọn đội, bấm chuột phải vào xe.","hold","Chọn đội, giữ ngón tay vào xe."],["rmb","","Chọn xe, chỉ nơi cần tới.","tap","Chọn xe, chạm nơi cần tới."],["key","unload","Bấm {unload} để lính xuống.","tap","Chạm Xuống xe."]],"Súng chống tăng bắn trúng xe là cả đội trong xe gặp nguy."],
[2,"Xe tăng","tang","Xe tăng phá tường, đánh sập nhà và diệt xe khác.",[["key","fire","Bấm {fire} rồi bấm vào bức tường.","tap","Chạm Bắn vào, rồi chạm bức tường."],["rmb","","Hoặc chỉ thẳng vào địch.","tap","Hoặc chạm thẳng vào địch."]],"Đừng cho xe tăng đi một mình trong phố. Luôn có bộ binh đi cạnh."],
[2,"Pháo và drone","phao","Pháo tự hành bắn qua nóc nhà nhưng cần ai đó nhìn thấy mục tiêu.",[["lmb","","Cho drone bay tới soi địch.","tap","Cho drone bay tới soi địch."],["key","fire","Chọn pháo, bấm {fire}, bấm vào mục tiêu.","tap","Chọn pháo, chạm Bắn vào, chạm mục tiêu."]],"Pháo bắn xong là lộ vị trí. Pháo địch cũng vậy: tìm vòng đỏ trên bản đồ."],
[3,"Đào hào","hao","Lính trong hào rất khó bị hạ. Công binh đào nhanh gấp đôi.",[["key","trench","Chọn Công binh, bấm {trench}.","tap","Chọn Công binh, chạm Đào hào."],["drag","","Giữ chuột trái và kéo thành đường.","swipe","Kéo ngón tay thành đường."]],"Thêm dây thép gai phía trước hào để làm chậm địch."],
[3,"Kho và trạm","kho","Công trình căn cứ giúp quân ở lại tiền tuyến lâu hơn.",[["lmb","","Mở thẻ Căn cứ, chọn Kho tiếp tế.","tap","Chạm Gọi quân, mở thẻ Căn cứ, chọn Kho."],["lmb","","Bấm nơi muốn đặt, đợi lính xây.","tap","Chạm nơi muốn đặt, đợi lính xây."]],"Đội hiện chữ SẮP HẾT ĐẠN thì đưa về gần kho hoặc xe tiếp tế."],
[4,"Chơi với bạn bè","","Máy tính, trình duyệt và điện thoại vào chung một phòng được.",[["lmb","","Chơi mạng, Tạo phòng, rồi Chép đường dẫn.","tap","Chơi mạng, Tạo phòng, rồi Chép đường dẫn."],["wait","","Bạn bè mở đường dẫn hoặc nhập mã 5 ký tự.","wait","Bạn bè mở đường dẫn hoặc nhập mã 5 ký tự."],["lmb","","Chủ phòng chọn bản đồ và bấm Bắt đầu.","tap","Chủ phòng chọn bản đồ và bấm Bắt đầu."]],"Chủ phòng nên là máy khỏe nhất. Rớt mạng thì trận chờ hai phút."],
[4,"Hai người chống hai máy","","Bạn và một người bạn cùng phe, đánh hai chỉ huy địch trên bản đồ Bốn Cửa Ô.",[["lmb","","Một người bấm Tạo phòng cùng mạng (LAN).","tap","Một người bấm Tạo phòng trên máy chủ web."],["lmb","","Người kia mở Chơi mạng, bấm vào phòng hiện ra.","tap","Người kia mở Chơi mạng, bấm vào phòng hiện ra."],["key","ping","Trỏ chuột rồi bấm {ping} để chỉ chỗ cho bạn.","tap","Chạm Chỉ chỗ rồi chạm bản đồ để chỉ cho bạn."]],"Mỗi người có quân và điểm riêng. Bạn rớt mạng thì máy giữ quân thay tới khi bạn vào lại."]]
const PAPER:=Color(.905,.875,.80); const INK:=Color(.13,.12,.11); const INK2:=Color(.36,.33,.29)
var h:Hud; var g; var st:HudStory; var pg:=-1; var old:=-1; var fT:=-9.0; var pT:=0.0; var tx:Texture2D; var txk:=""; var load_:=0
func go(i:int)->void:
	i=clampi(i,-1,P.size()-1); if i==pg: return
	old=pg; pg=i; fT=st.now; pT=st.now; txk=""; tx=null; load_=0
static var goi:="" # ban web: "" chua tai, tai, co, loi. Hinh dong de rieng de lan dau vao game nhanh hon
func tai()->bool: # true khi hinh dong da san sang
	if goi=="co" or not Net.web(): return true
	if goi=="": goi="tai"; JavaScriptBridge.eval("vdbSach()",true)
	if goi=="tai":
		var k:=str(JavaScriptBridge.eval("window.vdbS||''",true)) # trang web tai roi chep vao o dia ao
		if k=="co": goi="co" if ProjectSettings.load_resource_pack("/tmp/sach.pck") else "loi"
		elif k=="loi": goi="loi"
		if goi=="co": return true
	return false
func film()->void: # nap doan hinh cham mot nhip de tieng lat trang khong giat
	var k:String=P[pg][2]; if k=="" or txk==k: return
	load_+=1; if load_<3 or st.now-fT<.3 or not tai(): return
	var b:=FileAccess.get_file_as_bytes("res://assets/sach/sach_%s.webp"%k); var m:=Image.new(); txk=k; if m.load_webp_from_buffer(b)==OK: tx=ImageTexture.create_from_image(m); pT=st.now
func paper(r:Rect2,left:bool)->void:
	h.draw_rect(r,PAPER); var s:=46.0; var d:=Color(.25,.18,.10,.34); var z:=Color(.25,.18,.10,0)
	if left: st.quad(Rect2(r.end.x-s,r.position.y,s,r.size.y),z,d,d,z); st.quad(Rect2(r.position,Vector2(14,r.size.y)),Color(d,.12),z,z,Color(d,.12))
	else: st.quad(Rect2(r.position,Vector2(s,r.size.y)),d,z,z,d); st.quad(Rect2(r.end.x-14,r.position.y,14,r.size.y),z,Color(d,.12),Color(d,.12),z)
func fill(s:String)->String:
	for a in Cfg.ACTS: s=s.replace("{%s}"%a[0],Cfg.key(a[0]))
	return s
func draw(W:float,H:float)->void:
	var n:=st.now; h.draw_rect(Rect2(0,0,W,H),Color(.03,.035,.04,.94)); var bw:=minf(W-150,1180); var bh:=minf(H-104,620); var B:=Rect2((W-bw)/2-14,18,bw,bh); var pw:=bw/2; var L:=Rect2(B.position,Vector2(pw,bh)); var R:=Rect2(B.position+Vector2(pw,0),Vector2(pw,bh))
	st.rr(B.grow(9),Color(.20,.15,.11),9,Color(.09,.07,.05),2)
	for i in 3: h.draw_rect(Rect2(B.position.x-5+i*1.6,B.position.y+3-i,bw+10-i*3.2,bh),Color(.80,.76,.68).darkened(.12-i*.04))
	# the phan o mep phai, bam de nhay toi
	for i in SEC.size():
		var first:=0; while P[first][0]!=i: first+=1
		var on:bool=pg>=0 and P[pg][0]==i; var r:=Rect2(B.end.x+4,B.position.y+18+i*82,52 if on else 44,74); st.rr(r,SEC[i][1] if on else SEC[i][1].darkened(.3),7); h.draw_set_transform(r.get_center()+Vector2(5,0),PI/2,Vector2.ONE); st.t(Vector2(-37,0),SEC[i][0],13,Color.WHITE,true,1,74); h.draw_set_transform(Vector2.ZERO); h.btn.append([r,"bk:%d"%first,true])
	paper(L,true); paper(R,false)
	if pg<0: index(L,R)
	else: left(L); right(R)
	var u:=(n-fT)/.38 # to giay lat qua
	if u<1:
		var fw:=pg>old; var c:=cos(u*PI)*(1.0 if fw else -1.0); var x:=B.position.x+pw; var e:=x+pw*c; var lift:=sin(u*PI)*26; var sh:=.16*sin(u*PI)
		h.draw_colored_polygon(PackedVector2Array([Vector2(x,B.position.y),Vector2(e,B.position.y-lift),Vector2(e,B.end.y-lift*.4),Vector2(x,B.end.y)]),PAPER.darkened(sh+.03)); h.draw_line(Vector2(e,B.position.y-lift),Vector2(e,B.end.y-lift*.4),Color(.4,.34,.26),1.5,true)
	var y:=H-66.0; st.btn(Rect2(B.position.x,y,130,46),"pg:main","Đóng sách",HudStory.WH,16); st.btn(Rect2(B.position.x+142,y,120,46),"bk:-1","Mục lục",HudStory.WH,16,pg>=0)
	if g.state=="menu": st.btn(Rect2(B.position.x+pw-105,y,210,46),"go:tut","Tập ngay trong trận",HudStory.YL,17,true,true)
	st.btn(Rect2(B.end.x-272,y,130,46),"bk:%d"%(pg-1),"Trang trước",HudStory.WH,16,pg>=0); st.btn(Rect2(B.end.x-130,y,130,46),"bk:%d"%(pg+1),"Trang sau",HudStory.WH,16,pg<P.size()-1)
func index(L:Rect2,R:Rect2)->void:
	st.t(L.position+Vector2(40,66),"Sổ tay chỉ huy",42,INK); st.para(L.position+Vector2(40,96),"Mỗi trang có một đoạn hình ngắn và vài bước làm theo. Bấm một mục để mở.",L.size.x-90,16,INK2)
	var p:=L.position+Vector2(40,160); var last:=-1; var w:=L.size.x-86; var side:=0
	for i in P.size():
		var s:int=P[i][0]
		if s!=last:
			if s==2 and side==0: side=1; p=R.position+Vector2(56,50); w=R.size.x-96
			if last>=0 and not (s==2 and side==1): p.y+=26
			last=s; st.t(p,SEC[s][0],20,SEC[s][1].darkened(.15)); h.draw_line(p+Vector2(0,8),p+Vector2(w,8),Color(SEC[s][1],.6),1.5); p.y+=16
		var r:=Rect2(p-Vector2(8,0),Vector2(w+16,38)); if r.has_point(g.mouse): st.rr(r,Color(SEC[s][1],.18),6)
		st.t(p+Vector2(4,26),str(i+1),15,SEC[s][1].darkened(.1),true,2,20); st.t(p+Vector2(40,26),P[i][1],18,INK); h.btn.append([r,"bk:%d"%i,true]); p.y+=39
func left(L:Rect2)->void:
	var q:Array=P[pg]; var c:Color=SEC[q[0]][1]; st.t(L.position+Vector2(36,36),SEC[q[0]][0],15,c.darkened(.1)); st.t(L.position+Vector2(36,82),"%d. %s"%[pg+1,q[1]],36,INK)
	var w:=L.size.x-76; var hh:=w*Quay.FH/Quay.FW; var y:=minf(104,L.size.y-hh-96); var r:=Rect2(L.position+Vector2(36,y),Vector2(w,hh)); h.draw_rect(r.grow(7),Color(.98,.97,.94)); h.draw_rect(r.grow(7),Color(.3,.25,.2,.45),false,1); h.draw_rect(r,Color(.10,.11,.12))
	if q[2]=="": net_pic(r)
	else:
		film()
		if tx: var i:=int((st.now-pT)*10)%Quay.NF; h.draw_texture_rect_region(tx,r,Rect2(Vector2(i%Quay.COL*Quay.FW,i/Quay.COL*Quay.FH),Vector2(Quay.FW,Quay.FH))); h.draw_rect(Rect2(r.position.x,r.end.y-4,w*(i+1.0)/Quay.NF,4),HudStory.YL)
		else: st.t(Vector2(r.position.x,r.get_center().y),("Chưa tải được hình động" if goi=="loi" else ("Đang tải hình động..." if goi=="tai" else "Đang mở hình...")),16,Color(.6,.6,.6),false,1,w)
	st.para(Vector2(r.position.x,r.end.y+34),q[3],w,17,INK,3); st.t(Vector2(L.position.x+36,L.end.y-14),str(pg*2+1),13,INK2,false)
func right(R:Rect2)->void:
	var q:Array=P[pg]; var c:Color=SEC[q[0]][1]; var x:=R.position.x+56; var w:=R.size.x-92; var y:=R.position.y+48; st.t(Vector2(x,y),"Cách làm",22,c.darkened(.15)); y+=18; var tc:bool=g.touch
	for i in q[4].size():
		var s:Array=q[4][i]; var r:=Rect2(x,y,w,86); st.rr(r,Color(1,1,1,.36),8,Color(.3,.25,.2,.25),1); st.rr(Rect2(x+8,y+8,100,70),Color(.10,.115,.13),7); var a:String=s[3] if tc else s[0]
		if a=="key" and s[1]=="": st.cap(Vector2(x+36,y+21),"1",fmod(st.now,1.2)<.6,Vector2(44,44))
		else: st.deed(Vector2(x+22,y+13),a,s[1])
		h.draw_circle(Vector2(x+130,y+24),12,c); st.t(Vector2(x+118,y+29),str(i+1),15,Color.WHITE,true,1,24); st.para(Vector2(x+152,y+30),fill(s[4] if tc else s[2]),w-166,17,INK,3); y+=96
	y+=8; var n:=Rect2(x,y,w,minf(104,R.end.y-y-34)); st.rr(n,Color(c,.16),8); h.draw_rect(Rect2(n.position,Vector2(4,n.size.y)),c); st.t(n.position+Vector2(20,28),"Mẹo",17,c.darkened(.2)); st.para(n.position+Vector2(20,53),q[5],w-36,16,INK,3); st.t(Vector2(x,R.end.y-14),str(pg*2+2),13,INK2,false,2,w)
func net_pic(r:Rect2)->void: # so do: hai may noi qua may chu, goi tin chay qua lai
	var y:=r.get_center().y; var A:=[Vector2(r.position.x+r.size.x*.16,y),Vector2(r.get_center().x,y-r.size.y*.12),Vector2(r.end.x-r.size.x*.16,y)]; var W:=HudStory.WH; var Y:=HudStory.YL
	for i in 2: h.draw_dashed_line(A[i],A[i+1],Color(1,1,1,.35),2,8); for k in 3: var u:=fmod(st.now*.5+k/3.0,1.0); h.draw_circle(A[i].lerp(A[i+1],u if k!=1 else 1-u),4,Y if k!=1 else Hud.US)
	st.rr(Rect2(A[0]-Vector2(48,32),Vector2(96,62)),Color(.16,.18,.2),6,W,2); h.draw_rect(Rect2(A[0]+Vector2(-14,30),Vector2(28,10)),W); h.draw_rect(Rect2(A[0]+Vector2(-28,40),Vector2(56,4)),W); st.rr(Rect2(A[2]-Vector2(50,26),Vector2(100,52)),Color(.16,.18,.2),10,W,2); h.draw_circle(A[2]+Vector2(42,0),3,W)
	for i in 3: st.rr(Rect2(A[1]+Vector2(-40,-44+i*28),Vector2(80,24)),Color(.16,.18,.2),4,Y,2); h.draw_circle(A[1]+Vector2(28,-32+i*28),3,Color(.4,1,.5) if fmod(st.now+i*.3,1)<.6 else Color(.2,.4,.25))
	st.t(Vector2(A[0].x-90,A[0].y+72),"Máy tính",16,W,true,1,180); st.t(Vector2(A[1].x-90,A[1].y+74),"Máy chủ web",16,Y,true,1,180); st.t(Vector2(A[2].x-90,A[2].y+72),"Điện thoại",16,W,true,1,180)
