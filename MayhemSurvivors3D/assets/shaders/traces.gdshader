shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
uniform int kind;
uniform int surface;
varying vec2 life;
void vertex(){
 life=INSTANCE_CUSTOM.xy;
 if(kind==4){
  float s=length(MODEL_MATRIX[0].xyz);
  vec4 origin=MODELVIEW_MATRIX[3];
  origin.xy+=vec2(life.y-.35,.62)*life.x*s;
  origin.y+=.13*s;
  MODELVIEW_MATRIX=mat4(vec4(s,0.,0.,0.),vec4(0.,s,0.,0.),vec4(0.,0.,s,0.),origin);
  VERTEX*=.4+life.x*.86;
 }
}
float hash(vec2 p){vec3 a=fract(vec3(p.xyx)*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void fragment(){
 vec2 p=UV*2.-1.;
 float r=length(p),t=life.x;
 float n=noise(p*9.+life.y*24.);
 float a=0.;
 vec3 ink=vec3(.055,.037,.03);
 if(kind<2){
  float d=length((p+vec2(0.,.31))*vec2(2.3,1.72));
  d=min(d,length((p-vec2(0.,.54))*vec2(2.64,2.95)));
  float tread=smoothstep(.12,.25,abs(fract((p.y+.36*abs(p.x))*4.)-.5));
  if(kind==1){
   d=length((p-vec2(0.,.26))*vec2(1.81,2.1));
   for(int i=-1;i<=1;i++){d=min(d,length((p+vec2(.41*float(i),.57-.14*abs(float(i))))*vec2(6.,3.4)));}
   tread=.78;
  }
  d+=.15*(n-.5);
  ink=surface==2?vec3(.22,.37,.49):(surface==1?vec3(.024,.088,.106):ink);
  if(d>.88)ink=surface==2?vec3(.97):vec3(.67,.54,.39);
  a=(1.-smoothstep(.88,1.12,d))*(.48+.45*tread)*(.68+.32*n);
 }else if(kind==2){
  float edge=r+.25*(n-.5)+.28*(noise(p*4.)-.5);
  float ray=abs(sin(atan(p.y,p.x+.0001)*5.+n*.54+life.y));
  float crack=(1.-smoothstep(.014,.092,ray))*(1.-smoothstep(.46,.93,r));
  float fire=(1.-smoothstep(.0,.055,t))*(1.-smoothstep(.02,.16,abs(edge-.36)));
  ink=mix(vec3(.021,.013,.018),vec3(.31,.245,.18),smoothstep(.26,.5,edge)*n);
  ink+=vec3(1.,.42,.065)*fire;
  a=max(crack,1.-smoothstep(.32,.68,edge))*.93;
 }else if(kind==3){
  float ring=abs(r-.12-.81*sqrt(t)+.024*n);
  ink=vec3(.57,.89,1.);
  a=(1.-smoothstep(.009,.058,ring))*(1.-t);
 }else{
  ink=surface==2?vec3(.94,.97,1.):(surface==1?vec3(.44,.77,.81):(surface==3?vec3(.52,.51,.5):vec3(.69,.53,.39)));
  a=(1.-smoothstep(.17,.91,r+.34*(noise(p*4.+t)-.5)))*(.33+.36*n)*(1.-t);
 }
 ALBEDO=ink;
 ALPHA=a*(1.-smoothstep(.52,1.,t));
}
