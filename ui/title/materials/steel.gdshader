shader_type spatial;

uniform sampler2D plates : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D packed_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool deck = false;
varying vec3 world;
varying vec3 face;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	face = abs(MODEL_NORMAL_MATRIX * NORMAL);
}

float band(float r, float center, float width, float feather) {
	return 1.0 - smoothstep(width, width + feather, abs(r - center));
}

void fragment() {
	vec2 plane = face.y > max(face.x, face.z) ? world.xz : (face.z > face.x ? world.xy : world.zy);
	vec2 uv = plane * (deck ? 0.125 : 0.23);
	vec3 grain = texture(plates, uv).rgb;
	vec3 arm = texture(packed_map, uv).rgb;
	float wear = dot(grain, vec3(0.3333));
	ALBEDO = COLOR.rgb * (0.32 + grain * 3.5);
	ROUGHNESS = clamp(arm.g * 0.85, 0.23, 0.83);
	METALLIC = 0.56;
	AO = arm.r;
	NORMAL_MAP = texture(relief, uv).rgb;
	NORMAL_MAP_DEPTH = 0.56;
	if (deck) {
		float r = length(plane);
		float edge = max(fwidth(r), 0.002);
		float arc = (atan(plane.x, plane.y) / TAU + 0.5) * 8.0;
		float safety = band(r, 4.12, 0.07, edge) * step(0.22, fract(arc + 0.11));
		float stripe = fract(arc * 9.0 + r * 2.2);
		safety += band(r, 4.02, 0.21, edge) * step(0.74, fract(arc + 0.085)) * step(0.45, stripe);
		safety += band(r, 4.03, 0.18, edge) * step(0.92, fract(arc + 0.44)) * step(0.4, stripe);
		float track = max(band(r, 4.48, 0.044, edge), band(r, 4.82, 0.016, edge));
		float grating = band(r, 4.65, 0.1, edge) * step(0.4, fract(arc * 42.0));
		float paint = clamp(safety, 0.0, 1.0) * smoothstep(0.021, 0.12, wear);
		float pooled = smoothstep(0.32, 0.58, texture(packed_map, uv * 0.55 + 0.31).g);
		ALBEDO = mix(grain * vec3(0.64, 0.72, 0.83), vec3(0.9, 0.28, 0.018), paint);
		ALBEDO *= 1.0 - 0.91 * max(track, grating);
		float shade = smoothstep(1.6, 3.6, length(plane * vec2(0.91, 1.35)));
		ALBEDO *= mix(0.08, 1.0, shade);
		ROUGHNESS = clamp(0.12 + arm.g * 0.36 - pooled * 0.12 + paint * 0.12, 0.13, 0.52);
		METALLIC = mix(0.46, 0.14, paint);
		NORMAL_MAP_DEPTH = 0.46 - 0.3 * pooled;
	}
}
