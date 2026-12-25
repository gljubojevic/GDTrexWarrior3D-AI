shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform vec4 tint : source_color;
uniform float phase;
varying float span;

void vertex() {
	span = abs(VERTEX.x);
}

void fragment() {
	// Sweep the live shield color from the Manta's spine toward both wingtips.
	float wave = 1.0 - smoothstep(.05, .86, abs(span - phase * 4.5));
	ALBEDO = tint.rgb * 1.6;
	ALPHA = wave * .58 * (1.0 - smoothstep(.72, 1., phase));
}
