shader_type canvas_item;
render_mode unshaded;
uniform float clock_seconds = 0.0;
uniform int arena_kind = 0;
uniform float detail = 1.0;
uniform vec4 rotor_a = vec4(0.0);
uniform vec4 rotor_b = vec4(0.0);
uniform vec4 speaker_a = vec4(0.0);
uniform vec4 speaker_b = vec4(0.0);
// Elliptical masks keep housings still. Only the painted inner rotor is sampled
// at a changing angle; no screen texture, lights, extra targets or sprite edits.
vec3 rotor(vec2 uv, vec4 area, float angle) {
 if (area.z>0.0 && all(lessThan(abs(uv-area.xy),area.zw))) {
  vec2 p=(uv-area.xy)/area.zw;
  float mask=1.0-smoothstep(0.62,0.8,length(p));
  float c=cos(angle);float s=sin(angle);
  return vec3(clamp(area.xy+vec2(c*p.x-s*p.y,s*p.x+c*p.y)*area.zw,vec2(0.001),vec2(0.999)),mask);
 }
 return vec3(uv,0.0);
}
vec2 speaker(vec2 uv, vec4 area, float clock) {
 if (area.z > 0.0 && all(lessThan(abs(uv-area.xy),area.zw))) {
  vec2 p = (uv-area.xy)/area.zw;
  float mask = 1.0 - smoothstep(0.55,0.83,length(p));
  return area.xy+(uv-area.xy)*(1.0+sin(clock*4.2)*0.065*mask);
 }
 return uv;
}
// Smooth world-space turbulence for reflected light and ventilation haze.
// This changes illumination, never floor UVs, collision, actors or HUD.
float hash21(vec2 p) {
 p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);
 return fract(p.x*p.y);
}
float mist_noise(vec2 p) {
 vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(hash21(i),hash21(i+vec2(1.0,0.0)),f.x),mix(hash21(i+vec2(0.0,1.0)),hash21(i+vec2(1.0)),f.x),f.y);
}
vec3 atmosphere(vec2 uv,vec3 albedo,float t,float floor_mask) {
 vec2 p=uv*vec2(8.0,5.3);
 float cloud=mist_noise(p+vec2(-t*.11,t*.045));
 float grain=detail>.25 ? mist_noise(p*2.7+vec2(t*.06,-t*.09)) : cloud;
 float veil=smoothstep(.35,.8,cloud*.65+grain*.35);
 float edge=exp(-pow((uv.x-.14)*8.0,2.0))+exp(-pow((uv.x-.86)*8.0,2.0));
 // A changing shadow retains the original brushwork and metal grain.
 vec3 delta=-albedo*veil*.13;
 vec3 tint=vec3(.67,.72,.75);
 float haze=.0;
 if(arena_kind==0) {
  // Dust catches warm workshop light, with moving overhead crane shadows.
  float shadow=smoothstep(.72,.86,sin(uv.x*9.0+uv.y*4.0-t*.28)*.5+.5);
  delta-=albedo*shadow*.12;
  haze=veil*edge*.06;tint=vec3(.62,.54,.42);
 } else if(arena_kind==1) {
  // Reactor reflections are broken by the painted floor, not floating panels.
  float ripple=sin(uv.x*32.0+sin(uv.y*17.0+t*.7)*1.8-t*1.35);
  float sweep=pow(max(0.0,ripple),8.0)*(.3+.7*grain);
  float pool=.45+.55*sin(uv.y*8.0+uv.x*3.0);
  delta+=albedo*vec3(.07,.72,.61)*sweep*pool;
  haze=veil*edge*.10;tint=vec3(.40,.66,.64);
 } else if(arena_kind==2) {
  float a=sin(uv.x*53.0+sin(uv.y*29.0+t*.9)*1.6+t*1.2);
  float b=sin(uv.y*47.0+sin(uv.x*24.0-t*.7)*1.3-t*1.4);
  float caustic=pow(max(0.0,a*b),5.0);
  delta+=albedo*vec3(.22,.38,.48)*caustic;
  haze=veil*edge*.065;tint=vec3(.48,.65,.76);
 } else if(arena_kind==3) {
  float fire=.45+.25*sin(t*2.1+uv.x*9.0)+.16*sin(t*3.7-uv.y*13.0);
  delta+=albedo*vec3(.36,.14,.025)*fire*(.25+.75*grain);
  haze=veil*edge*.075;tint=vec3(.63,.39,.25);
 } else if(arena_kind==4) {
  float leaves=smoothstep(.32,.68,sin(uv.x*25.0+sin(uv.y*22.0-t*.5))+sin(uv.y*23.0+t*.6));
  delta-=albedo*leaves*.18;
  haze=veil*edge*.05;tint=vec3(.53,.63,.40);
 } else if(arena_kind==5) {
  // Cold air drifts across the floor in irregular, translucent wisps.
  float snow=mist_noise(uv*vec2(16.0,34.0)+vec2(-t*.45,t*.12));
  float ribbons=pow(max(0.0,sin(uv.y*46.0+cloud*4.0-t*.9)),8.0);
  haze=veil*edge*.10+ribbons*(.10+.12*grain)+smoothstep(.40,.75,snow)*.04;
  tint=vec3(.90,.95,.98);
  delta+=albedo*vec3(.04,.10,.17)*grain;
 } else if(arena_kind==6) {
  delta-=albedo*smoothstep(.35,.72,cloud)*.22;
  haze=veil*edge*.07;tint=vec3(.57,.67,.76);
 } else if(arena_kind==7) {
  float glint=pow(max(0.0,sin(uv.x*24.0-uv.y*16.0+sin(uv.y*13.0)+t*.85)),10.0);
  delta+=albedo*vec3(.36,.17,.48)*glint*(.25+.75*grain);
  haze=veil*edge*.055;tint=vec3(.63,.53,.74);
 } else if(arena_kind==8) {
  float sweep=pow(max(0.0,sin(uv.x*9.0+uv.y*5.0+t*.8)),8.0);
  delta+=albedo*vec3(.38,.09,.24)*sweep;
  delta+=albedo*vec3(.04,.20,.25)*pow(max(0.0,sin(uv.x*7.0-uv.y*6.0-t*.6)),8.0);
  haze=veil*edge*.055;tint=vec3(.67,.48,.65);
 } else {
  float wave=pow(max(0.0,sin(uv.x*19.0-uv.y*17.0+cloud*4.0-t*.7)),6.0);
  delta+=albedo*vec3(.24,.12,.42)*wave;
  haze=veil*(.025+edge*.07);tint=vec3(.56,.48,.73);
 }
 return (delta+(tint-albedo)*haze)*floor_mask*(.65+.35*detail);
}
void fragment() {
 vec2 uv=UV;
 vec4 original=texture(TEXTURE,uv);
 float t=clock_seconds;
 float rim=max(max(1.0-smoothstep(0.07,0.095,uv.x),smoothstep(0.905,0.93,uv.x)),max(1.0-smoothstep(0.08,0.105,uv.y),smoothstep(0.895,0.92,uv.y)));
 vec2 moving=uv;
 moving=speaker(moving,speaker_a,t);
 moving=speaker(moving,speaker_b,t+0.6);
 float cool=smoothstep(0.025,0.18,original.b-original.r)*smoothstep(0.15,0.5,original.g);
 float hot=smoothstep(0.12,0.4,original.r-original.b)*smoothstep(0.25,0.8,original.r);
 vec3 light=vec3(0.0);
 if (arena_kind==0) {
  vec2 a=(uv-vec2(0.245,0.085))*vec2(1.0,0.66);
  vec2 b=(uv-vec2(0.705,0.93))*vec2(1.0,0.66);
  float welding=exp(-dot(a,a)*1800.0)+exp(-dot(b,b)*2000.0);
  light+=vec3(0.12,0.17,0.2)*welding*(0.6+0.4*sin(t*2.7));
  light+=vec3(0.09,0.05,0.01)*hot*rim*(0.55+0.45*sin(t*1.6+uv.y*9.0));
  light-=vec3(0.018)*(0.5+0.5*sin(uv.x*9.0+uv.y*4.0-t*0.2))*detail;
 } else if (arena_kind==1) {
  moving.y+=sin(uv.x*55.0+t*1.8)*0.0018*cool*rim;
  light+=vec3(0.01,0.15,0.14)*cool*rim*(0.55+0.45*sin(uv.y*28.0-t*2.1));
  light+=vec3(0.003,0.018,0.02)*pow(0.5+0.5*sin(uv.y*15.0-t*0.65),12.0)*(1.0-rim)*detail;
 } else if (arena_kind==2) {
  moving+=vec2(sin(uv.y*75.0+t*1.3),cos(uv.x*60.0-t*1.1))*0.0025*cool*rim;
  light+=vec3(0.01,0.065,0.09)*cool*rim*(0.5+0.5*sin(uv.x*70.0+uv.y*35.0-t*1.5));
  light+=vec3(0.0,0.014,0.023)*pow(0.5+0.5*sin(uv.x*22.0+uv.y*29.0-t*1.2),8.0)*(1.0-rim)*detail;
 } else if (arena_kind==3) {
  moving.x+=sin(uv.y*100.0+t*2.6)*0.0015*rim*hot;
  light+=vec3(0.17,0.07,0.005)*rim*hot*(0.6+0.4*sin(t*1.5+uv.x*7.0));
  light+=vec3(0.035,0.012,0.0)*exp(-uv.y*5.0)*(0.65+0.35*sin(t*1.2+uv.x*6.0))*detail;
 } else if (arena_kind==4) {
  float plant=max(smoothstep(0.02,0.18,original.g-max(original.r,original.b*0.8)),smoothstep(0.05,0.2,original.b-original.g)*smoothstep(0.02,0.15,original.r-original.g));
  moving.x+=sin(uv.y*28.0+t*1.1)*0.0028*rim*plant;
  moving.y+=cos(uv.x*20.0+t*0.7)*0.0014*rim*plant;
  float dapple=sin(uv.x*19.0+t*0.28)*sin(uv.y*17.0-t*0.18);
  light-=vec3(0.025,0.035,0.025)*(0.5+0.5*dapple)*detail;
 } else if (arena_kind==5) {
  light+=vec3(0.02,0.055,0.08)*cool*rim*(0.5+0.5*sin(uv.x*15.0+uv.y*11.0-t*0.8));
  light-=vec3(0.014,0.018,0.024)*(0.5+0.5*sin(uv.x*7.0+uv.y*3.0-t*0.17))*detail;
 } else if (arena_kind==6) {
  light-=vec3(0.025,0.029,0.038)*(0.5+0.5*sin(uv.x*8.0+uv.y*4.0-t*0.26))*detail;
  light+=vec3(0.02,0.065,0.09)*cool*rim*(0.55+0.45*sin(t*1.1+uv.y*13.0));
 } else if (arena_kind==7) {
  float gem=smoothstep(0.02,0.15,original.b-original.g*0.8);
  light+=vec3(0.09,0.035,0.14)*gem*rim*(0.6+0.4*sin(uv.x*28.0-uv.y*12.0-t*1.2));
  light+=vec3(0.014,0.01,0.022)*pow(0.5+0.5*sin(uv.x*23.0+uv.y*14.0-t*0.4),8.0)*detail;
 } else if (arena_kind==8) {
  float bulbs=smoothstep(0.5,0.9,max(original.r,original.g));
  light+=vec3(0.14,0.07,0.09)*bulbs*rim*(0.5+0.5*sin(uv.x*65.0+uv.y*40.0-t*2.6));
  light+=vec3(0.022,0.004,0.018)*(0.5+0.5*sin(uv.x*8.0+uv.y*5.0-t*0.5))*detail;
 } else {
  float spectral=smoothstep(0.025,0.2,original.b-original.r*0.75);
  moving.y+=sin(uv.x*32.0+t*0.9)*0.0018*spectral*rim;
  light+=vec3(0.055,0.035,0.13)*spectral*rim*(0.6+0.4*sin(uv.y*23.0-t*1.2));
  light-=vec3(0.012,0.014,0.02)*(0.5+0.5*sin(uv.x*9.0-uv.y*6.0-t*0.2))*detail;
 }
 vec4 surface=original;
 if (any(notEqual(moving,uv))) { surface=texture(TEXTURE,clamp(moving,vec2(0.001),vec2(0.999))); }
 vec3 first_rotor=rotor(uv,rotor_a,t*1.35);
 if (first_rotor.z>0.0) { surface=mix(surface,texture(TEXTURE,first_rotor.xy),first_rotor.z); }
 vec3 second_rotor=rotor(uv,rotor_b,-t*1.1);
 if (second_rotor.z>0.0) { surface=mix(surface,texture(TEXTURE,second_rotor.xy),second_rotor.z); }
 float floor_mask=smoothstep(.09,.16,uv.x)*(1.0-smoothstep(.84,.91,uv.x))*smoothstep(.10,.18,uv.y)*(1.0-smoothstep(.82,.90,uv.y));
 light+=atmosphere(uv,surface.rgb,t,floor_mask);
 // Printed shadows in arena space stay still as the camera moves.
 vec3 base=surface.rgb+light;
 float luminance=dot(surface.rgb,vec3(.2126,.7152,.0722));
 vec2 press=uv*vec2(300.,200.);
 vec2 cell=fract(vec2(press.x+press.y,press.x-press.y)*.71)-.5;
 float dots=1.-smoothstep(.17,.31,length(cell));
 float shade=(1.-smoothstep(.17,.65,luminance))*floor_mask;
 vec3 paper=mix(vec3(.029,.024,.083),base,vec3(.79,.86,1.02));
 vec3 warm=max(base-.44,vec3(0.))*vec3(.19,.095,.017);
 vec3 grade=mix(base,paper+warm,floor_mask*.90);
 grade*=1.-.085*dots*shade*detail;
 COLOR=vec4(clamp(grade,vec3(0.0),vec3(1.0)),surface.a);
}
