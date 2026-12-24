shader_type spatial;
render_mode world_vertex_coords;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 pos;

void vertex() {
	pos = VERTEX;
}

void fragment() {
	vec2 wall = vec2(pos.x + pos.z, pos.y);
	vec2 uv = abs(NORMAL.y) > 0.7 ? pos.xz : wall;
	float chips = texture(grain, uv * .12).r;
	float stain = texture(grain, uv * vec2(.036,.008)).r;
	float leaks = texture(grain, uv * vec2(.19,.012)).r;
	vec2 panel = fract(uv / vec2(2.5, 1.5));
	float seam = step(.012, min(panel.x, panel.y));
	float fracture = texture(grain, uv * .014).r + chips * .085;
	float split = 1.0 - smoothstep(.001,.012, abs(fracture-.48));
	float wear = smoothstep(.22,.63,stain*.75 + leaks*.25);
	ALBEDO = mix(vec3(.085,.082,.09), vec3(.28,.26,.24),wear)
		* (.5+chips) * (.72+.28*seam) * (1.-.58*split);
	ROUGHNESS = .65 + .25 * chips;
}
