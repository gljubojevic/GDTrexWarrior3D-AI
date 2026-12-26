shader_type spatial;
render_mode world_vertex_coords;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 road;

void vertex() {
	road = VERTEX.xz;
}

void fragment() {
	vec2 bend = vec2(abs(road.x), max(abs(road.y) - 166., 0.));
	float lateral = abs(length(bend) - 64.);
	float along = min(abs(road.y), 166.) + 64. * atan(bend.y, max(bend.x, 0.001));
	float grit = texture(grain, road * .84).r;
	float chips = texture(grain, road * vec2(.18, .34)).r;
	float patches = texture(grain, road * .017).r;
	float scuff = texture(grain, vec2(lateral * .037, along * .003)).r;
	float wear = smoothstep(.25, .71, .66 * patches + .34 * scuff);
	vec2 edge = abs(fract(road / vec2(6.4, 9.)) - .5);
	float joint = smoothstep(.491, .499, max(edge.x, edge.y));
	vec3 tar = mix(vec3(.044, .049, .056), vec3(.086, .077, .069), wear);
	tar *= (.28 + .84 * grit + .61 * chips) * (1. - .54 * joint);
	float shoulder = 1. - smoothstep(.15, .22, abs(lateral - 13.));
	float stripe = step(lateral, .22) * step(.48, fract(along / 8.));
	float hatch = step(abs(lateral - 14.5), .86) * step(.54, fract((along + lateral) / 3.2));
	float paint = smoothstep(.25, .53, chips * .5 + grit * .5);
	ALBEDO = mix(tar, vec3(.72,.67,.53), max(shoulder, stripe) * paint);
	ALBEDO = mix(ALBEDO, vec3(.86,.34,.045), hatch * paint);
	ROUGHNESS = .7 + .16 * grit;
}
