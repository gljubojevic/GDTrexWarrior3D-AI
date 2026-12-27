shader_type spatial;
render_mode world_vertex_coords;
#include "res://arenas/shared/wetness.gdshaderinc"

#include "res://arenas/shared/materials/mineral.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 face_normal;

void vertex() {
	pos = VERTEX;
	face_normal = NORMAL;
}

void fragment() {
	vec2 wall = vec2(pos.x + pos.z, pos.y);
	vec2 uv = abs(face_normal.y) > 0.7 ? pos.xz : wall;
	float chips = texture(grain, uv * .36).r;
	float stain = texture(grain, uv * vec2(.027,.024)).r;
	float leaks = texture(grain, uv * vec2(.11,.027)).r;
	vec2 panel = fract(uv / vec2(2.5, 1.5));
	float seam = step(.012, min(panel.x, panel.y));
	float fracture = texture(grain, uv * .014).r + chips * .085;
	float split = 1.0 - smoothstep(.001,.012, abs(fracture-.48));
	float wear = smoothstep(.1,.84,stain*.6 + leaks*.4);
	ALBEDO = mix(vec3(.038,.037,.04), vec3(.21,.195,.18),wear)
		* (.74+.52*chips) * (.72+.28*seam) * (1.-.58*split);
	float wet = surface_water(pos.xz, leaks * .7 + chips * .3);
	vec2 tile = uv * 0.25;
	ALBEDO *= (0.25 + 4.0 * masonry(tile)) * (1.0 - .46 * wet);
	AO = texture(mineral_arm, tile).r;
	NORMAL_MAP = texture(mineral_normal, tile).rgb;
	NORMAL_MAP_DEPTH = 0.85;
	ROUGHNESS = .65 + .25 * chips - .42 * wet;
}
