shader_type spatial;
render_mode world_vertex_coords;
#include "res://arenas/shared/materials/mineral.gdshaderinc"
uniform vec3 tint : source_color;
varying vec3 world;
varying vec3 face;

void vertex() {
	world = VERTEX;
	face = abs(NORMAL);
}

void fragment() {
	vec2 uv = (face.y > .7 ? world.xz : (face.x > .7 ? world.zy : world.xy));
	vec2 edge = abs(fract(uv / vec2(3.6, 1.8)) - .5);
	float seam = smoothstep(.49, .498, max(edge.x,edge.y));
	vec2 tile = uv * .36;
	vec3 grain = texture(mineral, tile).rgb;
	vec3 arm = texture(mineral_arm, tile).rgb;
	float rust = smoothstep(.51, .79, arm.g) * .34;
	ALBEDO = mix(tint, vec3(.14,.057,.027),rust) * (.44 + grain * 2.8) * (1.0 - seam * .6);
	METALLIC = .55 - rust;
	ROUGHNESS = .18 + .54 * arm.g;
	NORMAL_MAP = texture(mineral_normal, tile).rgb;
	NORMAL_MAP_DEPTH = .26;
	AO = arm.r;
}
