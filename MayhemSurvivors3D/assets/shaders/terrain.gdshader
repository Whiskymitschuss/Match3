shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D diffuse_map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 base_color:source_color;
uniform vec4 accent:source_color;
uniform int terrain;
uniform float clock;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 bool metal=terrain==1||terrain==2||terrain==3||terrain==6||terrain==8||terrain==9;
 bool wet=terrain==2||terrain==6||terrain==4;
 vec2 st=p/(metal?13.:10.);
 vec3 rock=texture(diffuse_map,st).rgb;
 float luma=dot(rock,vec3(.27,.58,.15));
 float cloud=sin(p.x*.57+clock*.12)*cos(.44*p.y+sin(p.x*.85)+clock*.16);
 float ao=smoothstep(.0,1.9,min(19.9-abs(p.x),13.9-abs(p.y)));
 vec3 c=mix(rock,rock*base_color.rgb*2.1,metal?.55:.23);
 vec2 grid=abs(fract(p/vec2(4.,2.8))-.5);
 float edge=max(grid.x,grid.y);
 float seam=smoothstep(.491,.499,edge);
 if(metal){
   c=mix(c,base_color.rgb*.68,.36);
   c*=1.-.7*seam;
   c+=.07*(smoothstep(.485,.49,edge)-seam);
   vec2 bolt=(grid-vec2(.465,.45))*vec2(4.,2.8);
   c*=1.-.6*(1.-smoothstep(.028,.046,length(bolt)));
 }else if(terrain==0){
   float track=abs(abs(length(p-vec2(6.,-4.))-9.)-1.);
   c*=1.-.24*(1.-smoothstep(.12,.22,track))*step(.4,fract(atan(p.y+4.,p.x-6.)*31.+track));
 }
 float water=wet?smoothstep(.35,.68,cloud+.32-luma*.35):0.;
 c=mix(c,c*.54+vec3(.045,.085,.12),water);
 vec3 nm=texture(relief,st).rgb;
 if(wet){
   vec2 cell=fract(p*1.7)-.5;
   float t=fract(clock*1.7+fract(dot(floor(p*1.7),vec2(.771,.183))));
   nm.xy+=cell*(1.-t)*water*(1.-smoothstep(.0,.04,abs(length(cell)-t*.46)));
 }
 NORMAL_MAP=nm;
 NORMAL_MAP_DEPTH=mix(metal?.52:.94,.22,water);
 ALBEDO=(terrain==4?.68:(terrain==5?.81:1.))*c*(.48+.52*ao)*(.91+.12*cloud);
 ROUGHNESS=mix(metal?.58:.91,.31,water);
 METALLIC=metal?.31:0.;
}
