shader_type spatial;
render_mode unshaded, fog_disabled;

uniform vec4 tint : source_color;
uniform float hit = 0.0;
uniform float tone;
uniform bool lit;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float light = max(dot(NORMAL, normalize(vec3(-0.4, 0.8, 0.5))), 0.0);
	if (mod(FRAGCOORD.y, 5.0) < 1.0) discard;
	float scan = 0.78 + 0.22 * cos(FRAGCOORD.y * 1.25664);
	float intensity = lit ? 2.6 : tone * (0.16 + light * 0.8) + rim * 1.35;
	vec3 color = mix(tint.rgb, vec3(1.0, 0.008, 0.016), hit);
	ALBEDO = color * (intensity + 0.28 * hit) * scan;
	ALPHA = lit ? 0.68 : 0.32 + 0.28 * rim + 0.14 * hit;
}
