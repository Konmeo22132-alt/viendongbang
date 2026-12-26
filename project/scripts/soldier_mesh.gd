class_name SoldierMesh
static var clips:Dictionary; static var mesh:ArrayMesh; static var mat:ShaderMaterial
static func load_all()->void:
	if mesh: return
	var j:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/soldier.json"))
	clips=j.clips; var n:=int(j.verts); var f:=int(j.frames)
	var pi:=Image.create_from_data(n,f,false,Image.FORMAT_RGBAH,FileAccess.get_file_as_bytes("res://assets/sol_pos.bin"))
	var ni:=Image.create_from_data(n,f,false,Image.FORMAT_RGBA8,FileAccess.get_file_as_bytes("res://assets/sol_nrm.bin"))
	var vx:=FileAccess.get_file_as_bytes("res://assets/sol_vtx.bin").to_float32_array()
	var v:=PackedVector3Array(); var uv:=PackedVector2Array(); var uv2:=PackedVector2Array(); var cu:=PackedFloat32Array(); var nn:=PackedVector3Array()
	for i in n:
		var p:=pi.get_pixel(i,0); v.append(Vector3(p.r,p.g,p.b)); nn.append(Vector3.UP); uv.append(Vector2(i,0)); uv2.append(Vector2(vx[i*5+3],vx[i*5+4]))
		cu.append_array([vx[i*5],vx[i*5+1],vx[i*5+2],1.0])
	var a:=[]; a.resize(Mesh.ARRAY_MAX); a[0]=v; a[Mesh.ARRAY_NORMAL]=nn; a[Mesh.ARRAY_TEX_UV]=uv; a[Mesh.ARRAY_TEX_UV2]=uv2; a[Mesh.ARRAY_CUSTOM0]=cu
	a[Mesh.ARRAY_INDEX]=FileAccess.get_file_as_bytes("res://assets/sol_idx.bin").to_int32_array()
	mesh=ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	mesh.custom_aabb=AABB(Vector3(-1.5,-.5,-1.5),Vector3(3,3,3))
	mat=ShaderMaterial.new(); mat.shader=load("res://shaders/soldier.gdshader"); mat.set_shader_parameter("cloth_col",Biome.d().cloth)
	mat.set_shader_parameter("pos_tex",ImageTexture.create_from_image(pi)); mat.set_shader_parameter("nrm_tex",ImageTexture.create_from_image(ni))
	mat.set_shader_parameter("vcount",float(n)); mat.set_shader_parameter("fcount",float(f))
	mesh.surface_set_material(0,mat)
