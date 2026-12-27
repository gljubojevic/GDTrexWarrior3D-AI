shader_type spatial;
render_mode world_vertex_coords;
#include "res://arenas/shared/materials/mineral.gdshaderinc"
uniform vec3 cladding : source_color;
varying vec3 pos;

void vertex() {
	pos = VERTEX;
}

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.y)*v.z);
}

void fragment() {
	vec2 grid = vec2(pos.x+pos.z,pos.y) / vec2(1.6,2.7);
	vec2 cell = fract(grid);
	float seed = hash(floor(grid));
	float seam = step(.018,cell.x)*step(.024,cell.y);
	ALBEDO = cladding * (.46 + seed*.28) * (.44+.56*seam);
	vec2 tile = vec2(pos.x + pos.z, pos.y) * 0.185;
	vec3 scale = masonry(tile);
	float grime = 0.45 + smoothstep(0.0, 3.4, pos.y) * 0.55;
	ALBEDO *= (0.23 + 3.5 * scale) * grime;
	ROUGHNESS = .24 + texture(mineral_arm, tile).g * .46;
	NORMAL_MAP = texture(mineral_normal, tile).rgb;
	NORMAL_MAP_DEPTH = 0.62;
	METALLIC = .33;
	if (pos.y > 16.4 && cell.y > .18 && cell.y < .78 && cell.x > .085) {
		ALBEDO *= .18;
		ROUGHNESS = .18;
		NORMAL_MAP_DEPTH = .05;
		float blind = .7 + .3*step(.5,fract(grid.y*10.));
		EMISSION = mix(vec3(.28,.65,1.),vec3(1.,.55,.21),step(.88,seed))
			* smoothstep(.62,1.,seed) * blind * .87;
	}
}
