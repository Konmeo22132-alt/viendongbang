extends SceneTree
# gom project/ thanh .pck roi noi vao sau file engine thanh MOT file .exe (khong can export template)
var n:=0; var bo:=false # ban web de rieng hinh dong cua sach, mo sach moi tai
func _init()->void:
	var a:=OS.get_cmdline_user_args(); var p:=PCKPacker.new(); assert(p.pck_start(a[0])==OK)
	if a.size()>1 and a[1]=="sach": add(p,"res://assets/sach/"); print("pck ",n," tep, flush ",p.flush()); quit(); return
	bo=a.size()>1 and a[1]=="khong-sach"; add(p,"res://"); p.add_file("res://.godot/global_script_class_cache.cfg","res://.godot/global_script_class_cache.cfg"); print("pck ",n," tep, flush ",p.flush()); quit()
func add(p:PCKPacker,d:String)->void:
	for f in DirAccess.get_files_at(d):
		if f.get_extension() in ["import","wip"] or f==".gdignore" or f in ["probe.gd.bak"]: continue
		n+=1; if p.add_file(d+f,d+f)!=OK: print("LOI ",f)
	for k in DirAccess.get_directories_at(d): if not k.begins_with(".") and not (bo and k=="sach"): add(p,d+k+"/")
