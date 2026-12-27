shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

// A thin sheet of wind-blown rain beyond the open bay door.
float drops(vec2 uv, float scale, float speed) {
	vec2 cell = vec2(uv.x + uv.y * 0.045, uv.y) * vec2(scale, 9.0);
	float lane = floor(cell.x);
	float seed = fract(sin(lane * 14.834) * 427.836);
	cell.y -= TIME * speed * (0.85 + 0.28 * seed) + seed * 12.0;
	float tail = smoothstep(0.65, 1.0, fract(cell.y));
	float width = max(fwidth(cell.x), 0.05);
	float streak = 1.0 - smoothstep(0.02, 0.04 + width, abs(fract(cell.x) - 0.5));
	return step(0.68, seed) * streak * tail;
}

void fragment() {
	float rain = drops(UV, 112.0, 9.0) + drops(UV, 192.0, 11.0);
	ALBEDO = vec3(0.035, 0.17, 0.39) + rain * vec3(0.12, 0.28, 0.46);
	ALPHA = 0.105 + 0.046 * rain;
}
