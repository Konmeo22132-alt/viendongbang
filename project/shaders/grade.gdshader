shader_type canvas_item;
uniform float amt=.34;
void fragment(){ vec2 q=SCREEN_UV-.5; float v=smoothstep(.38,.92,length(q*vec2(1.15,1.))); COLOR=vec4(.02,.035,.08,v*amt); }
