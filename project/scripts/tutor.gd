class_name Tutor
# Huan luyen: moi buoc co dieu kien that, lam dung moi qua
var w; var g; var i:=0; var t:=0.0; var c0:Vector3; var y0:=0.0; var z0:=0.0; var foe=null; var ok:=0.0; var fresh:=true
func K(a:String)->String: return Cfg.key(a)
func steps()->Array: return [
	["Di chuyển camera","Dùng W A S D để nhìn quanh. Con lăn để phóng to, %s / %s để xoay."%[K("rotl"),K("rotr")],func(): return g.rig.tf.distance_to(c0)>14],
	["Chọn đội","Bấm chuột trái vào biểu tượng trên đầu một đội, hoặc bấm phím 1.",func(): return g.sel.any(func(q): return q is Squad)],
	["Ra lệnh đi","Bấm chuột phải lên mặt tuyết. Lính tự tìm chỗ nấp ở nơi bạn chỉ. Giữ và kéo để chọn hướng canh.",func(): return g.sim.squads.any(func(q): return q.team==0 and q.order=="move")],
	["Vào nhà","Chọn Sói 1, đưa chuột lên một căn nhà gỗ gần đó rồi bấm chuột phải.",func(): return g.sim.units.any(func(u): return u.team==0 and u.bld!=null)],
	["Diệt địch","Một tổ địch vừa vào điểm A. Bấm Tiến công (%s) rồi bấm lên chỗ địch."%K("attack"),func(): return foe!=null and foe.alive().is_empty()],
	["Đào hào","Chọn đội Công binh, bấm %s rồi giữ chuột trái và kéo một đường trên tuyết."%K("trench"),func(): return g.works.items.any(func(q): return q.k=="trench" and q.done and q.team==0)],
	["Dựng ụ súng máy","Ở bảng bên phải, chọn thẻ Công sự rồi Ụ súng máy. Bấm và kéo để chọn hướng súng.",func(): return g.works.items.any(func(q): return q.k=="nest" and q.done and q.team==0)],
	["Lên xe","Chọn một đội bộ binh rồi bấm chuột phải vào xe thiết giáp.",func(): return g.sim.vehs.any(func(v): return v.team==0 and v.cargo.size()>0)],
	["Xuống xe","Cho xe chạy tới nơi khác, chọn xe rồi bấm %s."%K("unload"),func(): return g.sim.vehs.any(func(v): return v.kind=="apc") and not g.sim.vehs.any(func(v): return v.cargo.size()>0)],
	["Gọi tiếp viện","Ở thẻ Quân, gọi thêm một đội. Đội mới tới từ rìa bản đồ.",func(): return g.sim.squads.filter(func(q): return q.team==0).size()>2 or g.sim.vehs.filter(func(v): return v.team==0 and not v.auto and v.kind!="hmg").size()>1]]
func tick(d:float)->void:
	var S:=steps(); if i>=S.size(): return
	if fresh:
		fresh=false; t=0; c0=g.rig.tf
		if i==4: foe=g.sim.spawn(1,"rifle",Vector3(14,0,-8)); g.rig.tf=Vector3(16,0,10); for u in foe.m: u.gren=0; u.seen=60
		if i==9: g.sim.pts[0]=maxf(g.sim.pts[0],200)
	if i==4 and foe: for u in foe.m: u.seen=4
	if i in [5,6]: g.sim.pts[0]=maxf(g.sim.pts[0],90)
	t+=d; if t>.8 and S[i][2].call(): ok+=d
	else: ok=0
	if ok>.4: ok=0; i+=1; fresh=true; g.fx.ui("radio",-6); g.sim.say("Tốt lắm!",null,Color(.6,.9,.6)); if i>=S.size(): Cfg.v.tut=true; Cfg.save(); w.end(0)
