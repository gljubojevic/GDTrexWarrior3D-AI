shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;

uniform vec3 contact;
uniform float age;
varying vec3 direction;

void vertex() {
	direction = normalize(VERTEX);
}

void fragment() {
	float distance_from_hit = length(normalize(direction) - contact);
	float wave = distance_from_hit - 1.65 * age;
	float ring = 1.0 - smoothstep(.015, .072, abs(wave));
	float rim = pow(1.0 - max(0.0, dot(NORMAL, VIEW)), 3.0);
	vec2 grid = abs(fract(UV * vec2(32.,16.)) - .5);
	float lattice = smoothstep(.456,.495,max(grid.x, grid.y));
	float wake = 1.0 - smoothstep(.0,.56,abs(wave));
	ALBEDO = vec3(.08,1.8,2.4) * (ring + rim * .86 + wake * (.09 + lattice * .52));
	ALPHA = 1.0 - smoothstep(.36, 1., age);
}
