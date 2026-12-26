shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float height = (local.y + 15.) / 30.;
	float edge = smoothstep(.0, .85, abs(dot(NORMAL, VIEW)));
	float haze = texture(grain, local.xy * .013 + vec2(TIME * .002, 0.)).r;
	ALBEDO = vec3(1., .63, .3);
	ALPHA = .12 * edge * (.6 + haze * .65) * smoothstep(.0, .85, height)
		* smoothstep(2., 8., -VERTEX.z);
}
