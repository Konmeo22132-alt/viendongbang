shader_type spatial;
render_mode cull_disabled;
// cay 3D: than khoi + cum la co alpha. UV2.x = do dung dua
uniform sampler2D atlas : source_color, filter_linear_mipmap; uniform float gust=1.;
global uniform vec3 biome_cover; global uniform float biome_cov; uniform float cap=0.;
varying vec3 wn; varying float inst;
void vertex(){ vec3 o=MODEL_MATRIX[3].xyz; inst=fract(o.x*.137+o.z*.311); float up=clamp(MODEL_MATRIX[1].y/length(MODEL_MATRIX[1].xyz),0.,1.);
	float f=UV2.x*UV2.x*up*gust; float a=TIME*1.3+o.x*.13+o.z*.09; vec3 q=VERTEX; q.x+=(sin(a)*.016+sin(TIME*3.7+VERTEX.y*9.+VERTEX.x*14.)*.006)*f; q.z+=(cos(a*.8)*.012+sin(TIME*3.1+VERTEX.x*11.)*.006)*f; VERTEX=q; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){ vec4 c=texture(atlas,UV); vec3 k=c.rgb*1.25*COLOR.rgb*(.90+.20*inst); k=mix(k,biome_cover*(.8+.3*c.r),cap*smoothstep(.45,.95,wn.y)*biome_cov); ALBEDO=k; ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=.42; if(!FRONT_FACING) NORMAL=-NORMAL; ROUGHNESS=1.; SPECULAR=0.; }
