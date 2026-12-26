shader_type spatial;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
varying vec3 local;
varying vec3 face;

void vertex() {
	local = VERTEX;
	face = NORMAL;
}

void fragment() {
	vec3 axis = abs(face);
	vec2 uv = axis.y > max(axis.x, axis.z) ? local.xz :
			(axis.x > axis.z ? local.zy : local.xy);
	vec2 lamp = abs(vec2(abs(local.z) - 6.0, local.y - 1.13));
	float grain_value = texture(grain, uv / 0.22).r;
	float flecks = texture(grain, uv / 0.74).r;
	// Abrasion collects on the moulded edges, especially near the fasteners.
	float shoulder = max(lamp.y / 0.22, lamp.x / 1.315);
	float wear = smoothstep(0.72, 0.98, shoulder);
	float cuts = texture(grain, vec2(uv.x * 0.34, (uv.y + uv.x * 0.21) * 3.2)).r;
	float scuffs = smoothstep(0.62, 0.8, cuts * 0.81 + flecks * 0.19 + 0.06 * wear);
	ALBEDO = tint * (0.6 + 0.82 * grain_value) + vec3(0.115, 0.105, 0.09) * scuffs;
	ROUGHNESS = 0.39 + 0.18 * grain_value + 0.14 * scuffs;
	AO = 0.78 + 0.22 * flecks;
}
