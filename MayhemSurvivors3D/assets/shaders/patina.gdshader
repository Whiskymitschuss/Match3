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
 float facing=clamp(dot(normalize(NORMAL),normalize(VIEW)),0.,1.);
 float rim=pow(1.-facing,3.8);
 float sky=smoothstep(-.4,.74,NORMAL.y);
 ALBEDO=pigment*(.72+g.g*.54)+vec3(.11,.085,.057)*wear*alloy;
 // A restrained grazing reflection separates overlapping silhouettes.
 EMISSION=(vec3(.06,.099,.14)+pigment*.097)*rim*sky;
 METALLIC=.05+alloy*.51;
 SPECULAR=.32+alloy*.23;
 ROUGHNESS=clamp(.57-alloy*.29+g.g*.2+wear*.11,.25,.95);
}
