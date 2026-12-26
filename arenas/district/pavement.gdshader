shader_type spatial;
render_mode world_vertex_coords;

float lane_markings(vec2 road) {
	float paint = step(abs(abs(abs(road.x)-38.)-8.), .095);
	paint *= 1.-step(58.,abs(road.y));
	float express = abs(abs(road.x)-78.);
	paint += step(abs(express-9.),.14) * (1.-step(111.,abs(road.y)));
	// Markings share the road mesh so they follow the crest and sunken bay.
	if (road.x < -16. && road.y > 0. && road.y < 55.) {
		float offset = min(abs(road.x + 38.), abs(road.x + 24.));
		paint = max(paint, step(abs(offset - 5.2), .105));
		paint += step(offset, .13) * step(.54, fract(road.y / 8.));
		paint += step(abs(offset - 4.7), .13) * step(.57, fract((road.y + road.x) * .65));
	}
	return paint;
}

// Water collects under the open roof and runs out across the threshold.
#define PAVEMENT_FILM
float pavement_film(vec2 pos, float wet, float wear) {
	vec2 edge = abs(pos - vec2(-38., -14.));
	float shed = (1. - smoothstep(13., 20., edge.x)) * (1. - smoothstep(23., 32., edge.y));
	return max(wet, shed * smoothstep(.18, .63, wear) * .96);
}

#include "res://arenas/shared/pavement.gdshaderinc"
