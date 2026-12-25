shader_type spatial;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	// Each vertical bead wraps the edge of a splice plate on a 12 m column grid.
	float across = abs(mod(local.z + 6.0, 12.0) - 6.0) - 0.834;
	float edge = smoothstep(0.025, 0.055, abs(across));
	float noise_sample = texture(grain, local.zy / 0.58).r;
	float drift = texture(grain, local.zy / vec2(3.0, 7.0)).r;
	float cycles = (local.y + 5.2 * across * across) / 0.044 + 0.65 * drift;
	float detail = 1.0 - smoothstep(0.18, 0.55, fwidth(cycles));
	float phase = TAU * cycles + 1.9 * noise_sample;
	float ridge = detail * sin(phase);
	vec3 tangent = mat3(VIEW_MATRIX * MODEL_MATRIX) * vec3(0.0, 1.0, 0.0);
	NORMAL = normalize(NORMAL + tangent * ridge * 0.29);
	ALBEDO = mix(tint, vec3(0.13, 0.051, 0.018), edge * 0.7)
			* (0.76 + 0.48 * noise_sample + 0.16 * detail * cos(phase));
	ROUGHNESS = 0.27 + 0.16 * noise_sample + edge * 0.21;
	METALLIC = 0.88 - edge * 0.42;
	AO = 0.94 - edge * 0.24;
}
