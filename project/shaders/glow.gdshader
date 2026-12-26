shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled;
// CUSTOM.x: 0 vet sang, 1 tron, 2 quang sang tren dat, 3 luoi lua dau nong, 4 vanh song xung kich, 5 bong khoi. CUSTOM.y = hat giong
varying vec4 col; varying float k; varying float sd;
void vertex(){ col=COLOR; k=INSTANCE_CUSTOM.x; sd=INSTANCE_CUSTOM.y; vec3 ax=MODEL_MATRIX[0].xyz; vec3 o=MODEL_MATRIX[3].xyz; float w=length(MODEL_MATRIX[1].xyz); vec3 f=normalize(INV_VIEW_MATRIX[2].xyz);
	vec3 p; if(k>1.5&&k<2.5||k>3.5) p=o+vec3(VERTEX.x,0.,VERTEX.y)*w; else if(k>.5&&k<1.5) p=o+(INV_VIEW_MATRIX[0].xyz*VERTEX.x+INV_VIEW_MATRIX[1].xyz*VERTEX.y)*w; else p=o+ax*VERTEX.x+normalize(cross(f,ax)+vec3(1e-4))*VERTEX.y*w;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.); }
void fragment(){
	vec2 q=UV*2.-1.; float a; vec3 c=col.rgb;
	if(k>4.5){ a=smoothstep(1.,.15,length(q))*col.a; ALBEDO=c*a; ALPHA=a; }
	else if(k>3.5){ float r=length(q); float an=atan(q.y,q.x); float w=1.+.07*sin(an*9.+sd*30.)+.05*sin(an*23.-sd*50.); r*=w; a=smoothstep(.55,.86,r)*smoothstep(1.,.90,r)*col.a; ALBEDO=c*a; ALPHA=a; }
	else {
	if(k>2.5){ float x=UV.x; float w=.62*pow(max(x,.001),.45)*pow(max(1.-x,0.),.9)*(1.+.35*sin(x*21.+sd*40.)); float y=abs(q.y); a=smoothstep(w,w*.25,y)*step(.01,w); float side=smoothstep(.34,.0,abs(x-.16)*2.4)*smoothstep(.95,.1,y)*.8; a=max(a,side); c=mix(c,vec3(3.2,2.7,1.9),smoothstep(w*.55,0.,y)*(1.-x)); }
	else if(k>.5){ a=pow(max(0.,1.-length(q)),k>1.5?1.5:1.8); if(k<1.5) c=mix(c,c+vec3(.6),a*a); }
	else { a=(1.-abs(q.y))*smoothstep(-1.,.8,q.x); }
	a*=col.a; ALBEDO=c*a; ALPHA=clamp(a*(k>1.5&&k<2.5?.0:.85),0.,1.); } }
