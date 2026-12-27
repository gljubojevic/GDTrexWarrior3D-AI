shader_type fog;

uniform vec3 tint : source_color;
uniform float peak_density;
uniform float bank_width;
uniform vec2 wind;
uniform float airglow = 0.0;

// Continuous 3D value noise, sampled in metres so banks stay anchored as the camera turns.
float random_corner(vec3 p) {
	vec3 v = fract(p * vec3(.1031, .1030, .0973));
	v += dot(v, v.yxz + 33.33);
	return fract((v.x + v.y) * v.z);
}

float field(vec3 p) {
	vec3 cell = floor(p);
	vec3 u = fract(p);
	u = u * u * (3.0 - 2.0 * u);
	vec3 x = vec3(1., 0., 0.);
	vec3 y = vec3(0., 1., 0.);
	vec3 z = vec3(0., 0., 1.);
	return mix(
		mix(mix(random_corner(cell), random_corner(cell+x), u.x),
			mix(random_corner(cell+y), random_corner(cell+y+x), u.x), u.y),
		mix(mix(random_corner(cell+z), random_corner(cell+z+x), u.x),
			mix(random_corner(cell+z+y), random_corner(cell+z+y+x), u.x), u.y), u.z);
}

void fog() {
	vec3 p = WORLD_POSITION;
	vec2 drift = wind * TIME;
	// Faster wisps shear across the broader, flatter banks.
	vec3 q = vec3(p.xz - drift, p.y * 3.8) / bank_width;
	float bank = field(q + vec3(4.3, 10.1, 7.6));
	float wisp = field(q * 2.8 - vec3(drift * .85 / bank_width, 0.));
	float coverage = smoothstep(.42, .69, bank * .61 + wisp * .39);
	float height = UVW.y * 2. - 1.;
	float layer = 1. - smoothstep(.06, .94, abs(height + (bank - .5) * .48));
	// Taper bounded banks at the shoreline, including where they meet the quay.
	vec2 edge = min(UVW.xz, 1. - UVW.xz);
	layer *= smoothstep(0., .06, min(edge.x, edge.y));
	DENSITY = peak_density * layer * (.018 + coverage);
	ALBEDO = tint;
	EMISSION = tint * airglow;
}
