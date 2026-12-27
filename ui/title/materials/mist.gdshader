shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D cloud : repeat_enable;
uniform vec3 tint : source_color = vec3(0.85, 0.8, 0.76);
void fragment() {
	vec2 p = UV * vec2(1.1, 0.34);
	float vapor = texture(cloud, p + vec2(TIME * 0.024, TIME * 0.015)).r;
	vapor += texture(cloud, p * 1.83 + vec2(-TIME * 0.014, TIME * 0.012)).r * 0.65;
	float edge = 1.0 - smoothstep(0.14, 0.51, length(UV - 0.5));
	ALBEDO = tint;
	ALPHA = 0.16 * smoothstep(0.58, 1.43, vapor) * edge;
}
