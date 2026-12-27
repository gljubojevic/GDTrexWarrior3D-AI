shader_type spatial;
render_mode world_vertex_coords;

#include "res://arenas/shared/materials/mineral.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
varying vec3 face;

void vertex() {
	world = VERTEX;
	face = abs(NORMAL);
}

void fragment() {
	vec2 uv = face.y > .7 ? world.xz : vec2(world.x + world.z, world.y);
	vec2 cell = fract(uv / vec2(5., 2.5)) - .5;
	vec2 edge = (.5 - abs(cell)) * vec2(5., 2.5);
	float chips = texture(grain, uv * .27).r;
	float streak = texture(grain, uv * vec2(.048, .004)).r;
	float stain = texture(grain, uv * .011).r;
	float slab = texture(grain, floor(uv / vec2(5., 2.5)) * .137).r;
	float joint = smoothstep(.005, .045, min(edge.x, edge.y) + (chips - .5) * .045);
	float tie = smoothstep(.036, .066, length(edge - vec2(.43, .32)));
	float runoff = smoothstep(.47, .77, streak) * (.35 + .65 * stain);
	vec3 cement = mix(vec3(.115, .12, .128), vec3(.34, .31, .264), stain);
	ALBEDO = cement * (.52 + chips * .52 + slab * .46) * (1. - runoff * .58)
		* (.29 + .71 * joint) * (.34 + .66 * tie);
	vec2 tile = uv*.23;
	ALBEDO *= .19 + masonry(tile)*3.95;
	AO = texture(mineral_arm,tile).r;
	NORMAL_MAP = texture(mineral_normal,tile).rgb;
	NORMAL_MAP_DEPTH = .86;
	ROUGHNESS = .65 + .24 * texture(mineral_arm,tile).g;
}
