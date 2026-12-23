shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform vec4 tint : source_color;
uniform float phase=0.;
uniform float span=2.3;
uniform float radius=3.;
uniform int style=0;
void vertex() {
	float u=UV.x;
	float v=UV.y;
	float head=.20+.87*(1.-pow(1.-phase,3.));
	float angle=(u-.5)*span;
	float r=radius*(.37+.57*phase+v*.12);
	float y=.32+.23*sin(3.14159*u);
	if(style==1){
		r=radius*(.33+.52*phase+.16*v);
		y=.92+.36*cos(6.28318*u+phase*2.)-.4*phase;
	} else if(style==2) {
		r=radius*(.075+.92*u);
		angle=(v-.5)*(.08+.45*u)+.021*sin(14.*u+8.*phase);
		y=1.48-.98*u;
	} else if(style==3) {
		r=radius*(.18+u*.82);
		angle=(v-.5)*(.12+1.12*u)+.04*sin(8.*u-9.*phase);
		y=1.33-.96*u+.32*sin(u*7.+phase*6.)*u;
	} else {
		angle=(clamp(head-(1.-u)*.67,0.,1.)-.5)*span;
		y+=.7*(1.-u);
	}
	VERTEX=vec3(sin(angle)*r,y,-cos(angle)*r);
}
void fragment(){
	float edge=abs(UV.y*2.-1.);
	float hot=1.-smoothstep(.025,.35,edge);
	float streak=sin(28.*UV.y+3.*sin(7.*UV.x-phase*9.));
	float falloff=(1.-smoothstep(.05,1.,edge))*smoothstep(.0,.2,UV.x)*(1.-smoothstep(.91,1.,UV.x));
	if(style==3) falloff*=.72+.28*sin(23.*UV.x-13.*phase+streak*3.);
	vec3 base=style==3?mix(vec3(1.,.48,.028),vec3(.98,.04,.008),UV.x):tint.rgb;
	ALBEDO=mix(base,vec3(1.,.96,.79),hot*.67);
	EMISSION=base*(.4+hot*.85);
	ALPHA=falloff*(.75+.23*streak)*(1.-smoothstep(.29,1.,phase));
}
