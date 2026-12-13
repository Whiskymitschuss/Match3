shader_type spatial;
render_mode diffuse_burley;
uniform vec4 base_color:source_color=vec4(0.3,0.3,0.3,1.0);
uniform vec4 accent:source_color=vec4(0.2,0.8,0.7,1.0);
uniform int terrain=0;
varying vec3 world;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=world.xz;
 float grain=noise(p*19.0), n=noise(p*0.8)*0.6+noise(p*3.1)*0.25+grain*0.15;
 vec2 tile=abs(fract((p+vec2(22,16))/vec2(4.4,3.8))-0.5);
 float seam=smoothstep(0.478,0.497,max(tile.x,tile.y));
 float scratches=smoothstep(0.91,0.98,noise(p*vec2(72.0,2.0)))*0.10;
 vec3 c=base_color.rgb*(0.79+0.35*n)-seam*0.09+scratches;
 float rough=0.76,metal=0.24;
 if(terrain==0){float crack=smoothstep(0.025,0.0,abs(noise(p*1.6)+noise(p*4.2)*0.2-0.58));c=base_color.rgb*(0.88+n*0.28)-crack*0.07;rough=0.96;metal=0.0;}
 if(terrain==2 || terrain==6){float puddle=smoothstep(0.62,0.76,noise(p*.46));rough=mix(.72,.18,puddle);c=mix(c,c*0.73,puddle);}
 if(terrain==4){c=mix(c,vec3(.16,.24,.14),smoothstep(.55,.78,n));metal=0.0;rough=.98;}
 if(terrain==5){float snow=smoothstep(.42,.65,n);c=mix(c,vec3(.71,.81,.87),snow);rough=mix(.27,.88,snow);metal=0.0;}
 if(terrain==7){c+=accent.rgb*pow(noise(p*vec2(2.4,.65)),18.0)*.24;rough=.42;}
 if(terrain==9){float circuit=smoothstep(.98,1.0,sin(p.x*3.0)*sin(p.y*3.0));c+=accent.rgb*circuit*.1;}
 ALBEDO=c;METALLIC=metal;ROUGHNESS=rough;
}
