shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
// thoi tiet nam trong the gioi: kich thuoc bang met, roi trong lop khong khi sat dat, nha va cay che duoc
// mode 0 bong tuyet, 1 vet dai (mua, cat bay), 2 tro
uniform vec3 focus; uniform float span=40.; uniform float px=.05; uniform float now; uniform vec3 vel=vec3(.9,-2.4,.5); uniform float len=0.; uniform vec4 col=vec4(1.,1.,1.,.75); uniform int mode=0; uniform float sz=1.; uniform vec2 gx=vec2(0.); uniform float gk=0.;
varying float fade;
void vertex(){ vec3 o=MODEL_MATRIX[3].xyz; float sp=mode==1?.75+.5*fract(o.z*53.):.7+.6*fract(o.z*53.); float H=mode==1?16.:11.;
	vec2 sw=mode==1?vec2(0.):vec2(sin(now*.9+o.x*40.),cos(now*.7+o.z*40.))*.45;
	vec3 p; p.y=fract(o.y+vel.y*sp*now/H)*H; p.xz=focus.xz+(fract(o.xz+((vel.xz*now+gx)*sp-focus.xz)/span)-.5)*span+sw;
	float s=.062*sz*(1.+gk*1.5)*(.7+.6*fract(o.y*37.)); float m=px*(mode==1?.62:.80); float big=max(s,m);
	fade=clamp(s/m,.45,1.)*smoothstep(0.,.5,p.y)*smoothstep(H,H-2.5,p.y)*(.55+.45*fract(o.x*31.));
	vec3 c=(VIEW_MATRIX*vec4(p,1.)).xyz;
	if(mode==1){ vec2 a=normalize((VIEW_MATRIX*vec4(vel,0.)).xy); c.xy+=a*VERTEX.y*len*(.7+.6*fract(o.x*31.))+vec2(-a.y,a.x)*VERTEX.x*big*2.; }
	else { float r=now*(1.+fract(o.x*9.)*2.)+o.y*30.; c.xy+=vec2(VERTEX.x*(mode==2?.55+.45*sin(r):1.),VERTEX.y)*big*2.4; }
	POSITION=PROJECTION_MATRIX*vec4(c,1.); }
void fragment(){ ALBEDO=col.rgb; if(mode==1) ALPHA=col.a*fade*smoothstep(.5,.1,abs(UV.x-.5))*smoothstep(0.,.35,UV.y)*smoothstep(1.,.65,UV.y); else ALPHA=col.a*fade*smoothstep(.5,.15,length(UV-.5)); }
