shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
// thoi tiet: mode 0 bong tuyet, 1 vet dai (mua, cat bay), 2 tro va tan lua
uniform vec3 focus; uniform float span=40.; uniform float px=.05; uniform float now; uniform vec3 vel=vec3(.9,-2.4,.5); uniform float len=0.; uniform vec4 col=vec4(1.,1.,1.,.75); uniform int mode=0; uniform float sz=1.;
varying float hot; varying float fade;
void vertex(){ vec3 o=MODEL_MATRIX[3].xyz; float sp=mode==1?.75+.5*fract(o.z*53.):1.; vec3 sw=mode==1?vec3(0.):vec3(sin(now*.7+o.x*20.)*.5);
	vec3 p=focus+(fract(o+(vel*now*sp+sw)/span-focus/span)-.5)*vec3(span,span*.6,span)+vec3(0.,span*.2,0.);
	hot=mode==2?step(.80,fract(o.y*71.)):0.; fade=.55+.45*fract(o.x*31.); vec3 c=(VIEW_MATRIX*vec4(p,1.)).xyz; float s=px*sz*(1.+fract(o.y*37.)*1.4);
	if(mode==1){ vec2 a=normalize((VIEW_MATRIX*vec4(vel,0.)).xy); c.xy+=a*VERTEX.y*len*(.7+.6*fade)+vec2(-a.y,a.x)*VERTEX.x*s; } else c.xy+=VERTEX.xy*s*(1.+hot*.4);
	POSITION=PROJECTION_MATRIX*vec4(c,1.); }
void fragment(){ if(mode==1){ ALBEDO=col.rgb; ALPHA=col.a*fade*smoothstep(.5,.1,abs(UV.x-.5))*smoothstep(0.,.35,UV.y)*smoothstep(1.,.65,UV.y); }
	else { ALBEDO=mix(col.rgb,vec3(3.,1.05,.22)*(.6+.5*sin(now*9.+fade*40.)),hot); ALPHA=mix(col.a,1.,hot)*smoothstep(.5,.2,length(UV-.5)); } }
