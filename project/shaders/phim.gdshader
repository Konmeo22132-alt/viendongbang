shader_type canvas_item;
// chat phim: mo ngoai tieu cu theo chieu doc man hinh, mau, hat, vien toi, vien den 2.39:1
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float fy=.55; uniform float fr=.22; uniform float blur=5.; uniform float up=1.; uniform float dn=1.;
uniform vec3 lift=vec3(0.); uniform vec3 gam=vec3(1.); uniform vec3 gain=vec3(1.); uniform float sat=1.; uniform float con=1.;
uniform float grain=.035; uniform float vig=.55; uniform float black=0.; uniform float white=0.; uniform float t=0.; uniform float bars=1.; uniform float ca=.0012;
float h(vec2 p){ return fract(sin(dot(p,vec2(12.9898,78.233))+t*7.13)*43758.5453); }
void fragment(){
	vec2 uv=SCREEN_UV; float d=uv.y-fy; float b=max(0.,abs(d)-fr)/(1.-fr); b=smoothstep(0.,1.,b*1.6)*blur*(d<0.?up:dn);
	vec2 px=SCREEN_PIXEL_SIZE*b; vec3 c=vec3(0.); float w=0.;
	if(b<.35){ vec2 o=(uv-.5)*ca; c=vec3(texture(scr,uv+o).r,texture(scr,uv).g,texture(scr,uv-o).b); w=1.; }
	else for(int i=0;i<40;i++){ float a=float(i)*2.39996+h(uv)*.6; float r=sqrt((float(i)+.5)/40.); vec3 s=textureLod(scr,uv+vec2(cos(a),sin(a))*r*px*2.6,min(1.5,b*.14)).rgb; float k=1.+dot(s,vec3(.33))*1.5; c+=s*k; w+=k; }
	c/=w; float l=dot(c,vec3(.2126,.7152,.0722)); c=mix(vec3(l),c,sat); c=(c-.42)*con+.42; c=pow(max(c*gain+lift*(1.-c),0.),1./gam);
	vec2 q=uv-.5; c*=1.-vig*smoothstep(.25,.85,length(q*vec2(1.1,1.25))); c+=(h(uv*vec2(1.3,.9))-.5)*grain*(1.-l*.5);
	c=mix(c,vec3(1.,.96,.9),white); c*=1.-black; if(uv.y<.1282*bars||uv.y>1.-.1282*bars) c=vec3(0.); COLOR=vec4(c,1.);
}
