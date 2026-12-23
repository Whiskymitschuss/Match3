shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
void fragment() {
	vec2 x = (UV - vec2(.5)) * 2.0;
	float d = dot(x,x);
	float soft = 1.0 - smoothstep(.02,.98,d);
	float core = 1.0 - smoothstep(.0,.27,d);
	ALBEDO = vec3(.009,.007,.024);
	ALPHA = soft * .34 + core * .24;
}
