shader_type spatial;
render_mode cull_disabled;

uniform sampler2D steel : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 paint : source_color;
uniform float metal;
uniform float finish;
uniform bool nozzle;
varying vec3 local;
varying vec3 face;

void vertex() {
	local = VERTEX;
	face = abs(NORMAL);
}

void fragment() {
	vec2 uv = face.y > max(face.x, face.z) ? local.xz : (face.z > face.x ? local.xy : local.zy);
	float scuffs = texture(steel, uv * 0.48).g;
	vec2 panel = fract(uv * vec2(1.7, 2.8) + 0.5);
	vec2 edge = min(panel, 1.0 - panel);
	float seam = 1.0 - smoothstep(0.001, 0.012, min(edge.x, edge.y));
	float bolt = 1.0 - smoothstep(0.009, 0.019, length((edge - 0.057) * vec2(1.0, 0.7)));
	ALBEDO = paint * (1.19 - scuffs * 0.73) * (1.0 - 0.65 * max(seam, bolt));
	ROUGHNESS = clamp(finish + (scuffs - 0.4) * 0.46 + seam * 0.2, 0.19, 0.8);
	METALLIC = metal;
	if (nozzle) {
		// Twin engine centres in the imported Manta's local coordinates.
		vec2 p = vec2(abs(local.x) - 0.84, local.y);
		float r = length(p);
		float blades = smoothstep(0.05, 0.86, sin(atan(p.y, p.x) * 24.0 + r * 9.0));
		float groove = smoothstep(0.1, 0.95, sin(r * 155.0));
		float light = r < 0.13 ? 5.0 : 0.034 + blades * 0.22 + groove * 0.12;
		if (local.z < 2.1 || r > 0.49) {
			light = 0.85;
		}
		ALBEDO = vec3(0.014, 0.036, 0.05);
		EMISSION = vec3(0.006, 0.75, 1.0) * light;
		ROUGHNESS = 0.45;
	}
}
