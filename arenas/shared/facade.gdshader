shader_type spatial;
render_mode world_vertex_coords;
#include "res://arenas/shared/materials/mineral.gdshaderinc"
uniform vec3 cladding : source_color;
varying vec3 pos;
varying vec3 axis;

void vertex() {
	pos = VERTEX;
	axis = abs(normalize(NORMAL));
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
	// Offset the interior behind the glass. Fade the thin slats at distance.
	if (pos.y > 16.4 && axis.y < .5) {
		vec2 pixel = max(fwidth(grid), vec2(.003));
		vec2 inset = abs(cell - .5);
		vec2 pane = 1. - smoothstep(vec2(.43,.34) - pixel * .5, vec2(.43,.34) + pixel * .5, inset);
		float glass = pane.x * pane.y;
		vec3 ray = normalize(CAMERA_POSITION_WORLD - pos);
		float facing = clamp(dot(axis, abs(ray)), .32, 1.);
		vec2 inside = cell - .18 * vec2(axis.x > .5 ? ray.z : ray.x, ray.y) / facing;
		float room = hash(floor(grid / vec2(3.,1.)));
		float shade = smoothstep(.0,.16,min(inside.x,1.-inside.x)) * smoothstep(.0,.28,inside.y);
		float blind = mix(.76 + .24 * step(.5, fract(grid.y * 10.)), .88, smoothstep(.02,.11,pixel.y));
		float light = smoothstep(.64,.99,room * .72 + seed * .28);
		vec3 reflection = mix(vec3(.009,.016,.027),vec3(.09,.16,.23),pow(1.-facing,2.));
		ALBEDO = mix(ALBEDO, reflection * (.62 + .6 * seed), glass);
		ROUGHNESS = mix(ROUGHNESS, .16 + .08 * seed, glass);
		NORMAL_MAP_DEPTH = mix(.62,.035,glass);
		EMISSION = mix(vec3(.31,.61,1.),vec3(1.,.52,.19),step(.58,seed))
			* light * blind * glass * (.23 + .95 * shade);
	}
}
