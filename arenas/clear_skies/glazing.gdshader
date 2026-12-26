shader_type spatial;
render_mode world_vertex_coords;
uniform vec3 tint : source_color;
varying vec3 world;

void vertex() {
	world = VERTEX;
}

void fragment() {
	vec2 uv = vec2(world.x + world.z, world.y);
	vec2 pane = uv / vec2(2.4, 3.5);
	vec2 local = fract(pane);
	vec2 seed = fract(floor(pane) * vec2(.1031, .0973));
	float shade = fract((seed.x + 5.3) * (seed.y + 4.7) * 31.);
	float glass = step(.06, local.x) * step(.15, local.y);
	float spine = step(.94, fract(uv.x / 12.));
	float sky = clamp(.35 + .5 * VIEW.y + world.y * .004, .12, 1.);
	vec3 window = mix(tint * .13, vec3(.12,.29,.44), sky) * (.4 + .68 * shade);
	ALBEDO = mix(mix(tint, window, glass), vec3(.05,.07,.092), spine);
	ROUGHNESS = mix(.58, .24, glass);
	METALLIC = .38;
	EMISSION = vec3(.84,.6,.35) * step(.968, shade) * glass * (1. - spine);
}
