shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
uniform vec3 focus; uniform float span=40.; uniform float px=.05; uniform float now;
void vertex(){ vec3 o=MODEL_MATRIX[3].xyz; vec3 p=focus+(fract(o+vec3(now*.9+sin(now*.7+o.x*20.)*.5,-now*2.4,now*.5)/span-focus/span)-.5)*vec3(span,span*.6,span)+vec3(0.,span*.2,0.);
	vec3 v=(VIEW_MATRIX*vec4(p,1.)).xyz+vec3(VERTEX.xy*px*(1.+fract(o.y*37.)*1.4),0.); POSITION=PROJECTION_MATRIX*vec4(v,1.); }
void fragment(){ ALBEDO=vec3(1.); ALPHA=.75*smoothstep(.5,.2,length(UV-.5)); }
