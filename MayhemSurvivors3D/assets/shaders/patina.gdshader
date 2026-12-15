shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D grain_map:repeat_enable,filter_linear_mipmap;
varying vec3 uvw;
varying vec3 weights;
varying vec3 pigment;
void vertex(){
 uvw=VERTEX*.79;
 weights=pow(abs(NORMAL),vec3(4.));
 weights/=max(dot(weights,vec3(1.)),.001);
 pigment=COLOR.rgb;
}
void fragment(){
 vec3 g=texture(grain_map,uvw.xy).rgb*weights.z+texture(grain_map,uvw.zy).rgb*weights.x+texture(grain_map,uvw.xz).rgb*weights.y;
 float value=max(pigment.r,max(pigment.g,pigment.b));
 float sat=value-min(pigment.r,min(pigment.g,pigment.b));
 float alloy=(1.-smoothstep(.10,.24,sat))*smoothstep(.16,.42,value);
 float wear=smoothstep(.43,.88,g.r);
 ALBEDO=pigment*(.72+g.g*.54)+vec3(.11,.085,.057)*wear*alloy;
 METALLIC=.06+alloy*.45;
 ROUGHNESS=clamp(.65-alloy*.33+g.g*.25,.26,.95);
}
