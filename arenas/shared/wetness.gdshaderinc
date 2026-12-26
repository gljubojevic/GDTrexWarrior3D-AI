uniform sampler2D catchment : filter_linear, repeat_disable, hint_default_black;
uniform vec2 water = vec2(0.0);

float surface_water(vec2 position, float grain_value) {
	if (water == vec2(0.0)) {
		return 0.0;
	}
	// Break up the edge of roof shadows without moving the drainage channel.
	vec2 uv = position / vec2(textureSize(catchment, 0)) + 0.5;
	vec2 levels = texture(catchment, uv).rg * water;
	levels.r = clamp(levels.r + (grain_value - 0.5) * levels.r * (1.0 - levels.r), 0.0, 1.0);
	// Thin patches break up first as the film evaporates.
	float film = levels.r * mix(0.48, 0.94, smoothstep(0.31, 0.67, grain_value));
	return max(film, smoothstep(0.06, 0.96, levels.g + levels.g * (grain_value - 0.5)));
}
