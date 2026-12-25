// Adapted from Arnklit's Godot Particle Flipbook Smoothing (CC0).
// https://github.com/Arnklit/godot_particle_flipbook_smoothing
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform sampler2D frames : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D flow_map : filter_linear_mipmap, repeat_disable;
uniform float flow_strength = 0.015;
instance uniform float progress = 0.0;

const float SIDE = 5.0;
varying flat vec2 current_tile;
varying flat vec2 next_tile;
varying flat float phase;

vec2 tile(float frame) {
	return vec2(mod(frame, SIDE), floor(frame / SIDE)) / SIDE;
}

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	// Ignition is 70% down the sheet's first tile. Align it with the reactor.
	VERTEX.y += 0.4 * abs(VERTEX.y);
	float frame = progress * (SIDE * SIDE - 1.0);
	current_tile = tile(floor(frame));
	next_tile = tile(min(floor(frame) + 1.0, SIDE * SIDE - 1.0));
	phase = fract(frame);
}

void fragment() {
	vec2 uv = UV / SIDE;
	vec2 motion = (texture(flow_map, current_tile + uv).rg * 2.0 - 1.0) * flow_strength;
	// Warp both samples toward the same instant, staying inside their tiles.
	vec2 a = clamp(uv - motion * phase, vec2(.002), vec2(1.0 / SIDE - .002));
	vec2 b = clamp(uv + motion * (1.0 - phase), vec2(.002), vec2(1.0 / SIDE - .002));
	vec4 plume = mix(texture(frames, current_tile + a), texture(frames, next_tile + b), phase);
	float heat = smoothstep(.025, .4, plume.r - plume.b);
	float opacity = mix(.69, 1.0, heat);
	ALBEDO = plume.rgb * mix(1.0, 4.5, heat);
	ALPHA = plume.a * opacity * (1.0 - smoothstep(.64, 1.0, progress));
}
