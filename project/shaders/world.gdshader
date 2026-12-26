shader_type spatial;
uniform sampler2DArray tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec3 paint : source_color = vec3(1.);
uniform vec3 team_col : source_color = vec3(1.,.2,.1);
global uniform vec3 biome_cover; global uniform float biome_cov;
uniform float snow_amt = 1.; uniform float burn = 0.;
varying vec3 w; varying vec3 wn; varying float lay;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); lay=UV2.x; }
void fragment(){
	vec3 c=texture(tex,vec3(UV,floor(lay+.5))).rgb; vec3 k=COLOR.rgb;
	if(k.r>.99&&k.b>.99&&k.g<.01) k=team_col; else if(k.r>.99&&k.g>.99&&k.b>.99) k=paint;
	c*=k; float n=texture(noise,w.xz*.11).r; float n2=texture(noise,w.xz*.35+.3).g;
	float s=smoothstep(.55,.75,wn.y)*smoothstep(.36,.46,n*.75+n2*.35-.02+(snow_amt-1.)*.6)*COLOR.a*step(.01,snow_amt)*biome_cov;
	c=mix(c,biome_cover*(.9+.2*n2),s*(1.-burn)); c*=mix(1.,.26+.26*n2,burn);
	ALBEDO=c; ROUGHNESS=.88; SPECULAR=.25;
}
