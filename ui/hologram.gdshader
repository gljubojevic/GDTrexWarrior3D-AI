shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform vec2 display_size;
uniform bool flat_display;
uniform vec2 compass;
uniform float dial_offset;
uniform float lens_radius;
uniform sampler2D readout : source_color, filter_linear, repeat_disable;
uniform sampler2D scenery : hint_screen_texture, filter_linear, repeat_disable;

void fragment() {
	vec4 pixel = texture(readout, UV);
	vec3 behind = texture(scenery, SCREEN_UV).rgb;
	float peak = max(behind.r, max(behind.g, behind.b));
	float ink = smoothstep(.015,.26,pixel.g);
	float scan = .97 + .03*sin(UV.y * 1024.);
	float dimming = smoothstep(.2, 1.7, peak) * smoothstep(.18, .4, pixel.a);
	float red = smoothstep(1.4, 3.5, behind.r - 3.0 * max(behind.g, behind.b));
	ALPHA = mix(pixel.a, max(pixel.a, .97), dimming) * (1. - red * (1. - ink) * .75);
	ALBEDO = pixel.rgb * mix(1.0, 2.25,ink) * scan / max(.001, pixel.a);

	// Fresnel-like rim and grazing reflection on each curved instrument lens.
	vec2 lens = (abs(UV - vec2(.5, 0.)) * display_size - vec2(dial_offset,232.)) / lens_radius;
	float radius = length(lens);
	if (flat_display) {
		// Darken glare behind the flat scales and heading tape, keeping bolts visible.
		vec2 tape = (UV * display_size - compass - vec2(0., 32.)) / vec2(356., 62.);
		float mask = max(1.0 - smoothstep(.72, 1., radius),
			1.0 - smoothstep(.54, 1., length(tape)));
		float shade = mask * mix(.37, .98, smoothstep(.2, 1.4, peak)) * (1.0 - red);
		float backing = shade * (1.0 - ALPHA);
		ALBEDO = (ALBEDO * ALPHA + vec3(.002,.012,.026) * backing) / max(.001, ALPHA + backing);
		ALPHA += backing;
	}
	float edge = smoothstep(.975, .997, radius) * (1. - smoothstep(.997, 1.006, radius));
	float glint = exp(-24. * abs(lens.x + lens.y * .32 - .72 + .24 * lens.y * lens.y));
	float reflection = (.16 * edge + .085 * glint * (1. - smoothstep(.94, 1., radius))) * (1. - ALPHA);
	ALBEDO = (ALBEDO * ALPHA + vec3(.34,.84,1.) * reflection) / max(.001, ALPHA + reflection);
	ALPHA += reflection;
}
