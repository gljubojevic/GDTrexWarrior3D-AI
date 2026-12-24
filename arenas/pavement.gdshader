shader_type spatial;
render_mode world_vertex_coords;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 road;

void vertex() {
	road = VERTEX.xz;
}

void fragment() {
	float grit = texture(grain, road * vec2(.15, .41)).r;
	float wet = smoothstep(.3, .65, texture(grain, road * .018).r + grit * .18);
	vec2 edge = abs(fract(road / vec2(5., 8.)) - .5);
	float joint = smoothstep(.493, .499, max(edge.x, edge.y));
	float paint = step(abs(abs(abs(road.x)-38.)-8.), .095);
	paint *= step(.32, grit) * (1.-step(58.,abs(road.y)));
	float express = abs(abs(road.x)-78.);
	paint += step(abs(express-9.),.14) * step(.32,grit) * (1.-step(111.,abs(road.y)));
	ALBEDO = mix(vec3(.045,.061,.084), vec3(.54,.55,.49),paint)
		* (.48 + grit) * (1.-.7*joint);
	ROUGHNESS = mix(.62,.085,wet) + grit * .085;
	METALLIC = .32;
	NORMAL = normalize(NORMAL + vec3(grit-.5,0.,texture(grain,road*.26).r-.5)*.24);
}
