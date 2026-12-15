shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float clock;
uniform int mode;
uniform vec4 tint:source_color;
varying float opacity;
varying float age;
float hash(vec2 p){vec3 a=fract(vec3(p.xyx)*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec2 p){
 vec2 f=fract(p); f=f*f*(3.-2.*f);vec2 i=floor(p);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex(){
 vec3 pos=MODEL_MATRIX[3].xyz;
 float seed=INSTANCE_CUSTOM.x;
 float rate=INSTANCE_CUSTOM.y;
 vec2 size=vec2(1.);
 float t=clock*rate;
 age=fract(seed+t*.18);
 opacity=1.;
 if(mode==0){
   pos.y+=age*3.8;
   pos.x+=age*age*2.2+sin(t*2.+seed*21.)*.28;
   size=vec2(.6+age*3.5,.9+age*3.);
   opacity=.54*sin(age*3.14159);
 }else if(mode==1){
   age=fract(seed+t*1.58);
   pos.y=8.*(1.-age);
   pos.x-=age*2.;
   size=vec2(.025,.69);
   opacity=.51;
 }else{
   pos.y=8.*(mode==2?1.-age:age);
   pos.x+=sin(t+seed*32.)*.68+age*2.;
   pos.z+=cos(t*1.3+seed*11.)*.72;
   size=vec2(.085*rate);
   opacity=.89*sin(age*3.14159);
 }
 vec2 offset=VERTEX.xy*size;
 if(mode==1)offset.x+=offset.y*.22;
 POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(pos,1.)+vec4(offset,0.,0.));
}
void fragment(){
 float d=length(UV-.5);
 float mask=1.-smoothstep(.06,.50,d);
 if(mode==0){
   vec2 uv=UV*4.+vec2(age*2.,age*5.);
   mask*=smoothstep(.22,.74,.62*noise(uv)+.26*noise(uv*2.3)+.12*noise(uv*5.));
 }
 ALBEDO=tint.rgb;
 ALPHA=mask*opacity;
}
