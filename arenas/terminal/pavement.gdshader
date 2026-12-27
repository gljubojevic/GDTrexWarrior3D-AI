shader_type spatial;
render_mode world_vertex_coords;

float lane_markings(vec2 road) {
	float d = abs(road.x);
	float paint = step(abs(d-44.), .25) + step(d,.22)*step(.45,fract(road.y/16.));
	float ring = length(road - vec2(0.,300. * sign(road.y)));
	paint = max(paint, step(abs(ring-82.),0.48));
	paint += step(abs(d-47.),1.8)*step(.6,fract((road.y+d)/5.));
	paint += step(abs(ring-76.),1.8)*step(.58,fract(atan(road.y-300.*sign(road.y),road.x)*30.));
	paint = min(1.,paint);
	return paint;
}

#define PAVEMENT_FILM
float pavement_film(vec2 pos, float wet, float wear) {
	return 0.08 + 0.18 * wet * wear;
}
#define CUSTOM_FINISH
void surface_finish(vec2 road, vec3 asphalt, float paint, float wear, vec3 arm,
		out vec3 color, out float rough, out float metal, out float spec, out float depth, inout vec3 relief) {
	vec2 marks = abs(fract(road / 12.) - .5);
	float expansion = smoothstep(.493, .499, max(marks.x,marks.y));
	float rubber = 1. - smoothstep(.43,1.3,abs(abs(road.x)-3.4) + wear*.86);
	color = mix(asphalt * 2.5 * (1. - .46 * rubber), vec3(.87,.48,.073), clamp(paint,0.,1.)) * (1. - .64 * expansion);
	rough = .31 + .28 * arm.g + .13 * wear;
	metal = .015;
	spec = .155;
	depth = .28;
	relief *= .28;
}
#include "res://arenas/shared/pavement.gdshaderinc"
