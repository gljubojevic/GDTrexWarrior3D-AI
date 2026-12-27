shader_type spatial;
render_mode world_vertex_coords;

#define LOCAL_WETNESS
#include "res://arenas/shared/wetness.gdshaderinc"

uniform bool raining = false;

// Stagger the start time and move the impact point on each cycle.
// Leave enough room inside each cell for both outgoing wave fronts.
vec3 drop_wave(vec2 p, float time, float width) {
	vec2 cell = floor(p);
	float clock = time + fract(dot(fract(cell * vec2(.1031, .11369)), vec2(47.3, 83.7)));
	float age = fract(clock);
	vec3 seed = fract(vec3(cell, floor(clock)) * vec3(.1031, .1030, .0973));
	seed += dot(seed, seed.yzx + 33.33);
	vec2 center = .29 + .42 * fract((seed.xx + seed.yz) * seed.zy);
	vec2 delta = fract(p) - center;
	float radius = length(delta);
	float front = radius - .34 * age;
	float band = .012 + width;
	float outer = 1.0 - smoothstep(.0, band, abs(front));
	float inner = 1.0 - smoothstep(.0, band, abs(front + .043));
	float fade = 1.0 - smoothstep(.16, .79, age);
	float splash = (1.0 - smoothstep(.0, .12, age)) * outer;
	return vec3(delta / max(.007, radius) * (outer - .65 * inner) * fade, splash);
}

vec3 rain_impacts(vec2 p, float wet, float time, float footprint) {
	if (!raining || wet < .04 || footprint > .11) {
		return vec3(0.0);
	}
	float sky = textureLod(catchment, p / vec2(textureSize(catchment, 0)) + .5, 0.0).r;
	float strength = sky * smoothstep(.04, .8, wet) * (1.0 - smoothstep(.018, .11, footprint));
	vec3 hit = drop_wave(p, time * 1.65, footprint * .45);
	hit += .7 * drop_wave(p * 1.37 + 3.91, time * 2.03, footprint * .62);
	return hit * strength;
}

float lane_markings(vec2 road) {
	float x = abs(road.x);
	float z = abs(road.y);
	float lane = min(x, abs(x - 144.0));
	float dash = step(lane, 0.26) * step(0.52, fract(z / 18.0));
	float edge = step(abs(lane - 46.0), 0.35);
	float bend = abs(length(vec2(x - 72.0, z - 256.0)) - 72.0);
	float hatches = step(abs(lane - 34.), 2.5) * step(.6, fract((z + lane) / 5.));
	float stripe = z < 256.0 ? max(edge, dash) : max(step(bend, 0.48),dash);
	float turn = step(abs(lane - 14.),1.8) * step(.56,fract((z+lane)/4.5)) * step(275.,z)*step(z,375.);
	return max(stripe,max(turn,hatches));
}

vec3 road_wear(vec3 base, vec2 road, float grit, float paint) {
	float offset = min(abs(road.x),abs(abs(road.x)-144.));
	float track = 1. - smoothstep(.2,1.26,abs(offset-3.1)+grit*.54);
	float strip = 1. - smoothstep(.12,.22,abs(offset-10.2));
	float metal = strip * step(.4,fract(road.y*3.5));
	base *= (1. - .43*track) * (1.-.85*metal);
	return mix(base,vec3(.76,.38,.064),smoothstep(.0,.8,paint)*step(11.,offset));
}

#define LAMP_REFLECTIONS
#include "res://arenas/shared/materials/reflection.gdshaderinc"
vec3 lamp_reflections(vec3 p, vec3 eye) {
	if(abs(p.x) > 96.) return vec3(0.);
	if(abs(p.z) > 256.) {
		float z = sign(p.z) * 256.;
		float gate = glint(p,eye,vec3(-51.,5.,z),1.85) + glint(p,eye,vec3(51.,5.,z),1.85);
		vec3 glow = vec3(.065,.38,.76) * gate;
		for(int i=-2; i<=2; i++) {
			glow += vec3(.79,.34,.087) * glint(p,eye,vec3(float(i)*32.,39.,z),1.08);
		}
		return glow;
	}
	float light = 0.;
	for (int i=-1; i<=1; i++) {
		float z = clamp(round(p.z/32.) + float(i),-8.,8.)*32.;
		light += glint(p,eye,vec3(36.,32.,z),1.3) + glint(p,eye,vec3(-36.,32.,z),1.3);
	}
	return vec3(1.,.51,.18) * light;
}
#include "res://arenas/shared/pavement.gdshaderinc"
