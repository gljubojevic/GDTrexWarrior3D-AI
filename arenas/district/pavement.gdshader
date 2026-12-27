shader_type spatial;
render_mode world_vertex_coords;

float lane_markings(vec2 road) {
	float paint = step(abs(abs(abs(road.x)-38.)-8.), .095);
	paint *= 1.-step(58.,abs(road.y));
	float express = abs(abs(road.x)-78.);
	paint += step(abs(express-9.),.14) * (1.-step(111.,abs(road.y)));
	// Keep the center dashes and shoulder stripes on the fallen roadway.
	if (abs(road.y) < 28. && abs(road.x - 38.) < 10.) {
		float offset = abs(road.x - 38.);
		paint += step(offset, .15) * step(.5, fract((road.y + 2.) / 8.));
		paint += step(abs(offset - 5.2), .36) * step(.5, fract((road.y + offset) / 3.));
	}
	// Northwest bend. Measure distance along the arc for evenly spaced dashes.
	if (road.x < -30. && road.y < -70.) {
		vec2 offset = vec2(-58., -100.) - road;
		vec2 radial = max(offset, vec2(0.));
		float radius = length(radial);
		float along = offset.y < 0. ? offset.y : 20. * atan(radial.y, max(radial.x, .001))
			+ max(-offset.x, 0.);
		paint = step(abs(abs(radius - 20.) - 9.), .16);
		paint += step(abs(radius - 20.), .17) * step(.5, fract((along + 2.) / 8.));
		paint += step(abs(radius - 30.), .65) * step(.48, fract(along / 3.));
	}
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
	return max(mix(.78, 1., wet), shed * smoothstep(.18, .63, wear) * .96);
}

#define LAMP_REFLECTIONS
#include "res://arenas/shared/materials/reflection.gdshaderinc"
vec3 lamp_reflections(vec3 p, vec3 eye) {
	if (p.x > -16. || p.x < -60. || abs(p.z) > 61.) return vec3(0.);
	vec3 light = vec3(0.);
	for (int i = 0; i < 3; i++) {
		float z = -32. + float(i) * 16.;
		light += vec3(1.,.43,.094) * glint(p,eye,vec3(-36.,6.,z),.76);
		light += vec3(.65,.23,.04) * glint(p,eye,vec3(-47.,7.,z),.38);
	}
	light += vec3(.7,.02,.51) * glint(p,eye,vec3(-58.,12.,32.),1.15);
	light += vec3(.02,.4,.72) * glint(p,eye,vec3(-54.,12.,4.),.69);
	light += vec3(.04,.31,.59) * glint(p,eye,vec3(-23.,10.,20.),.83);
	return light * (1. - smoothstep(44.,61.,abs(p.z)));
}

#include "res://arenas/shared/pavement.gdshaderinc"
