shader_type spatial;
render_mode unshaded,cull_front,depth_draw_never;
uniform vec4 sky_top:source_color=vec4(.04,.06,.10,1.0);
uniform vec4 horizon:source_color=vec4(.12,.17,.22,1.0);
varying float height_fraction;
void vertex(){height_fraction=VERTEX.y/70.0;}
void fragment(){ALBEDO=mix(horizon.rgb,sky_top.rgb,smoothstep(0.0,0.8,height_fraction));}
