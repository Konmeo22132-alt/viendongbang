shader_type canvas_item;
uniform float amt=.34; uniform vec4 tone=vec4(1.); uniform float fl=0.;
void fragment(){ vec2 q=SCREEN_UV-.5; float v=smoothstep(.38,.92,length(q*vec2(1.15,1.)))*amt; float k=(1.-min(tone.r,min(tone.g,tone.b)))*.55; COLOR=vec4(mix(vec3(.02,.035,.08),tone.rgb*tone.rgb*.35,k),max(v,k*.5)); COLOR=mix(COLOR,vec4(1.,.80,.52,1.),fl*(1.-length(q)*.7)); }
