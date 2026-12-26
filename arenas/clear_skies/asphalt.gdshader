shader_type spatial;
render_mode world_vertex_coords;

float lane_markings(vec2 road) {
	vec2 bend = vec2(abs(road.x), max(abs(road.y) - 166., 0.));
	float lateral = abs(length(bend) - 64.);
	float along = min(abs(road.y), 166.) + 64. * atan(bend.y, max(bend.x, 0.001));
	float edge = 1. - smoothstep(.16, .24, abs(lateral - 13.));
	float stripe = step(lateral, .22) * step(.48, fract(along / 8.));
	return max(edge, stripe);
}

float pavement_film(vec2 road, float wet, float wear) {
	return 0.;
}

#define PAVEMENT_FILM
#include "res://arenas/shared/pavement.gdshaderinc"
