shader_type spatial;
render_mode cull_disabled;
uniform float now; varying vec3 c; varying float sp;
// CUSTOM=xyz van toc, w=thoi diem sinh; COLOR.a: 1=manh vun nam lai, .5=tia dat (bien mat)
void vertex(){ vec3 v=INSTANCE_CUSTOM.xyz; float t=max(0.,now-INSTANCE_CUSTOM.w); float y0=MODEL_MATRIX[3].y; float g=9.8; float tl=(v.y+sqrt(v.y*v.y+2.*g*max(y0,.0)))/g; float tt=min(t,tl);
	vec3 p=vec3(MODEL_MATRIX[3].x,y0,MODEL_MATRIX[3].z)+v*tt-vec3(0.,.5*g*tt*tt,0.); p.y=max(p.y,.03); float a=tt*(4.+v.x*2.); vec3 q=VERTEX;
	if(COLOR.a>.75){ q=vec3(q.x*cos(a)-q.y*sin(a),q.x*sin(a)+q.y*cos(a),q.z); p+=mat3(MODEL_MATRIX)*q; }
	else { vec3 d=normalize(v-vec3(0.,g*tt,0.)+.001); vec3 f=normalize(INV_VIEW_MATRIX[2].xyz); float L=length(MODEL_MATRIX[0].xyz); float fade=1.-smoothstep(.35*tl,.95*tl,t); p+=d*(VERTEX.y)*L*5.*min(1.,t*7.)*fade+normalize(cross(f,d))*VERTEX.x*L*fade; }
	if(t<=0.) p=vec3(0.,-50.,0.);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.); c=COLOR.rgb; }
void fragment(){ ALBEDO=c; ROUGHNESS=1.; }
