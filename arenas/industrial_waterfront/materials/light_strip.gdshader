shader_type spatial;

// One UV island per lens or numeral segment. U runs along the strip.
instance uniform int bay_bit = 1;
uniform vec3 tint : source_color;
uniform float intensity : hint_range(0.0, 8.0) = 1.0;
uniform vec2 inset = vec2(0.04, 0.12);
uniform vec2 feather = vec2(0.03, 0.08);
uniform float rim_level : hint_range(0.0, 1.0) = 0.05;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;

void fragment() {
	// The lenses have no segment mask. Leave unlit bars visible as dark glass.
	int bays = int(round(UV2.x));
	float lit = (bays == 0 || (bays & bay_bit) != 0) ? 1.0 : 0.0;
	vec2 edge = min(UV, 1.0 - UV);
	vec2 softness = max(feather, 0.5 * fwidth(UV));
	vec2 coverage = smoothstep(inset - softness, inset + softness, edge);
	float mask = mix(rim_level, 1.0, coverage.x * coverage.y);
	float frost = texture(grain, UV * vec2(6.0, 0.65)).r;
	ALBEDO = tint * mix(0.06, 1.0, lit) * (0.08 + 0.12 * mask);
	EMISSION = tint * lit * intensity * mask * (0.84 + 0.32 * frost);
	ROUGHNESS = 0.22 + 0.14 * frost;
}
