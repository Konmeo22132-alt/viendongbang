shader_type spatial;
render_mode cull_back;
uniform sampler2D pos_tex : filter_nearest, repeat_disable;
uniform sampler2D nrm_tex : filter_nearest, repeat_disable;
uniform float vcount; uniform float fcount;
uniform vec3 cloth_col : source_color = vec3(.78,.77,.74);
varying flat vec3 tint; varying vec3 vc; varying float cd; varying vec3 rest;
// INSTANCE_CUSTOM: x=frameA y=frameB z=blend w=vu khi (1..4); COLOR = mau phe, a = do bi thuong
void vertex(){
	float id=UV.x; float u=(id+.5)/vcount;
	vec3 a=texture(pos_tex,vec2(u,(INSTANCE_CUSTOM.x+.5)/fcount)).xyz;
	vec3 b=texture(pos_tex,vec2(u,(INSTANCE_CUSTOM.y+.5)/fcount)).xyz;
	vec3 na=texture(nrm_tex,vec2(u,(INSTANCE_CUSTOM.x+.5)/fcount)).xyz*2.-1.;
	vec3 nb=texture(nrm_tex,vec2(u,(INSTANCE_CUSTOM.y+.5)/fcount)).xyz*2.-1.;
	rest=VERTEX;
	VERTEX=mix(a,b,INSTANCE_CUSTOM.z); NORMAL=normalize(mix(na,nb,INSTANCE_CUSTOM.z));
	float g=UV2.y; float w=floor(INSTANCE_CUSTOM.w+.5);
	if(g>.5 && abs(g-w)>.1 && !(w>3.5&&w<4.5&&g<1.5)) VERTEX=vec3(0.,.3,0.);
	vc=NORMAL*0.+CUSTOM0.rgb; cd=UV2.x; tint=COLOR.rgb;
}
float h(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
void fragment(){
	vec3 c=vc;
	if(cd<.5){ float n=h(floor(rest*16.)+3.); c=mix(cloth_col,cloth_col*vec3(.55,.56,.52),step(.62,n)); }
	else if(cd<1.5) c=tint;
	else if(cd<2.5) c=mix(cloth_col*.9,vc,.35);
	ALBEDO=c; ROUGHNESS=.85; SPECULAR=.2;
}
