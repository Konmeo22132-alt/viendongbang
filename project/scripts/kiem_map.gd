extends Node3D
# kiem 25 ban do khong can man hinh: duong di xe/linh, cho dung cua quan, so do nhin tu tren
func _ready()->void:
	MB.setup(); SoldierMesh.load_all()
	for i in str_to_var("["+OS.get_environment("IDS")+"]"):
		Biome.cur=Biome.rg(i); Biome.mi=i; Biome.P=Maps.L[i]; var D:Dictionary=Biome.P; var root:=Node3D.new(); add_child(root)
		var g:=Ground.new(); root.add_child(g); var t:=Town.new(); t.ground=g; root.add_child(t); var t0:=Time.get_ticks_msec(); t.build(); var ms:=Time.get_ticks_msec()-t0; var bad:=[]
		for w in D.get("wall",[]): t.block(Vector3((w[0]+w[2])*.5,0,(w[1]+w[3])*.5),absf(w[2]-w[0])+.5,absf(w[3]-w[1])+.5,0,3.0)
		for w in D.get("works",[]): t.block(Vector3(w[1],0,w[2]),6,5,0,3.0)
		for k in Biome.seats(): t.block(Biome.base(k),8.6,8.6,0,3.0)
		t.vnav(); var A:=Biome.gate(0); var Z:=Biome.gate(1); var pts:=[["g1",Z]]
		for q in D.f: pts.append(["co",Vector3(q[0],0,q[1])])
		for o in D.get("qs",[]): for q in o: pts.append(["ghe "+q[0],Vector3(q[1],0,q[2])])
		for q in D.me: pts.append(["ta "+q[0],Vector3(q[1],0,q[2])])
		for q in D.en: pts.append(["dich "+q[0],Vector3(q[1],0,q[2])])
		for q in D.get("works",[]): pts.append(["ct "+q[0],Vector3(q[1],0,q[2])])
		for q in pts:
			var p:Vector3=q[1]; var c:=t.cell(p); var near:=t.near_free(c); var off:=t.pos(near).distance_to(p)
			if off>(1.8 if not q[0].begins_with("ct") else 6.0) and q[0]!="co": bad.append("%s %s lech %.1f"%[q[0],p,off])
			var ph:=t.path(A,p); if ph.is_empty() or ph[-1].distance_to(p)>7: bad.append("%s %s linh khong toi (%.0f)"%[q[0],p,ph[-1].distance_to(p) if ph.size() else 999.0])
			var xe:bool=q[0].split(" ")[-1] in ["tank","apc","truck","sph","g1","co"]
			if xe: var vp:=t.vpath(A,p); if vp.is_empty() or vp[-1].distance_to(p)>11: bad.append("%s %s XE khong toi (%.0f)"%[q[0],p,vp[-1].distance_to(p) if vp.size() else 999.0])
			for k in 2: if q[0]!="g1" and p.distance_to(Biome.base(k))<8: bad.append("%s %s sat so chi huy"%[q[0],p])
			var b=t.bld_at(p); if b: bad.append("%s %s trong nha"%[q[0],p])
		var im:=Image.create(320,320,false,Image.FORMAT_RGB8)
		for y in 320: for x in 320:
			var p:=t.pos(Vector2i(x,y)); var h:=t.gh(x,y); var m:=g.mask.get_pixel(int((p.x+96)*5.33),int((p.z+96)*5.33)); var c:=Color(.34,.36,.30)
			if m.g>.2: c=Color(.42,.40,.24)
			if m.r>.3: c=Color(.62,.58,.50)
			if h>0: c=Color(.12,.13,.12)
			if h==1.0: c=Color(.5,.35,.2)
			if t.wd(p)>0 and h<=.2: c=Color(.2,.45,.75) if h>0 else (Color(.7,.85,.95) if t.ice else Color(.85,.7,.4))
			im.set_pixel(x,y,c)
		for b in t.blds: var r:Rect2=b.rect(); im.fill_rect(Rect2i(int((r.position.x+96)/.6),int((r.position.y+96)/.6),int(r.size.x/.6),int(r.size.y/.6)),Color(.75,.74,.70) if b.gable or b.fl<3 else Color(.92,.85,.62))
		var dot:=func(x,z,c,s): im.fill_rect(Rect2i(int((x+96)/.6)-s/2,int((z+96)/.6)-s/2,s,s),c)
		for q in D.me: dot.call(q[1],q[2],Color(.2,.5,1),5)
		for q in D.en: dot.call(q[1],q[2],Color(1,.2,.15),5)
		for q in D.get("works",[]): dot.call(q[1],q[2],Color(1,.5,.1),9)
		for q in D.f: dot.call(q[0],q[1],Color(1,1,.2),7)
		for o in D.get("qs",[]).size(): for q in D.qs[o]: dot.call(q[1],q[2],[Color(.2,.5,1),Color(1,.2,.15),Color(.1,.8,.6),Color(1,.5,.1)][o],5)
		dot.call(A.x,A.z,Color(.4,.7,1),9); dot.call(Biome.base(0).x,Biome.base(0).z,Color(.1,.3,1),13); dot.call(Z.x,Z.z,Color(1,.5,.5),9); dot.call(Biome.base(1).x,Biome.base(1).z,Color(.8,0,0),13)
		im.save_png(OS.get_environment("SHOTD")+"/map%02d.png"%i); print("%d %s nha %d cay %d vat %d da %d | %d ms | %s"%[i,Story.M[i].n if i<30 else "Bon cua o",t.blds.size(),t.trees.size(),t.props.size(),t.get_children().filter(func(n): return n is MeshInstance3D and n.material_override==t.rmat).size(),ms," ; ".join(bad) if bad.size() else "ON"]); root.queue_free(); await get_tree().process_frame
	get_tree().quit()
