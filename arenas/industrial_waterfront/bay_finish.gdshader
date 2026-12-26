shader_type spatial;
#include "res://arenas/industrial_waterfront/materials/scan.gdshaderinc"

uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
uniform float metal;
uniform float base_roughness;
uniform bool painted;
uniform bool bridge;
varying vec3 location;
varying vec3 face;

void vertex() {
	location = VERTEX;
	face = NORMAL;
}

void fragment() {
	// Project in metres onto the dominant plane, including horizontal ledges.
	vec3 axis = abs(face);
	vec2 uv = axis.y > max(axis.x, axis.z) ? location.xz :
			(axis.x > axis.z ? location.zy : location.xy);
	float stain = texture(grain, uv / vec2(3.1, 8.0)).r;
	float grit = texture(grain, uv / 0.62).r;
	float grain_x = texture(grain, uv / 0.62 + vec2(0.002, 0.0)).r;
	float grain_y = texture(grain, uv / 0.62 + vec2(0.0, 0.002)).r;
	float flakes = texture(grain, uv / 1.73).r;
	// The columns repeat every 12 m. Corrosion collects below the two
	// bolt rows on each splice plate and chips expose the rolled edge.
	float column = abs(mod(location.z + 6.0, 12.0) - 6.0);
	float row = location.y - (location.y < 3.94 ? 2.4 : 4.65);
	float dy = min(abs(row), abs(row - 0.8));
	float dx = abs(column - 0.51);
	float joint = step(1.70, location.x) * step(1.85, location.y) * step(location.y, 5.98);
	float edge = 1.0 - smoothstep(0.0, 0.085, abs(column - 0.82));
	float ring = 1.0 - smoothstep(0.22, 0.36, length(vec2(dx, dy)));
	float rust = joint * ring * smoothstep(0.28, 0.61, stain + grit * 0.22);
	if (painted && !bridge) {
		// Gravity streaks start under each washer and stop at the seat.
		float fall = row > 0.0 ? 0.8 - row : -row;
		float run = smoothstep(0.13, 0.24, fall) * (1.0 - smoothstep(0.34, row > 0.0 ? 0.73 : 0.53, fall));
		float trails = texture(grain, location.zy / vec2(0.71, 8.0)).r;
		float width = 0.14 - 0.1 * clamp(fall, 0.0, 0.75);
		float drip = 1.0 - smoothstep(width * 0.36, width, dx + 0.065 * (stain - 0.5));
		rust = max(rust, joint * run * drip * smoothstep(0.24, 0.67, trails + 0.1 * flakes));
	}
	if (bridge) {
		// Rust follows the six splice plates and the lower flange.
		float seam = abs(mod(location.x, 16.0) - 8.0);
		float flange = 1.0 - smoothstep(0.0, 0.26, abs(location.y - 23.88));
		joint = step(3.8, abs(location.z)) * step(23.5, location.y) * step(location.y, 27.5);
		edge = 1.0 - smoothstep(0.0, 0.25, abs(seam - 0.72));
		rust = joint * max(edge, flange) * smoothstep(0.3, 0.73, stain + grit * 0.16);
	}
	if (!bay_details) {
		joint = 0.0;
		rust = 0.0;
	}
	float damage = smoothstep(0.67, 0.76, flakes * 0.67 + stain * 0.23 + grit * 0.10
			+ joint * edge * 0.22 + rust * 0.15);
	float wear = painted ? damage : 0.0;
	vec3 substrate = mix(vec3(0.21, 0.063, 0.016), vec3(0.25), smoothstep(0.65, 0.88, flakes));
	vec3 bump;
	if (use_maps) {
		Scan scan = read_scan(uv, axis);
		// Preserve the safety color while using scanned paint loss and pitting.
		float value = dot(scan.color, vec3(0.3, 0.59, 0.11));
		float oxide = smoothstep(0.15, 0.42, scan.color.r - scan.color.b);
		float corrosion = max(rust, oxide * smoothstep(0.36, 0.72, stain) * 0.57);
		vec3 coat = tint * clamp(0.68 + 0.85 * value, 0.66, 1.13);
		ALBEDO = mix(mix(coat, substrate, wear), vec3(0.15, 0.034, 0.005), corrosion * 0.78);
		METALLIC = mix(scan.arm.b, 0.84, wear) * (1.0 - corrosion);
		ROUGHNESS = clamp(scan.arm.g + 0.24 * corrosion, 0.18, 0.93);
		AO = scan.arm.r;
		bump = scan.slope;
	} else {
		ALBEDO = mix(tint, substrate, wear) * (0.50 + stain * 0.55 + grit * 0.36);
		if (painted) {
			ALBEDO = mix(ALBEDO, vec3(0.18, 0.034, 0.004), rust * 0.83);
		}
		METALLIC = mix(metal, 0.84, wear) * (1.0 - 0.74 * rust);
		ROUGHNESS = clamp(base_roughness + 0.34 * (grit - 0.5) + 0.19 * rust, 0.15, 0.96);
		AO = 0.78 + 0.22 * smoothstep(0.12, 0.56, grit);
		vec2 slope = vec2(grit - grain_x, grit - grain_y);
		bump = axis.y > max(axis.x, axis.z) ? vec3(slope.x, 0.0, slope.y) :
				(axis.x > axis.z ? vec3(0.0, slope.y, slope.x) : vec3(slope, 0.0));
		bump *= 0.38;
	}
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX * MODEL_MATRIX) * bump);
}
