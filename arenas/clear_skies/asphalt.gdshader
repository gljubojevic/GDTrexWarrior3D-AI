shader_type spatial;
render_mode world_vertex_coords;

#include "res://arenas/shared/materials/asphalt.gdshaderinc"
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
	vec2 tile = road / 5.2;
	vec3 arm = texture(asphalt_arm,tile).rgb;
	float wheels = 1. - smoothstep(.34,1.14,abs(lateral-3.1)+scuff*.46);
	float dust = smoothstep(13.,20.,lateral + 4.*chips);
	vec3 tar = road_stone(tile) * mix(vec3(.78,.76,.76),vec3(1.47,1.18,.92),wear);
	tar = mix(tar * (1.-.39*wheels),vec3(.18,.129,.072),dust*wear*.6);
	tar *= (.28 + .84 * grit + .61 * chips) * (1. - .54 * joint);
	float shoulder = 1. - smoothstep(.15, .22, abs(lateral - 13.));
	float stripe = step(lateral, .22) * step(.48, fract(along / 8.));
	float hatch = step(abs(lateral - 14.5), .86) * step(.54, fract((along + lateral) / 3.2));
	float paint = smoothstep(.32, .62, chips * .5 + grit * .5) * smoothstep(.014,.059,tar.r);
	ALBEDO = mix(tar, vec3(.72,.67,.53), max(shoulder, stripe) * paint);
	ALBEDO = mix(ALBEDO, vec3(.86,.34,.045), hatch * paint);
	NORMAL_MAP = texture(asphalt_normal,tile).rgb;
	NORMAL_MAP_DEPTH = .73;
	AO = arm.r;
	ROUGHNESS = .29 + .48 * arm.g + .13 * grit;
}
