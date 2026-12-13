shader_type spatial;
render_mode diffuse_burley;
uniform vec4 tint:source_color=vec4(.04,.18,.25,1.0);
varying vec3 pos;
void vertex(){pos=VERTEX;VERTEX.y+=sin(VERTEX.x*1.3+TIME*.8)*.07+cos(VERTEX.z*.9+TIME)*.06;}
void fragment(){float foam=pow(.5+.5*sin(pos.x*1.3+TIME*.8)*cos(pos.z*.9+TIME),10.0);ALBEDO=tint.rgb+foam*.1;ROUGHNESS=.22;METALLIC=.45;}
