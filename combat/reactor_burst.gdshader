shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

instance uniform float age = 0.0;

void vertex() {
	// Keep the luminous core facing the pilot at the actual depth of the drone.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float wave = .18 + .79 * (1.0 - exp(-age * 6.0));
	float ring = (1.0 - smoothstep(.001,.012, abs(r - wave))) * (1.0 - smoothstep(.04,.32,age));
	float flare = exp(-abs(p.y) * 84.0 - abs(p.x) * 3.0 - age * 12.0);
	vec3 shock = vec3(.22,1.8,2.4) * ring + vec3(5.,2.1,.7) * flare;
	ALBEDO = shock;
	ALPHA = max(ring, flare);
}
