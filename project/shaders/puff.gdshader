shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
// CUSTOM: x=khung (0..63.x) y=alpha z=sang
uniform sampler2D atlas : source_color, filter_linear_mipmap; uniform float fire = 0.; uniform sampler2D noise : filter_linear_mipmap, repeat_enable; uniform vec2 sunv=vec2(.85,.4); uniform vec3 suncol : source_color=vec3(1.); varying vec2 nq;
varying vec4 cu; varying vec4 col;
void vertex(){ cu=INSTANCE_CUSTOM; col=COLOR; nq=vec2(0.); vec3 s=vec3(length(MODEL_MATRIX[0].xyz)); float r=cu.w; vec2 q=mat2(vec2(cos(r),sin(r)),vec2(-sin(r),cos(r)))*VERTEX.xy; nq=q*2.;
	vec3 o=MODEL_MATRIX[3].xyz; MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(1.,0.,0.,0.),vec4(0.,1.,0.,0.),vec4(0.,0.,1.,0.),vec4(o,1.));
	VERTEX=vec3(0.); vec3 v=(VIEW_MATRIX*vec4(o,1.)).xyz+vec3(q*s.x,0.); POSITION=PROJECTION_MATRIX*vec4(v,1.); }
vec4 fr(float i,vec2 uv){ i=clamp(i,0.,63.); return texture(atlas,(vec2(mod(i,8.),floor(i/8.))+clamp(uv,.01,.99))/8.); }
void fragment(){
	float i=floor(cu.x); vec4 a=mix(fr(i,UV),fr(i+1.,UV),fract(cu.x));
	vec2 nu=UV*.62+vec2(cu.w*3.1,cu.w*1.7)+vec2(0.,cu.x*.004); float n=texture(noise,nu).r*.45+texture(noise,nu*.9+.37).g*.55; float dn=(n-.5)*2.;
	float al=smoothstep(.10,.62,a.a+dn*.42*(1.-a.a*.45))*smoothstep(0.,.12,a.a); // xe toi mep khoi
	vec3 c=a.rgb*col.rgb*(.92+dn*.75);
	if(fire>.5){
		float m=smoothstep(.10,.32,a.r-a.b)*(1.-smoothstep(8.,17.,cu.x+dn*3.)); float h=clamp(a.g*1.15+dn*.35,0.,1.);
		vec3 rp=mix(vec3(.95,.13,.015),vec3(2.0,.62,.07),smoothstep(.06,.38,h)); rp=mix(rp,vec3(3.1,2.2,.95),smoothstep(.42,.85,h));
		float l=dot(c,vec3(.33)); c=mix(mix(c,vec3(l)*vec3(1.05,.97,.9),.6)*.62,rp,m); }
	else { // khoi duoc nang chieu mot ben, ben kia am lanh, mep mong hung sang
		float s=dot(nq,sunv)*.75+(a.a-.5)*.25+dn*.30; float hot=smoothstep(1.05,1.6,col.r); vec3 li=mix(vec3(.66,.70,.84),suncol*1.30,smoothstep(-.55,.75,s)); c*=mix(li,vec3(1.),hot); }
	ALBEDO=c*cu.z; ALPHA=al*cu.y*col.a; }
