shader_type spatial;
render_mode world_vertex_coords;

#define LOCAL_WETNESS
uniform vec2 drain_center;
uniform float drain_half_length;

float local_wetness(vec2 road, float grit, float wear, float aggregate) {
	vec2 offset = abs(road - drain_center);
	float bank = offset.x + 0.28 * (grit - 0.5) + 0.12 * (aggregate - 0.5);
	float reach = 0.24 + 1.35 * smoothstep(0.32, 0.68, wear);
	return (1.0 - smoothstep(reach - 0.12, reach, bank)) *
			(1.0 - smoothstep(drain_half_length - 0.8, drain_half_length, offset.y));
}

float lane_markings(vec2 road) {
	float x = abs(road.x);
	float z = abs(road.y);
	float lane = min(x, abs(x - 144.0));
	float dash = step(lane, 0.26) * step(0.52, fract(z / 18.0));
	float edge = step(abs(lane - 46.0), 0.35);
	float bend = abs(length(vec2(x - 72.0, z - 256.0)) - 72.0);
	return z < 256.0 ? max(edge, dash) : step(bend, 0.48);
}

#include "res://arenas/shared/pavement.gdshaderinc"
