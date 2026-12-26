uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 road;

void vertex() {
	road = VERTEX.xz;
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
	vec2 edge = abs(fract(road / vec2(5., 8.)) - .5);
	float joint = smoothstep(.493, .499, max(edge.x, edge.y));
	float paint = lane_markings(road);
	paint *= smoothstep(.32, .55, mix(grit, aggregate, .55));
	vec3 asphalt = mix(vec3(.051,.059,.067), vec3(.014,.019,.027), wet);
	ALBEDO = mix(asphalt, vec3(.40,.39,.33), paint)
		* (.33 + grit * .7 + aggregate * .54) * (1. - .55 * joint);
	ROUGHNESS = mix(.62,.085,wet) + grit * .075;
	METALLIC = .22;
	vec2 ripple = vec2(grit,texture(grain,road*.26).r) - .5;
	vec3 relief = vec3(ripple.x,0.,ripple.y) * mix(.26, .07, wet);
#ifdef LOCAL_WETNESS
	vec3 hit = rain_impacts(road, wet, TIME, length(fwidth(road)));
	relief += mat3(VIEW_MATRIX) * vec3(hit.x, 0., hit.y) * .32;
	ALBEDO += vec3(.35,.47,.58) * hit.z;
#endif
	NORMAL = normalize(NORMAL + relief);
}
