shader_type spatial;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform sampler2D mask : filter_linear, repeat_disable;
uniform sampler2D tr : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D scar : filter_linear, repeat_disable;
uniform vec3 ca; uniform vec3 cb; uniform vec3 gr; uniform vec3 ra; uniform vec3 rb; uniform vec3 rut; uniform vec3 fu; uniform vec3 da; uniform vec3 db; uniform vec3 farc;
uniform float wet=0.; uniform float dune=0.; uniform float paddy=0.; uniform float grass=0.;
varying vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float fur(vec2 p,vec4 m){ float a=mix(p.x*.35+p.y,p.x-p.y*.25,step(.5,m.b)); return sin(a*6.6)*m.g; }
float dn(vec2 p){ float k=texture(noise,p*.013).r*9.; return dune*(sin(p.x*1.9+p.y*.8+k)*.045+sin(p.x*.23+p.y*.31+k*.7)*.5); }
float hgt(vec2 p){
	vec2 uv=(p+96.)/192.; vec4 m=texture(mask,uv); float ins=step(0.,uv.x)*step(uv.x,1.)*step(0.,uv.y)*step(uv.y,1.);
	float h=texture(noise,p*.045).r*.7+texture(noise,p*.22).g*.09*(1.-m.r*.5);
	h+=(texture(scar,uv).r-.5)*2.1*ins; h+=fur(p,m)*.05*ins; h-=m.a*.22*ins; if(dune>0.) h+=dn(p)*(1.-m.r*.8); return h;
}
void fragment(){
	vec2 p=w.xz; vec2 uv=(p+96.)/192.; float ins=step(0.,uv.x)*step(uv.x,1.)*step(0.,uv.y)*step(uv.y,1.);
	if(ins>.5&&texture(tr,((p+96.)/.3+.5)/640.).r>.5) discard;
	vec4 m=texture(mask,clamp(uv,.004,.996)); vec4 s=texture(scar,uv); s=mix(vec4(.5,0.,0.,1.),s,ins);
	float n=texture(noise,p*.05).r; float f=texture(noise,p*.31).g; float g=texture(noise,p*1.3).g;
	float e=.11; float h0=hgt(p); vec3 nn=normalize(vec3(h0-hgt(p+vec2(e,0.)),e*1.05,h0-hgt(p+vec2(0.,e))));
	vec3 c=mix(ca,cb,n)*(.94+.1*g);
	if(grass>0.){ float t1=texture(noise,p*.72).g; float t2=texture(noise,p*2.6+.2).g; c*=mix(1.,.62+.75*t1*.6+.4*t2,grass*(1.-m.r)); }
	float grime=smoothstep(.50,.78,texture(noise,p*.09+.4).b*.75+f*.4); c=mix(c,gr,grime*mix(.25,.55,grass)*(1.-m.g));
	c=mix(c,mix(ra,rb,f),clamp(m.r*(1.1-f*.45),0.,1.)); c=mix(c,rut,clamp(m.a*1.2-f*.35,0.,1.)*.8);
	c=mix(c,fu,smoothstep(.25,.95,-fur(p,m))*(.35+.65*smoothstep(.42,.6,n))*.62);
	float d=s.g*1.25; vec3 dirt=mix(da,db,f)*(.7+.6*g); c=mix(c,dirt,smoothstep(.12,.62,d+(f-.5)*.5*step(.02,s.g)));
	c=mix(c,vec3(.30,.02,.02),smoothstep(.1,.6,s.b)*.85);
	float wt=0.;
	if(wet>0.){ float pd=texture(noise,p*.034+.17).b*.62+texture(noise,p*.11).r*.38; wt=smoothstep(.60,.66,pd+m.a*.10+m.r*.05-d*.2)*wet*(1.-m.g*(1.-paddy)); }
	if(paddy>0.){ float a=mix(p.x*.35+p.y,p.x-p.y*.25,step(.5,m.b)); float rw=sin(a*5.2); float br=texture(noise,p*1.9).g; float pl=smoothstep(.05,.55,rw+br*1.1-.55)*smoothstep(.5,.95,m.g);
		wt=max(wt,smoothstep(.45,.75,m.g)*(1.-pl*.85)*(1.-smoothstep(.1,.5,d))); c=mix(c,mix(vec3(.16,.34,.07),vec3(.44,.62,.16),br*(.7+.6*n)),pl*(1.-smoothstep(.1,.5,d))); }
	if(wt>0.){ vec3 sky=mix(vec3(.30,.36,.38),vec3(.62,.70,.72),texture(noise,p*.02+vec2(TIME*.004,0.)).r); float rp=texture(noise,p*.9+vec2(TIME*.11,TIME*.07)).g; c=mix(c,mix(da*1.1,sky,.52+.35*rp),wt*.86); nn=mix(nn,normalize(vec3((rp-.5)*.25,1.,(rp-.5)*.2)),wt); }
	float far=smoothstep(96.,190.,max(abs(p.x),abs(p.y))); c=mix(c,farc,far);
	ALBEDO=c; NORMAL=normalize((VIEW_MATRIX*vec4(mix(nn,vec3(0.,1.,0.),far*.8),0.)).xyz); ROUGHNESS=mix(.93,.12,wt); SPECULAR=mix(.15,.6,wt);
}
