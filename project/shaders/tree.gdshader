shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
varying vec2 u; varying float sh; uniform float spin;
void vertex(){ vec3 o=MODEL_MATRIX[3].xyz; float s=length(MODEL_MATRIX[0].xyz); vec3 up=MODEL_MATRIX[1].xyz; vec3 r=vec3(cos(spin),0.,-sin(spin));
	vec3 p=o+r*VERTEX.x*s+up*(VERTEX.y+.5); VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.)).xyz; NORMAL=normalize(inverse(mat3(MODEL_MATRIX))*vec3(.55,.75,0.));
	float i=INSTANCE_CUSTOM.x; u=(vec2(mod(i,4.),floor(i/4.))+UV)*vec2(.25,.5); }
void fragment(){ vec4 c=texture(atlas,u); ALBEDO=c.rgb*1.02; ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=.38; ROUGHNESS=1.; SPECULAR=0.; }
