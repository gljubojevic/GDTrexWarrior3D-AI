#include "res://arenas/shared/materials/asphalt.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 road;
varying vec3 surface_point;

void vertex() {
	road = VERTEX.xz;
	surface_point = VERTEX;
}

void fragment() {
	float grit = texture(grain, road * vec2(.15, .41)).r;
	float aggregate = texture(grain, road * 1.6).r;
	float wear = texture(grain, road * .076).r;
	float pools = texture(grain, road * vec2(.014, .022)).r;
#ifdef LOCAL_WETNESS
	float wet = surface_water(road, pools * .55 + wear * .35 + grit * .1);
#else
	float wet = smoothstep(.44, .56, pools * .7 + wear * .3 + (grit - .5) * .12);
#endif
#ifdef PAVEMENT_FILM
	wet = pavement_film(road, wet, wear);
#endif
	vec2 edge = abs(fract(road / vec2(5., 8.)) - .5);
	float joint = smoothstep(.493, .499, max(edge.x, edge.y));
	float paint = lane_markings(road);
	paint *= smoothstep(.32, .55, mix(grit, aggregate, .55));
	vec2 uv = road / 6.0;
	vec3 stone = road_stone(uv);
	vec3 arm = texture(asphalt_arm, uv).rgb;
	vec3 asphalt = stone * vec3(0.78, 0.9, 1.02) * mix(1.0, 0.31, wet);
	AO = arm.r;
	NORMAL_MAP = texture(asphalt_normal, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.64, 0.055, wet);
	ALBEDO = mix(asphalt, vec3(.40,.39,.33), paint)
		* (.33 + grit * .7 + aggregate * .54) * (1. - .55 * joint);
	vec2 ripple = vec2(grit,texture(grain,road*.26).r) - .5;
#ifdef LOCAL_WETNESS
	ALBEDO = road_wear(ALBEDO,road,grit,paint);
	// A continuous water film smooths the aggregate and sharpens reflected lamps.
	float film = smoothstep(.18, .94, wet);
	NORMAL_MAP_DEPTH = mix(.48,.042,film);
	SPECULAR = mix(.32,.23,film);
	ROUGHNESS = mix(.68 + grit * .08, .055 + wear * .045, film);
	METALLIC = 0.;
	vec3 relief = mat3(VIEW_MATRIX) * vec3(ripple.x,0.,ripple.y) * mix(.24, .035, film);
	vec3 hit = rain_impacts(road, wet, TIME, length(fwidth(road)));
	relief += mat3(VIEW_MATRIX) * vec3(hit.x, 0., hit.y) * .32;
	ALBEDO += vec3(.35,.47,.58) * hit.z;
#else
	ROUGHNESS = mix(.62,.085,wet) + grit * .075;
	METALLIC = .22;
	vec3 relief = mat3(VIEW_MATRIX) * vec3(ripple.x,0.,ripple.y) * mix(.13, .047, wet);
#endif
#ifdef CUSTOM_FINISH
	surface_finish(road, asphalt, paint, wear, arm, ALBEDO, ROUGHNESS, METALLIC, SPECULAR, NORMAL_MAP_DEPTH, relief);
#endif
#ifdef LAMP_REFLECTIONS
	float breakup = clamp((grit * .48 + aggregate * .18 + arm.g * .34 - .28) * 2.7, .07, 1.);
	vec3 jitter = vec3(ripple.x, 0., ripple.y) * 0.95;
	EMISSION += lamp_reflections(surface_point + jitter, CAMERA_POSITION_WORLD) * wet * wet * breakup;
#endif
	NORMAL = normalize(NORMAL + relief);
}
