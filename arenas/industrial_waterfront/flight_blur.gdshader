shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D scenery : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 travel;
uniform bool chase;
uniform vec4 radar_sector;
uniform float radar_cos;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	// Preserve the sharp scenery visible through the translucent HUD.
	vec2 radar = (uv - radar_sector.xy) * radar_sector.zw;
	float radius = length(radar);
	if (radar_sector.z > 0. && radius <= 1. && -radar.y >= radius * radar_cos) discard;
	float z = textureLod(depth, uv, 0.).r;
	vec4 point = INV_PROJECTION_MATRIX * vec4(uv * 2. - 1., z, 1.);
	vec3 view = point.xyz / point.w;
	// Keep the cockpit, ship, central aiming area and distant exits sharp.
	float edge = smoothstep(.19, .48, length(uv - .5));
	if (-view.z < (chase ? 10. : 1.5) || -view.z > 65. || edge == 0.) discard;
	vec4 previous = PROJECTION_MATRIX * vec4(view + travel, 1.);
	vec2 span = (previous.xy / previous.w * .5 + .5 - uv) * edge;
	float pixels = length(span * VIEWPORT_SIZE);
	if (pixels < .5) discard;
	span *= min(1., 14. / pixels);
	vec3 base = textureLod(scenery, uv, 0.).rgb;
	if (base.r > .4 && base.r > 2. * max(base.g, base.b)) discard;
	vec3 sum = base;
	float total = 1.;
	for (int i = 1; i <= 6; i++) {
		vec2 tap = uv + span * (float(i) / 6.);
		float sample_z = textureLod(depth, tap, 0.).r;
		float weight = 1. - smoothstep(.035, .12, abs(sample_z - z) / max(z, .0001));
		sum += textureLod(scenery, tap, 0.).rgb * weight;
		total += weight;
	}
	ALBEDO = sum / total;
	ALPHA = 1.;
}
