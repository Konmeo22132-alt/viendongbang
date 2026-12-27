class_name MB
# Gom hinh hop thanh luoi cho shader world
var v:=PackedVector3Array(); var n:=PackedVector3Array(); var uv:=PackedVector2Array(); var uv2:=PackedVector2Array(); var c:=PackedColorArray()
static var mat:ShaderMaterial; static var noise:ImageTexture; static var cache:={}
const NR:=[Vector3.RIGHT,Vector3.LEFT,Vector3.UP,Vector3.DOWN,Vector3.BACK,Vector3.FORWARD]
const SCL:=[.1667,.4,.25,.33,.33,.4,.3,.5,.4]
static func img(name:String)->Image: 
	var i:=Image.new(); i.load_png_from_buffer(FileAccess.get_file_as_bytes("res://assets/"+name)); return i # doc thang tu goi .pck duoc
static var shd:={}
static func sh(n:String)->Shader: # giu shader qua cac lan doi man, khong thi moi lan vao tran phai bien dich lai
	if not shd.has(n): shd[n]=load("res://shaders/%s.gdshader"%n)
	return shd[n]
static var tx:={}
static func tex(n:String,mip:=true)->ImageTexture: # giai nen anh mot lan, dung cho moi tran
	if not tx.has(n):
		var i:=img(n)
		if mip: i.generate_mipmaps()
		tx[n]=ImageTexture.create_from_image(i)
	return tx[n]
static func setup()->void:
	if mat: return
	var a:Array[Image]=[]
	for i in 9: var m:=img("w%d.png"%i); m.convert(Image.FORMAT_RGBA8); m.generate_mipmaps(); a.append(m)
	var t:=Texture2DArray.new(); t.create_from_images(a)
	var q:=img("noise.png"); q.generate_mipmaps(); noise=ImageTexture.create_from_image(q)
	mat=ShaderMaterial.new(); mat.shader=sh("world"); mat.set_shader_parameter("tex",t); mat.set_shader_parameter("noise",noise)
static func variant(d:Dictionary)->ShaderMaterial:
	var m:ShaderMaterial=mat.duplicate()
	for k in d: m.set_shader_parameter(k,d[k])
	return m
func quad(a:Vector3,b:Vector3,d:Vector3,e:Vector3,nn:Vector3,col:Color,lay:int,ofs:=Vector2.ZERO)->void:
	if (b-a).cross(d-a).dot(nn)>0: var t:=b; b=e; e=t
	var s:float=SCL[lay]; var l2:=Vector2(lay,0); var A:Vector2; var B:Vector2; var D:Vector2; var E:Vector2
	if absf(nn.y)>.7 and absf(nn.x)<=.7: A=Vector2(a.x*s,a.z*s)+ofs; B=Vector2(b.x*s,b.z*s)+ofs; D=Vector2(d.x*s,d.z*s)+ofs; E=Vector2(e.x*s,e.z*s)+ofs
	else:
		var y:=-.17857 if lay==0 else -s
		if absf(nn.x)>.7: A=Vector2(a.z*s,a.y*y)+ofs; B=Vector2(b.z*s,b.y*y)+ofs; D=Vector2(d.z*s,d.y*y)+ofs; E=Vector2(e.z*s,e.y*y)+ofs
		else: A=Vector2(a.x*s,a.y*y)+ofs; B=Vector2(b.x*s,b.y*y)+ofs; D=Vector2(d.x*s,d.y*y)+ofs; E=Vector2(e.x*s,e.y*y)+ofs
	v.append(a); v.append(b); v.append(d); v.append(a); v.append(d); v.append(e)
	uv.append(A); uv.append(B); uv.append(D); uv.append(A); uv.append(D); uv.append(E)
	n.append(nn); n.append(nn); n.append(nn); n.append(nn); n.append(nn); n.append(nn)
	c.append(col); c.append(col); c.append(col); c.append(col); c.append(col); c.append(col)
	uv2.append(l2); uv2.append(l2); uv2.append(l2); uv2.append(l2); uv2.append(l2); uv2.append(l2)
func box(o:Vector3,s:Vector3,col:Color,lay:int,mask:=63,bs:=Basis.IDENTITY,ofs:=Vector2.ZERO)->void:
	var h:=s*.5
	for f in 6:
		if mask&(1<<f): face(o,h,f,col,lay,bs,ofs)
func face(o:Vector3,h:Vector3,f:int,col:Color,lay:int,bs:=Basis.IDENTITY,ofs:=Vector2.ZERO)->void:
	var x:=h.x;var y:=h.y;var z:=h.z; var p:Array
	match f:
		0: p=[Vector3(x,-y,-z),Vector3(x,y,-z),Vector3(x,y,z),Vector3(x,-y,z)]
		1: p=[Vector3(-x,-y,-z),Vector3(-x,y,-z),Vector3(-x,y,z),Vector3(-x,-y,z)]
		2: p=[Vector3(-x,y,-z),Vector3(x,y,-z),Vector3(x,y,z),Vector3(-x,y,z)]
		3: p=[Vector3(-x,-y,-z),Vector3(x,-y,-z),Vector3(x,-y,z),Vector3(-x,-y,z)]
		4: p=[Vector3(-x,-y,z),Vector3(x,-y,z),Vector3(x,y,z),Vector3(-x,y,z)]
		_: p=[Vector3(-x,-y,-z),Vector3(x,-y,-z),Vector3(x,y,-z),Vector3(-x,y,-z)]
	quad(o+bs*p[0],o+bs*p[1],o+bs*p[2],o+bs*p[3],bs*NR[f],col,lay,ofs)
func mesh()->ArrayMesh:
	var m:=ArrayMesh.new()
	if v.is_empty(): return m
	var a:=[]; a.resize(Mesh.ARRAY_MAX); a[0]=v; a[1]=n; a[3]=c; a[4]=uv; a[5]=uv2
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a); m.surface_set_material(0,mat); return m
static func msh(name:String)->ArrayMesh:
	if cache.has(name): return cache[name]
	var f:=FileAccess.get_file_as_bytes("res://assets/%s.msh"%name).to_float32_array(); var b:=MB.new()
	for i in f.size()/12:
		var k:=i*12; b.v.append(Vector3(f[k],f[k+1],f[k+2])); b.n.append(Vector3(f[k+3],f[k+4],f[k+5])); b.uv.append(Vector2(f[k+6],f[k+7])); b.uv2.append(Vector2(f[k+8],0)); b.c.append(Color(f[k+9],f[k+10],f[k+11],1))
	var st:=SurfaceTool.new(); st.create_from(b.mesh(),0); st.index(); st.optimize_indices_for_cache(); cache[name]=st.commit(); cache[name].surface_set_material(0,mat); return cache[name] # gop dinh trung de do nang
