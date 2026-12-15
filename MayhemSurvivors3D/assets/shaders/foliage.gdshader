shader_type spatial;
render_mode cull_disabled;
uniform float clock;
uniform vec3 source_point;
uniform float shock_age=2.0;
varying vec3 tint;
void vertex(){
 vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float sway=sin(clock*1.83+world.x*.78+world.z)+.38*sin(clock*3.4+world.z*1.59);
 VERTEX.x+=UV.y*sway*(.068+world.y*.014);
 if(shock_age<1.6){
  vec2 away=world.xz-source_point.xz;
  float dist=length(away);
  float time=shock_age-dist*.12;
  float pulse=sin(clamp(time,0.,.8)*7.854)*(1.-smoothstep(.0,.8,time));
  VERTEX.xz+=away/max(dist,.01)*pulse*.61*UV.y*(1.-smoothstep(.5,6.5,dist));
 }
 tint=COLOR.rgb;
}
void fragment(){
 if(!FRONT_FACING) NORMAL=-NORMAL;
 float vein=1.-smoothstep(.0,.05,abs(UV.x-.5));
 ALBEDO=tint*(.58+.52*UV.y+.16*vein);
 ROUGHNESS=.78;
 BACKLIGHT=tint*.24;
}
