shader_type spatial;
render_mode world_vertex_coords;

float lane_markings(vec2 road) {
	float d = abs(road.x);
	float paint = step(abs(d-44.), .25) + step(d,.22)*step(.45,fract(road.y/16.));
	float ring = length(road - vec2(0.,300. * sign(road.y)));
	paint = max(paint, step(abs(ring-82.),0.48));
	paint += step(abs(d-47.),1.8)*step(.6,fract((road.y+d)/5.));
	paint = min(1.,paint);
	return paint;
}

#include "res://arenas/shared/pavement.gdshaderinc"
