shader_type spatial;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
uniform bool drain;
varying vec3 local;
varying vec3 face;

void vertex() {
	local = VERTEX;
	face = NORMAL;
}

void fragment() {
	// Metre-scale projection follows the concrete onto cut faces and metal bars.
	vec3 axis = abs(face);
	vec2 uv = axis.y > max(axis.x, axis.z) ? local.xz :
			(axis.x > axis.z ? local.zy : local.xy);
	float stain = texture(grain, uv / vec2(2.7, 5.2)).r;
	float chips = texture(grain, uv / 1.24).r;
	vec2 fine = uv / 0.28;
	float grit = texture(grain, fine).r;
	float dx = texture(grain, fine + vec2(0.003, 0.0)).r;
	float dy = texture(grain, fine + vec2(0.0, 0.003)).r;
	float pits = 1.0 - smoothstep(0.21, 0.37, grit);
	float wet = 1.0 - smoothstep(0.07, 0.47, local.y + (stain - 0.5) * 0.65);
	float relief = 1.0;
	if (drain) {
		float rust = smoothstep(0.51, 0.69, chips * 0.32 + grit * 0.11 + stain * 0.57);
		ALBEDO = mix(tint, vec3(0.145, 0.047, 0.019), rust) * (0.45 + grit);
		METALLIC = mix(0.84, 0.22, rust);
		ROUGHNESS = 0.2 + 0.34 * rust + 0.08 * grit;
		relief = 0.14 + 0.26 * rust;
	} else {
		// Paint only the road-facing concrete. Fade out at the expansion joints.
		float seam = abs(mod(local.z + 1.0, 2.0) - 1.0);
		float stripe = abs(local.y - 0.34) + 0.037 * (chips - 0.5);
		float aa = max(fwidth(local.y), 0.002);
		float band = 1.0 - smoothstep(0.085 - aa, 0.085 + aa, stripe);
		float coverage = smoothstep(0.35, 0.52, chips * 0.47 + grit * 0.33 + stain * 0.2);
		float paint = band * coverage * smoothstep(0.02, 0.09, seam) * step(0.96, face.x);
		float aggregate = texture(grain, uv / 0.57).r;
		float exposed = smoothstep(0.54, 0.70, aggregate) - smoothstep(0.66, 0.78, aggregate);
		float cut = smoothstep(0.06, 0.24, min(axis.x, min(axis.y, axis.z)));
		float stone = 0.21 + 0.62 * stain + 0.39 * chips + 0.48 * grit - 0.22 * pits;
		stone += (exposed - 0.33) * (0.18 + 0.52 * cut) - 0.19 * cut;
		ALBEDO = mix(tint * stone, vec3(0.91, 0.42, 0.042) * (0.65 + grit * 0.52), paint);
		ALBEDO *= (1.0 - 0.58 * wet) * (0.62 + 0.38 * smoothstep(0.0, 0.07, seam));
		ROUGHNESS = clamp(0.79 + 0.22 * (grit - 0.5) - 0.51 * wet - 0.13 * paint, 0.15, 0.95);
		relief = (0.85 + 0.5 * cut - 0.47 * paint) * (1.0 - 0.45 * wet);
	}
	AO = 1.0 - 0.48 * pits;
	vec2 slope = vec2(grit - dx, grit - dy);
	vec3 bump = axis.y > max(axis.x, axis.z) ? vec3(slope.x, 0.0, slope.y) :
			(axis.x > axis.z ? vec3(0.0, slope.y, slope.x) : vec3(slope, 0.0));
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX * MODEL_MATRIX) * bump * relief);
}
