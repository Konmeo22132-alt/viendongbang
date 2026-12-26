shader_type spatial;
uniform sampler2D noise : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mask : filter_linear, repeat_disable;
uniform sampler2D tr : filter_linear, repeat_disable;
uniform sampler2D scar : filter_linear, repeat_disable;
varying vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float fur(vec2 p,vec4 m){ float a=mix(p.x*.35+p.y,p.x-p.y*.25,step(.5,m.b)); return sin(a*6.6)*m.g; }
float hgt(vec2 p){
	vec2 uv=(p+96.)/192.; vec4 m=texture(mask,uv); float ins=step(0.,uv.x)*step(uv.x,1.)*step(0.,uv.y)*step(uv.y,1.);
	float h=texture(noise,p*.045).r*.7+texture(noise,p*.22).g*.09*(1.-m.r*.5);
	h+=(texture(scar,uv).r-.5)*2.1*ins; h+=fur(p,m)*.05*ins; h-=m.a*.22*ins; return h;
}
void fragment(){
	vec2 p=w.xz; vec2 uv=(p+96.)/192.; float ins=step(0.,uv.x)*step(uv.x,1.)*step(0.,uv.y)*step(uv.y,1.);
	if(ins>.5&&texture(tr,((p+96.)/.3+.5)/640.).r>.5) discard;
	vec4 m=texture(mask,clamp(uv,.004,.996)); vec4 s=texture(scar,uv); s=mix(vec4(.5,0.,0.,1.),s,ins);
	float n=texture(noise,p*.05).r; float f=texture(noise,p*.31).g; float g=texture(noise,p*1.3).g;
	float e=.11; float h0=hgt(p); vec3 nn=normalize(vec3(h0-hgt(p+vec2(e,0.)),e*1.05,h0-hgt(p+vec2(0.,e))));
	vec3 c=mix(vec3(.69,.68,.685),vec3(.83,.815,.80),n)*(.94+.1*g);
	float grime=smoothstep(.50,.78,texture(noise,p*.09+.4).b*.75+f*.4); c=mix(c,vec3(.52,.47,.42),grime*.25*(1.-m.g));
	c=mix(c,mix(vec3(.45,.43,.42),vec3(.62,.60,.59),f),clamp(m.r*(1.1-f*.45),0.,1.)); c=mix(c,vec3(.27,.25,.24),clamp(m.a*1.2-f*.35,0.,1.)*.8);
	c=mix(c,vec3(.36,.30,.24),smoothstep(.25,.95,-fur(p,m))*(.35+.65*smoothstep(.42,.6,n))*.62);
	float d=s.g*1.25; vec3 dirt=mix(vec3(.17,.13,.10),vec3(.34,.27,.21),f)*(.7+.6*g); c=mix(c,dirt,smoothstep(.12,.62,d+(f-.5)*.5*step(.02,s.g)));
	c=mix(c,vec3(.30,.02,.02),smoothstep(.1,.6,s.b)*.85);
	float far=smoothstep(96.,190.,max(abs(p.x),abs(p.y))); c=mix(c,vec3(.80,.82,.86),far);
	ALBEDO=c; NORMAL=normalize((VIEW_MATRIX*vec4(mix(nn,vec3(0.,1.,0.),far*.8),0.)).xyz); ROUGHNESS=.93; SPECULAR=.15;
}
