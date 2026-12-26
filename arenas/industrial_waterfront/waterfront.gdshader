shader_type spatial;
render_mode world_vertex_coords;

#define LOCAL_WETNESS
#include "res://arenas/shared/wetness.gdshaderinc"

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
